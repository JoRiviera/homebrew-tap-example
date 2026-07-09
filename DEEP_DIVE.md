# Deep Dive — Tracing a Release

This walks through what actually happens end-to-end, step by step, using the **real `timestamp` releases in this repo's history** (tags, revision, PR #2, and the demo run are all live artifacts you can open on GitHub).

For the overview and quick start, see the [README](README.md). To build your own tool from scratch, see [LEARNING_GUIDE.md](LEARNING_GUIDE.md). This doc is the "what's happening under the hood" complement.

---

## 1. Tap channel: push → tag → dispatch → PR → merge

### Step 0 — the trigger

You push a change to `scripts/timestamp.sh` (or run **Timestamp Script Release** from the Actions tab). `script-timestamp-release.yml` fires on its `paths: ['scripts/timestamp.sh']` filter.

### Step 1 — compute the next version

```yaml
- name: Get current version and calculate next
  id: version
  uses: ./.github/actions/script-version-management
  with:
    formula_file: "timestamp.rb"
    version_bump: ${{ github.event.inputs.version_bump || 'patch' }}
    prefix: "scripts/timestamp"
```

It reads `version "0.1.0"` from `Formula/timestamp.rb`, applies the bump, and outputs
`next_tag = scripts/timestamp/0.1.1`.

### Step 2 — create and push the tag

```yaml
- name: Create and push tag
  id: tag
  uses: ./.github/actions/script-tag-management
  with:
    tag: ${{ steps.version.outputs.next_tag }}   # scripts/timestamp/0.1.1
    version: ${{ steps.version.outputs.next_version }}
    script_name: "timestamp.sh"
    commit_sha: ${{ github.sha }}
```

If the tag already exists it stops here (`tag_created=false`, no duplicate release). Otherwise it creates an annotated tag, pushes it, and sets `tag_created=true`.

### Step 3 — fire the dispatch (only when a tag was created)

```yaml
- name: Trigger formula bump workflow
  if: steps.tag.outputs.tag_created == 'true'
  uses: ./.github/actions/script-repository-dispatch
  with:
    event_type: "timestamp-bump"
    tag: ${{ steps.version.outputs.next_tag }}
    version: ${{ steps.version.outputs.next_version }}
    commit: ${{ github.sha }}
    script_name: "timestamp.sh"
    formula_file: "timestamp.rb"
    binary_name: "timestamp"
```

This sends a `repository_dispatch` of type `timestamp-bump`. **This is the crux:** `repository_dispatch` is exempt from GitHub's `GITHUB_TOKEN` anti-recursion rule, so it wakes the bump workflow even though it was sent with the default token — no PAT. (The bump workflow's `scripts/timestamp/*` tag-push trigger stays dormant here, because a CI tag push *is* subject to the rule — so the bump runs exactly once.)

### Step 4 — the bump workflow rewrites the formula

`script-timestamp-formula-bump.yml` (subscribed to `types: [timestamp-bump]`) has a fixed identity — no detection needed — and takes tag/version/commit from the dispatch payload. `script-formula-update` then rewrites the formula in place (GNU `sed`, with a `grep` sanity check per field):

```ruby
# Before — Formula/timestamp.rb
url "https://github.com/JoRiviera/homebrew-tap-example.git",
    using:    :git,
    tag:      "scripts/timestamp/0.1.0",                                  # seed
    revision: "0000000000000000000000000000000000000000"                 # seed
version "0.1.0"

# After
url "https://github.com/JoRiviera/homebrew-tap-example.git",
    using:    :git,
    tag:      "scripts/timestamp/0.1.1",                                  # NEW
    revision: "a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2"                  # NEW (the tagged commit)
version "0.1.1"
```

### Step 5 — open the PR, merge it

`script-create-pr` opens a pull request on the deterministic branch `bump-formula-timestamp-0.1.1` (rerunning updates the same PR instead of duplicating). This is literally **PR #2** in this repo:

> *Update timestamp formula to 0.1.1 — MERGED*

Merge it and the tap serves the new version:

```bash
brew update
brew upgrade timestamp
```

---

## 2. Action channel: release → tag → `uses:@version`

The action line versions the composite action independently of the tap.

### Release the action

Run **Timestamp Action Release** and pick a bump. `action-version-management` reads the existing `actions/timestamp/*` tags and computes the next one; `script-tag-management` creates it:

- first push auto-created `actions/timestamp/0.0.1` (patch)
- a manual `minor` release then produced `actions/timestamp/0.1.0`

### Consume it by version

Any workflow — in this repo or another — pins that concrete tag:

```yaml
- name: Get a timestamp
  id: ts
  uses: JoRiviera/homebrew-tap-example/.github/actions/timestamp@actions/timestamp/0.1.0
  with:
    format: iso
    utc: 'true'
- run: echo "built at ${{ steps.ts.outputs.timestamp }}"
```

`demo-timestamp.yml` does exactly this (manual `workflow_dispatch`) and, on its real run, emitted `2026-07-08T16:32:43Z` (ISO) and `1783528363` (epoch). Because the action runs `scripts/timestamp.sh`, the action output and the tap CLI always agree.

> Actions are pinned to the **concrete** `actions/<name>/<semver>` tag — there is no moving `vN` alias — so consumers get exactly the version they asked for. The tag must exist before a consuming workflow can resolve it.

---

## 3. Manual release

Both release workflows also accept `workflow_dispatch`, so you can cut a release without a code change:

1. Actions tab → **Timestamp Script Release** (tap) or **Timestamp Action Release** (action).
2. **Run workflow** → choose the bump:
   - `patch` — `0.1.0 → 0.1.1` (fixes)
   - `minor` — `0.1.0 → 0.2.0` (features)
   - `major` — `0.1.0 → 1.0.0` (breaking)
3. From there the flow is identical to the automated path above.
