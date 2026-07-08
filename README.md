# Homebrew Tap Example

This repository is a **complete working example** of shareable GitHub Actions that release shell scripts and keep their Homebrew formulas up to date. It is a real, installable Homebrew tap.

> **New here?** Start with this README, then walk through [LEARNING_GUIDE.md](LEARNING_GUIDE.md) — the step-by-step tutorial. [DOCUMENTATION.md](DOCUMENTATION.md) is the reference appendix, and each component directory has its own README ([`.github/actions`](.github/actions/README.md), [`.github/workflows`](.github/workflows/README.md), [`Formula`](Formula/README.md)).

## 🎯 What You'll Learn

By exploring this repository, you'll understand:

- **How to create reusable GitHub Actions** that can be shared across projects
- **How to build automated CI/CD pipelines** for script releases
- **How to integrate with Homebrew** for easy script distribution
- **How to implement semantic versioning** for scripts and formulas
- **How to create modular, maintainable workflows** using composite actions
- **Best practices for GitHub Actions** development and organization

## 📚 Learning Path

### 1. **Start Here** - Understanding the Scripts
Begin by examining the example scripts to understand the basic functionality:

```bash
# Clone and explore the scripts
git clone https://github.com/JoRiviera/homebrew-tap-example.git
cd homebrew-tap-example

# Test the scripts locally (payload goes to stdout; log lines go to stderr)
./scripts/foo.sh foo    # Output: bar
./scripts/foo.sh test   # Output: blah
./scripts/foo.sh --help # Show detailed help

./scripts/bar.sh bar    # Output: foo
./scripts/bar.sh test   # Output: blah
./scripts/bar.sh --help # Show detailed help
```

### 2. **Explore the Actions** - Understanding Reusable Components
Study the 5 reusable composite actions to see how the pipeline is broken into modular components:

```bash
# Examine the action structure
ls -la .github/actions/
cat .github/actions/script-version-management/action.yml
cat .github/actions/script-tag-management/action.yml
```

### 3. **Study the Workflows** - Understanding CI/CD Integration
Look at how the actions are composed into the per-script release and formula-bump workflows:

```bash
# Examine the workflow files
cat .github/workflows/script-foo-release.yml
cat .github/workflows/script-foo-formula-bump.yml
```

### 4. **Understand the Formulas** - Learning Homebrew Integration
See how scripts are packaged for distribution:

```bash
# Examine the Homebrew formulas
cat Formula/foo.rb
cat Formula/bar.rb
```

Then follow the full tutorial in **[LEARNING_GUIDE.md](LEARNING_GUIDE.md)**.

## 🚀 Quick Start Examples

### Example 1: Testing Scripts Locally

```bash
# Test foo.sh with different inputs
echo "Testing foo.sh:"
./scripts/foo.sh foo     # Expected: bar
./scripts/foo.sh bar     # Expected: blah
./scripts/foo.sh test    # Expected: blah
./scripts/foo.sh ""      # Expected: blah (empty input)

# Test bar.sh with different inputs
echo "Testing bar.sh:"
./scripts/bar.sh bar     # Expected: foo
./scripts/bar.sh foo     # Expected: blah
./scripts/bar.sh test    # Expected: blah
./scripts/bar.sh ""      # Expected: blah (empty input)

# Test help functionality
./scripts/foo.sh --help
./scripts/bar.sh --help
```

### Example 2: Understanding the Action Structure

```bash
# See how actions are organized
tree .github/actions/

# Examine a simple action
cat .github/actions/script-tag-management/action.yml

# Look at the inputs and outputs
grep -A 5 "inputs:" .github/actions/script-version-management/action.yml
grep -A 5 "outputs:" .github/actions/script-version-management/action.yml
```

### Example 3: Understanding Workflow Triggers

```bash
# See what triggers each workflow
grep -A 10 "on:" .github/workflows/script-foo-release.yml
grep -A 12 "on:" .github/workflows/script-foo-formula-bump.yml

# Understand the workflow steps
grep -A 3 "steps:" .github/workflows/script-foo-release.yml
```

## 📖 The Scripts

The example scripts live in [`scripts/`](scripts/) — read them there rather than a copy here:

