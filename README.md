# Homebrew Tap Example

A real, installable **Homebrew tap** that distributes shell scripts through an automated GitHub Actions release pipeline — and ships the same tools as **versioned reusable GitHub Actions**. It demonstrates two ways to distribute one script from a single repo:

| Channel | Consume it with | Version tag |
| --- | --- | --- |
| **Homebrew tap** (CLI) | `brew install joriviera/tap-example/timestamp` | `scripts/<name>/<semver>` |
| **Reusable action** (`uses:`) | `uses: JoRiviera/homebrew-tap-example/.github/actions/timestamp@actions/timestamp/0.1.0` | `actions/<name>/<semver>` |

The worked example is [`timestamp`](scripts/timestamp.sh) (prints the current time). `foo`/`bar` are intentionally trivial fixtures that show the smallest releasable script.

> **New here?** This README is the overview. [LEARNING_GUIDE.md](LEARNING_GUIDE.md) is the step-by-step tutorial for building your own tool; [DEEP_DIVE.md](DEEP_DIVE.md) traces a real release end-to-end (every action input, the formula diff, the actual PR); [DOCUMENTATION.md](DOCUMENTATION.md) is the reference appendix; each component directory has its own README ([`.github/actions`](.github/actions/README.md), [`.github/workflows`](.github/workflows/README.md), [`Formula`](Formula/README.md)).

## Channel A — Homebrew tap (CLI distribution)

```bash
# Homebrew strips the leading "homebrew-" from the repo name → tap is joriviera/tap-example
brew tap joriviera/tap-example https://github.com/JoRiviera/homebrew-tap-example.git

brew install timestamp            # or: brew install joriviera/tap-example/timestamp

timestamp             # 2026-07-08T16:33:46Z   (ISO-8601 UTC, default)
timestamp --epoch     # 1783528426             (unix seconds)
timestamp --local     # 2026-07-08T18:33:46+0200
timestamp +%Y-%m-%d   # 2026-07-08             (date(1) format passthrough)
```

Each formula in [`Formula/`](Formula/) pins a git `tag:` **and** `revision:`, so an install is reproducible down to the commit. The release pipeline below keeps those pins current through automated PRs.

## Channel B — Versioned reusable action (`uses:@version`)

The same `timestamp` logic is also wrapped in a composite action ([`.github/actions/timestamp`](.github/actions/timestamp/action.yml)) — it runs the same script (single source of truth), so the CLI and the action never drift. Another repo consumes it by version:

```yaml
- name: Get a timestamp
  id: ts
  uses: JoRiviera/homebrew-tap-example/.github/actions/timestamp@actions/timestamp/0.1.0
  with:
    format: iso      # iso | epoch | +<strftime>
    utc: 'true'
- run: echo "built at ${{ steps.ts.outputs.timestamp }}"
```

Actions are pinned to a **concrete** `actions/<name>/<semver>` tag (no moving `vN` alias — consumers pin exactly). [`demo-timestamp.yml`](.github/workflows/demo-timestamp.yml) is a runnable proof (manual `workflow_dispatch`) that consumes the action by that full external ref.

## Repository structure

```
homebrew-tap-example/
├── .github/
│   ├── actions/                        # composite actions (release pipeline + a distributed action)
│   │   ├── script-version-management/  # next version from the formula
│   │   ├── script-tag-management/      # create + push scripts/<name>/<semver> tag
│   │   ├── script-repository-dispatch/ # fire the per-script bump dispatch
│   │   ├── script-formula-update/      # rewrite the formula (tag/revision/version)
│   │   ├── script-create-pr/           # open the formula-bump PR
│   │   ├── action-version-management/  # next version for a distributed action
│   │   └── timestamp/                  # the "Generate Timestamp" action (consumed via uses:@tag)
│   └── workflows/
│       ├── script-{foo,bar,timestamp}-release.yml        # tag scripts/<name>/<v> + <name>-bump dispatch
│       ├── script-{foo,bar,timestamp}-formula-bump.yml   # rewrite formula + open PR
│       ├── action-timestamp-release.yml                  # tag actions/timestamp/<v>
│       └── demo-timestamp.yml                            # manual demo: consume the action via uses:@tag
├── scripts/                            # foo.sh, bar.sh, timestamp.sh
├── Formula/                            # foo.rb, bar.rb, timestamp.rb (git tag + revision pinned)
├── README.md · LEARNING_GUIDE.md · DOCUMENTATION.md
```

## How a release happens

Two independent version lines — the tap channel and the action channel — each released by convention. For a full step-by-step trace of a real release (every action input, the formula diff, the actual PR and demo run), see **[DEEP_DIVE.md](DEEP_DIVE.md)**.