- **[`scripts/foo.sh`](scripts/foo.sh)** — prints `bar` when the input is `foo`, else `blah`.
- **[`scripts/bar.sh`](scripts/bar.sh)** — the mirror: prints `foo` when the input is `bar`, else `blah`.
- **[`scripts/timestamp.sh`](scripts/timestamp.sh)** — a real, useful CLI: prints the current timestamp (ISO-8601 UTC by default; `--epoch`, `--local`, or a `+FORMAT` passthrough to `date`). It ships through **both** distribution channels this repo teaches: a Homebrew tap CLI (`brew install .../timestamp`) **and** a versioned reusable composite action ([`.github/actions/timestamp`](.github/actions/timestamp/action.yml)) consumed cross-repo via `uses: .../timestamp@actions/timestamp/<semver>`.

They follow the same shape, which is what makes them good release fixtures:

- `set -e` so the script fails fast (important once it runs in CI).
- **Log lines (`[INFO]`/`[FOO]`/`[BAR]`) go to stderr; only the payload (`bar`/`foo`/`blah`) goes to stdout.** That separation is why the formula's `test do` block can assert on stdout equality (`assert_equal "bar", shell_output("#{bin}/foo foo").strip`). `--help` output is on stdout.
- A `--help`/`-h` usage block and a `main "$@"` entrypoint for clean argument handling.

## Repository Structure

```
homebrew-tap-example/
├── .github/
│   ├── actions/                        # composite actions (script pipeline + a versioned action)
│   │   ├── script-version-management/  # Version calculation
│   │   ├── script-tag-management/      # Git tag creation
│   │   ├── script-repository-dispatch/ # Fire per-script bump dispatch
│   │   ├── script-formula-update/      # Update Homebrew formulas (GNU sed)
│   │   ├── script-create-pr/           # Create pull requests
│   │   ├── action-version-management/  # Next-version calc for a versioned action
│   │   └── timestamp/                  # "Generate Timestamp" action (consumed via uses:@tag)
│   └── workflows/                      # per-script release+bump, plus the action release + demo
│       ├── script-foo-release.yml      # Foo release: tag + foo-bump dispatch
│       ├── script-bar-release.yml      # Bar release: tag + bar-bump dispatch
│       ├── script-timestamp-release.yml# Timestamp release: tag + timestamp-bump dispatch
│       ├── script-foo-formula-bump.yml # Foo formula bump (foo-bump / scripts/foo/*)
│       ├── script-bar-formula-bump.yml # Bar formula bump (bar-bump / scripts/bar/*)
│       ├── script-timestamp-formula-bump.yml # Timestamp bump (timestamp-bump / scripts/timestamp/*)
│       ├── action-timestamp-release.yml# Tag the timestamp ACTION (actions/timestamp/<semver>)
│       └── demo-timestamp.yml          # Manual demo: consume the action via uses:@tag
├── scripts/                            # Shell scripts
│   ├── foo.sh                          # Example foo script
│   ├── bar.sh                          # Example bar script
│   └── timestamp.sh                    # Timestamp CLI (tap + action channels)
├── Formula/                            # Homebrew formulas
│   ├── foo.rb                          # Foo formula
│   ├── bar.rb                          # Bar formula
│   └── timestamp.rb                    # Timestamp formula
├── README.md                           # This file
├── LEARNING_GUIDE.md                   # Step-by-step tutorial
└── DOCUMENTATION.md                    # Reference appendix
```

## Reusable Actions

The pipeline is 5 composite actions. The release workflows use the first three; the formula-bump workflows use the last two. (Full input/output docs: [`.github/actions/README.md`](.github/actions/README.md).)

1. **script-version-management** - Version calculation
   - Extracts current version from the formula file
   - Supports semantic versioning (patch/minor/major)
   - Generates prefixed tags (`scripts/<name>/<semver>`)

2. **script-tag-management** - Git tag creation
   - Creates annotated tags with descriptive messages
   - Pushes tags to remote; skips if the tag already exists

3. **script-repository-dispatch** - Workflow triggering
   - Sends a `repository_dispatch` with a per-script `event_type` (`foo-bump` / `bar-bump`)
   - Only the matching bump workflow reacts

4. **script-formula-update** - Formula updates
   - Updates tag, revision, and version in the formula file (GNU `sed`)
   - Validates each update with a `grep` sanity check

5. **script-create-pr** - Pull request creation
   - Wraps `peter-evans/create-pull-request`, pinned to a commit SHA, `sign-commits: true`
   - Deterministic branch `bump-formula-<binary>-<version>` collapses duplicate runs into one PR

## Workflows

There are 4 workflows, split per script. (Full details: [`.github/workflows/README.md`](.github/workflows/README.md).)

### Release Workflows (`script-foo-release.yml`, `script-bar-release.yml`)

Each script has its own release workflow that:
1. Calculates the next version from the formula
2. Creates and pushes a `scripts/<name>/<semver>` Git tag
3. Fires a per-script `repository_dispatch` (`foo-bump` / `bar-bump`)

**Triggers:** push to that script's `.sh`, or manual dispatch with version-bump options.

### Formula-Bump Workflows (`script-foo-formula-bump.yml`, `script-bar-formula-bump.yml`)

Each one owns a single script and:
1. Resolves version info (from the dispatch payload, or the pushed tag on the fallback path)
2. Updates the Homebrew formula
3. Opens a PR for the change

**Triggers:** its own `repository_dispatch` type, its own `scripts/<name>/*` tag push (fallback), or manual dispatch. A `concurrency` guard serializes overlapping runs.

## Usage Examples

### Testing Scripts Locally

```bash
# Test foo.sh
./scripts/foo.sh foo    # Output: bar
./scripts/foo.sh test   # Output: blah

# Test bar.sh
./scripts/bar.sh bar    # Output: foo
./scripts/bar.sh test   # Output: blah
```

### Manual Release

1. Go to Actions → "Foo Script Release" or "Bar Script Release"
2. Click "Run workflow"
3. Choose version bump type (patch/minor/major)
4. Click "Run workflow"

### Installing via Homebrew

```bash
# Add the tap (Homebrew strips the leading "homebrew-" from the repo name)
brew tap joriviera/tap-example https://github.com/JoRiviera/homebrew-tap-example.git

# Install the scripts (tap-qualified, or bare once the tap is added)
brew install joriviera/tap-example/foo
brew install bar

# Use the scripts
foo foo    # Output: bar
bar bar    # Output: foo
```

## Development Workflow

### Adding a New Script

1. Create the script in `scripts/`
2. Create the corresponding formula in `Formula/`
3. Add a release workflow `script-<name>-release.yml` (dispatch `event_type: <name>-bump`)
4. Add a formula-bump workflow `script-<name>-formula-bump.yml` (dispatch `types: [<name>-bump]`, tag glob `scripts/<name>/*`)
5. Update this README

### Modifying Existing Scripts

1. Make changes to script files
2. Commit and push to main branch
3. Workflow automatically detects changes and creates release
4. Formula gets updated automatically via pull request

## 🔧 Deep Dive Examples - Learning by Doing

### Example 1: Complete Workflow Execution

Let's trace through what happens when you modify `scripts/foo.sh`:

```bash
# 1. You make a change to scripts/foo.sh
echo "print_status 'Updated foo script'" >> scripts/foo.sh
git add scripts/foo.sh
git commit -m "feat: add new logging to foo script"
git push origin main

# 2. GitHub detects the push and triggers script-foo-release.yml
# 3. Workflow runs these steps:

# Step 1: Checkout
- name: Checkout (full)
  uses: actions/checkout@v4
  with:
    fetch-depth: 0  # Gets full history for version calculation

# Step 2: Calculate version
- name: Get current version and calculate next
  id: version
  uses: ./.github/actions/script-version-management
  with:
    formula_file: "foo.rb"
    version_bump: "patch"  # Default for push events
    prefix: "scripts/foo"

# This action reads Formula/foo.rb:
#   version "0.1.0"  # Current version
# Calculates next: 0.1.1 (patch bump)
# Outputs: next_tag = "scripts/foo/0.1.1"

# Step 3: Create tag
- name: Create and push tag
  id: tag
  uses: ./.github/actions/script-tag-management
  with:
    tag: "scripts/foo/0.1.1"
    version: "0.1.1"
    script_name: "foo.sh"
    commit_sha: "abc123def456"

# This action:
# 1. Checks if scripts/foo/0.1.1 exists (it doesn't)
# 2. Creates annotated tag with message
# 3. Pushes to remote repository
# 4. Outputs: tag_created = true

# Step 4: Trigger formula bump
- name: Trigger formula bump workflow
  if: steps.tag.outputs.tag_created == 'true'  # Only if tag was created
  uses: ./.github/actions/script-repository-dispatch
  with:
    event_type: "foo-bump"   # per-script type; only the foo bump workflow reacts
    tag: "scripts/foo/0.1.1"
    version: "0.1.1"
    commit: "abc123def456"
    script_name: "foo.sh"
    formula_file: "foo.rb"
    binary_name: "foo"

# This action sends a repository_dispatch of type "foo-bump".
# script-foo-formula-bump.yml subscribes to exactly that type (and, as a
# fallback for manually pushed tags, to pushes of scripts/foo/*).
# repository_dispatch is EXEMPT from the GITHUB_TOKEN anti-recursion rule, so
# this dispatch wakes the bump workflow even though it's sent with GITHUB_TOKEN.
```