### Tap channel: script → tag → PR → tap

Push a change to `scripts/timestamp.sh` (or run the release workflow manually):

1. **`script-timestamp-release.yml`** computes the next version from `Formula/timestamp.rb`, creates + pushes the **`scripts/timestamp/<semver>`** tag, and fires a `repository_dispatch` of type `timestamp-bump`.
2. **`script-timestamp-formula-bump.yml`** wakes on that dispatch, rewrites the formula's `tag`/`revision`/`version`, and opens a **PR** on branch `bump-formula-timestamp-<version>`.
3. You merge the PR → `brew upgrade timestamp` now installs the new version.

The wiring is **per script**: each script owns one release workflow and one formula-bump workflow, disambiguated by its dispatch `event_type` and its `scripts/<name>/*` tag glob. There is no shared bump workflow to edit.

### Action channel: action → tag → `uses:@version`

Run **`action-timestamp-release.yml`** (choose a version bump): it computes the next `actions/timestamp/<semver>` and tags it. Consumers then pin that tag in `uses:` (Channel B above).

### The composite actions

The pipeline is built from small, single-purpose composite actions in [`.github/actions/`](.github/actions/README.md):

- **script line:** `script-version-management`, `script-tag-management`, `script-repository-dispatch`, `script-formula-update`, `script-create-pr`
- **action line:** `action-version-management`

`script-create-pr` wraps [`peter-evans/create-pull-request`](https://github.com/peter-evans/create-pull-request) pinned to a commit SHA, with `sign-commits` and a deterministic `bump-formula-<binary>-<version>` branch (so a rerun updates the same PR instead of opening a duplicate). All actions pass inputs via `env: INPUT_*` rather than interpolating `${{ }}` into shell.

## How the handoff fires (`GITHUB_TOKEN` vs `repository_dispatch`)

The release and bump are **separate** workflows, so the handoff crosses a workflow boundary — which meets GitHub's anti-recursion rule:

> Events created with the default `GITHUB_TOKEN` do **not** start new workflow runs — **except** `workflow_dispatch` and `repository_dispatch`, which always do.

That exception is the whole design, and it means **no PAT is needed** for the core flow:

- **Primary path — `repository_dispatch`:** the release job sends a `<name>-bump` dispatch. Because dispatch is exempt, it wakes the formula-bump workflow with the default `GITHUB_TOKEN`.
- **Fallback path — `push: tags:`:** the bump workflow also triggers on a pushed `scripts/<name>/*` tag. A tag pushed by CI *with `GITHUB_TOKEN`* will **not** fire this (recursion rule), so in the automated flow only the dispatch fires and the bump runs **exactly once**. This trigger is for tags pushed **by hand**.

**When you'd still want a PAT:** only to make an event this pipeline *creates* trigger *further* automation — e.g. a CI-pushed tag triggering other workflows, or the formula-bump PR triggering CI (a PR opened with `GITHUB_TOKEN` won't, as that path *is* subject to the rule). Store it as `secrets.RELEASE_PAT` and swap it in at the commented `# token:` points. Not needed for release → bump → PR.

**One-time repo setting:** for the bump workflow to open PRs, enable *Settings → Actions → General → "Allow GitHub Actions to create and approve pull requests"*.

## Adding your own tool

Each new script needs a script + a formula + **two** workflows (release and formula-bump), because the wiring is per-script. Distributing it as an action additionally needs an `action.yml` and an action-release workflow. The full copy-paste walkthrough is in **[LEARNING_GUIDE.md](LEARNING_GUIDE.md)**.

Convention recap: `scripts/<name>.sh` ↔ `Formula/<name>.rb`; tap tags `scripts/<name>/<semver>`; action tags `actions/<name>/<semver>`. Scripts send log lines to **stderr** and only the payload to **stdout**, which is what lets a formula's `test do` assert on `stdout`.

## Troubleshooting

- **Release didn't open the formula-bump PR.** The bump rides `repository_dispatch` (exempt from the `GITHUB_TOKEN` rule), so it fires with the default token. Check: the release only dispatches when a **new** tag was created (`if: steps.tag.outputs.tag_created == 'true'`) — a pre-existing version tag sends nothing; the dispatch `event_type` must match the bump workflow's `repository_dispatch.types`; and the *"Allow GitHub Actions to create and approve pull requests"* setting must be on.
- **`uses:@actions/timestamp/0.1.0` fails to resolve.** The action tag must exist first — run `action-timestamp-release.yml` before the consuming workflow.
- **Formula-update `sed` no-ops locally.** The patterns are GNU `sed`/`grep`; on macOS/BSD install GNU coreutils (`gsed`). They're validated on GitHub's `ubuntu-latest` runners.