### Example 2: Formula Bump Process

`script-foo-formula-bump.yml` reacts to the `foo-bump` dispatch (or the tag-push fallback):

```bash
# 1. script-foo-formula-bump.yml triggers
# 2. It has a FIXED per-script identity — no detection needed:
script_name="foo.sh"; formula_file="foo.rb"; binary_name="foo"
# and takes tag/version/commit from the dispatch payload (or derives them
# from the pushed scripts/foo/<version> tag on the fallback path):
tag="scripts/foo/0.1.1"; version="0.1.1"; commit="abc123def456"

# 3. Updates the formula file:

# Before (Formula/foo.rb):
class Foo < Formula
  url "https://github.com/JoRiviera/homebrew-tap-example.git",
      using:    :git,
      tag:      "scripts/foo/0.1.0",           # OLD
      revision: "old1234567890abcdef1234567890abcdef12345678"  # OLD
  version "0.1.0"  # OLD
end

# After (Formula/foo.rb):
class Foo < Formula
  url "https://github.com/JoRiviera/homebrew-tap-example.git",
      using:    :git,
      tag:      "scripts/foo/0.1.1",           # NEW
      revision: "abc123def4567890abcdef1234567890abcdef1234"  # NEW
  version "0.1.1"  # NEW
end

# 4. Opens a PR on branch bump-formula-foo-0.1.1 (deterministic → dedupes reruns)
# 5. After merge, users install the new version:
brew update
brew upgrade foo
```

### Example 3: Manual Release Process

You can also trigger releases manually:

```bash
# 1. Go to GitHub Actions tab
# 2. Click "Foo Script Release" workflow
# 3. Click "Run workflow"
# 4. Choose version bump type:
#    - patch: 0.1.0 → 0.1.1 (bug fixes)
#    - minor: 0.1.0 → 0.2.0 (new features)
#    - major: 0.1.0 → 1.0.0 (breaking changes)
# 5. Click "Run workflow"

# The workflow will:
# 1. Use the specified version bump type
# 2. Calculate next version accordingly
# 3. Create and push the tag
# 4. Trigger formula update
```

### Example 4: Adding a New Script

Each new script (e.g. `baz.sh`) needs **two** workflows, not one — a release and a formula-bump — because the wiring is per-script. The full copy-paste walkthrough (script + formula + both workflows) is in **[LEARNING_GUIDE.md → Phase 6](LEARNING_GUIDE.md)**. In short:

1. `scripts/baz.sh` + `Formula/baz.rb`
2. `script-baz-release.yml` — like `script-foo-release.yml`, with `paths: ['scripts/baz.sh']`, `prefix: "scripts/baz"`, and `event_type: "baz-bump"`
3. `script-baz-formula-bump.yml` — like `script-foo-formula-bump.yml`, with `types: [baz-bump]`, tag glob `scripts/baz/*`, fixed identity `baz.sh`/`baz.rb`/`baz`, and `concurrency.group: formula-bump-baz`
4. Commit and push — the release workflow tags `scripts/baz/0.1.1` and the bump workflow opens the formula PR.

There is **no** shared bump workflow to edit — each script's tag glob and dispatch type live in its own dedicated bump workflow.

## 🎯 Key Learning Points

### 1. **Modular Design**
- Each action has a single responsibility
- Actions can be composed into complex workflows
- Reusability reduces duplication and maintenance

### 2. **Convention Over Configuration**
- Scripts follow naming patterns: `scripts/name.sh`
- Formulas follow patterns: `Formula/name.rb`
- Tags follow `scripts/<name>/<semver>`, so each bump workflow's tag glob is unambiguous

### 3. **Semantic Versioning**
- Clear version progression: 1.0.0 → 1.0.1 → 1.1.0 → 2.0.0
- Different bump types have different meanings
- Version history provides clear change tracking

### 4. **Git Integration**
- Tags provide immutable version references
- Commit SHAs pinned in the formula ensure exact reproducibility
- A push to `scripts/<name>.sh` (`paths` filter) is what kicks off that script's release

### 5. **Homebrew Integration**
- Formulas enable easy distribution
- Binary installation makes scripts system-wide
- Test cases ensure quality

### 6. **Error Handling**
- Comprehensive validation at each step
- Clear error messages with context
- Graceful failure handling

### 7. **Security**
- Minimal required permissions
- Token scoping for security
- No hardcoded secrets

## 🚀 Advanced Examples

### Example 5: Custom Action Development

Creating a custom action for your specific needs:

```yaml
# .github/actions/custom-validation/action.yml
name: Custom Validation
description: "Validate script meets custom requirements"
inputs:
  script_path:
    description: "Path to script to validate"
    required: true
outputs:
  validation_passed:
    description: "Whether validation passed"
    value: ${{ steps.validate.outputs.passed }}

runs:
  using: "composite"
  steps:
    - name: Validate script
      id: validate
      shell: bash
      run: |
        script_path="${{ inputs.script_path }}"
        
        # Custom validation logic
        if [[ ! -f "$script_path" ]]; then
          echo "❌ Script not found: $script_path"
          echo "passed=false" >> $GITHUB_OUTPUT
          exit 1
        fi
        
        # Check if script has proper shebang
        if ! head -1 "$script_path" | grep -q "#!/bin/bash"; then
          echo "❌ Script missing proper shebang"
          echo "passed=false" >> $GITHUB_OUTPUT
          exit 1
        fi
        
        # Check if script has set -e
        if ! grep -q "set -e" "$script_path"; then
          echo "❌ Script missing 'set -e' for error handling"
          echo "passed=false" >> $GITHUB_OUTPUT
          exit 1
        fi
        
        echo "✅ Script validation passed"
        echo "passed=true" >> $GITHUB_OUTPUT
```

### Example 6: One workflow for many scripts (optional)

This template deliberately splits release/bump **per script**. If you instead wanted a single workflow to tag every changed script in one pass, loop over them yourself — no detection action needed:

```yaml
name: Multi-Script Release

on:
  push:
    branches: [main]
    paths: ['scripts/*.sh']

permissions:
  contents: write

jobs:
  release:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - name: Tag each changed script
        shell: bash
        run: |
          set -euo pipefail
          for script in $(git diff --name-only HEAD~1 HEAD -- 'scripts/*.sh'); do
            base_name=$(basename "$script" .sh)
            formula_file="${base_name}.rb"
            [ -f "Formula/$formula_file" ] || { echo "No formula for $script"; exit 1; }

            current_version=$(grep '^\s*version\s*"' "Formula/$formula_file" | sed -E 's/^\s*version\s*"([0-9.]+)"/\1/')
            IFS='.' read -r major minor patch <<< "$current_version"
            next_tag="scripts/$base_name/$major.$minor.$((patch + 1))"

            git tag -a "$next_tag" -m "Release for $script"
            git push origin "$next_tag"
          done
```

Each pushed tag then feeds that script's own `script-<name>-formula-bump.yml` via its `scripts/<name>/*` fallback trigger.

## 🔍 Troubleshooting Examples

### Problem: Debugging an action

A composite `action.yml` is workflow YAML, **not** a shell script — you cannot run it with `bash action.yml`. Debug it by running the workflow locally with [`act`](https://github.com/nektos/act), or by adding debug `echo`s to the action's `run:` block and reading the step output in the GitHub Actions run logs.

### Problem: Release didn't fire the formula bump

The automated path rides `repository_dispatch`, which **is exempt** from GitHub's `GITHUB_TOKEN` anti-recursion rule — so it fires with the default token, no PAT needed. If the bump still didn't run, check: the release job only dispatches when a **new tag was created** (`if: steps.tag.outputs.tag_created == 'true'`) — if the version tag already existed, no dispatch is sent. Also confirm the dispatch `event_type` matches the bump workflow's `repository_dispatch.types`. (The `scripts/<name>/*` tag-push trigger is a separate fallback for **manually** pushed tags — a CI tag push made with `GITHUB_TOKEN` won't fire it, which is fine because the dispatch already covers the automated path.)

### Problem: Tag already exists

```bash
# Check existing tags
git tag --list "scripts/foo/*"
# Output: scripts/foo/0.1.0, scripts/foo/0.1.1

# Check current version in formula
grep version Formula/foo.rb
# Output: version "0.1.1"

# The tag already exists, so workflow skips creation
# This is normal behavior - no duplicate releases
```

### Problem: Formula update fails

```bash
# Check formula syntax
ruby -c Formula/foo.rb
# Should output: Syntax OK

# Check if formula has correct structure
grep -E "(tag:|revision:|version)" Formula/foo.rb
# Should show all three fields

# Test sed patterns manually (GNU sed; on macOS/BSD use gsed)
sed -n 's/tag:\s*"[^"]*"/tag:      "test"/p' Formula/foo.rb
# Should show the tag line with replacement
```

## How the release → bump handoff fires

The release and bump are **separate** workflows, so the handoff crosses a workflow boundary — which runs into GitHub's anti-recursion rule:

> Events created with the default `GITHUB_TOKEN` do **not** start new workflow runs — **except** `workflow_dispatch` and `repository_dispatch`, which always do.

That exception is the whole design:

- **Primary path — `repository_dispatch` (works with `GITHUB_TOKEN`):** the release job sends a `foo-bump` / `bar-bump` dispatch. Because dispatch is exempt, it wakes `script-<name>-formula-bump.yml` with the default token — **no PAT required**.
- **Fallback path — `push: tags:` (needs a human):** the bump workflow also triggers on a pushed `scripts/<name>/*` tag. A tag pushed by CI *with `GITHUB_TOKEN`* will **not** fire this (recursion rule), so in the automated flow only the dispatch fires and the bump runs **exactly once**. This trigger exists for the case where someone pushes a release tag **by hand**.

You can also drive either workflow manually from the Actions tab via its `workflow_dispatch`.

### When you'd still want a PAT

Only if you need an event this pipeline creates to itself trigger *more* automation — e.g. you want a CI-pushed tag to trigger workflows, or the **formula-bump PR** this pipeline opens to trigger other workflows (a PR opened with `GITHUB_TOKEN` won't, as that path *is* subject to the recursion rule). Then create a repo-scoped PAT, store it as `secrets.RELEASE_PAT`, and swap it in at the commented `# token: ${{ secrets.RELEASE_PAT }}` points. Not needed for the core release → bump → PR flow.

## 📚 Learning Resources

### GitHub Actions Documentation
- [Actions Documentation](https://docs.github.com/en/actions)
- [Composite Actions](https://docs.github.com/en/actions/creating-actions/creating-a-composite-action)
- [Workflow Syntax](https://docs.github.com/en/actions/using-workflows/workflow-syntax-for-github-actions)

### Homebrew Documentation
- [Formula Cookbook](https://docs.brew.sh/Formula-Cookbook)
- [Ruby for Formula Authors](https://docs.brew.sh/Ruby-for-Formula-Authors)
- [Creating and Maintaining a Tap](https://docs.brew.sh/How-to-Create-and-Maintain-a-Tap)

### Shell Scripting Best Practices
- [Bash Guide](https://mywiki.wooledge.org/BashGuide)
- [Shell Scripting Best Practices](https://github.com/koalaman/shellcheck)
- [Google Shell Style Guide](https://google.github.io/styleguide/shellguide.html)

## 🎉 Success!

You now have a complete understanding of:
- ✅ How to create reusable GitHub Actions
- ✅ How to build automated CI/CD pipelines
- ✅ How to integrate with Homebrew for distribution
- ✅ How to implement semantic versioning
- ✅ How to create modular, maintainable workflows
- ✅ Best practices for GitHub Actions development

**Next Steps:**
1. Clone this repository and explore the code
2. Try modifying the scripts and see the workflows in action
3. Create your own scripts following the same patterns
4. Extend the actions with your own custom logic
5. Work through [LEARNING_GUIDE.md](LEARNING_GUIDE.md) for the full tutorial