# GitHub Workflows

This directory contains GitHub Actions workflows that implement the complete CI/CD pipeline for script releases and formula updates.

## Workflow Overview

There are **4 workflows**, split per script: one release workflow and one formula-bump workflow for each of `foo` and `bar`.

| Workflow | Purpose | Triggers | Actions Used |
|----------|---------|----------|--------------|
| `script-foo-release.yml` | Release foo script | Push to `scripts/foo.sh`, manual dispatch | `script-version-management`, `script-tag-management`, `script-repository-dispatch` |
| `script-bar-release.yml` | Release bar script | Push to `scripts/bar.sh`, manual dispatch | `script-version-management`, `script-tag-management`, `script-repository-dispatch` |
| `script-foo-formula-bump.yml` | Update foo formula | `repository_dispatch` type `foo-bump`, push of `scripts/foo/*` tag, manual dispatch | `script-formula-update`, `script-create-pr` |
| `script-bar-formula-bump.yml` | Update bar formula | `repository_dispatch` type `bar-bump`, push of `scripts/bar/*` tag, manual dispatch | `script-formula-update`, `script-create-pr` |

## Workflow Details

### Script Release Workflows

Both `script-foo-release.yml` and `script-bar-release.yml` follow the same pattern:

#### Triggers
- **Push**: When the matching script file is modified
- **Manual Dispatch**: With version bump options

#### Steps
1. **Checkout (full)**: Full history, needed for version calculation
2. **Version Management**: Read current version from the formula, calculate the next
3. **Tag Management**: Create and push a `scripts/<name>/<semver>` Git tag
4. **Repository Dispatch**: Fire a `repository_dispatch` with a **script-specific** `event_type` (`foo-bump` / `bar-bump`)
5. **Summary**: Write a release summary to the job step summary

#### Permissions
- `contents: write` - For creating tags and pushing changes
- `pull-requests: write` - For creating pull requests

### Formula Bump Workflows

`script-foo-formula-bump.yml` and `script-bar-formula-bump.yml` each own a single script. Each one:

#### Triggers
- **Repository Dispatch**: only its own type (`foo-bump` for foo, `bar-bump` for bar)
- **Tag Push**: only its own glob (`scripts/foo/*` for foo, `scripts/bar/*` for bar) — the fallback path
- **Manual Dispatch**: `workflow_dispatch`

#### Concurrency
Each bump workflow has a `concurrency` guard (`group: formula-bump-foo` / `formula-bump-bar`, `cancel-in-progress: false`) so overlapping releases of the same script can't race on the formula file or PR branch.

#### Steps
1. **Checkout (full)**: Full history
2. **Resolve version info**: Fixed per-script identity (`foo.sh`/`foo.rb`/`foo`); take tag/version/commit from the dispatch payload, or derive them from the pushed tag on the fallback path
3. **Update formula**: `script-formula-update`
4. **Create Pull Request**: `script-create-pr` — deterministic branch `bump-formula-<binary>-<version>` dedupes duplicate runs into a single PR

## Workflow Patterns

### Script Release Pattern

```yaml
name: Script Release
on:
  push:
    branches: [main]
    paths: ['scripts/script-name.sh']
  workflow_dispatch:
    inputs:
      version_bump:
        description: 'Version bump type'
        required: true
        default: 'patch'
        type: choice
        options: [patch, minor, major]

jobs:
  release:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4
        with:
          fetch-depth: 0
          token: ${{ secrets.GITHUB_TOKEN }}
      
      - name: Version Management
        uses: ./.github/actions/script-version-management
        with:
          formula_file: "script-name.rb"
          version_bump: ${{ github.event.inputs.version_bump || 'patch' }}
          prefix: "scripts/script-name"
      
      - name: Tag Management
        uses: ./.github/actions/script-tag-management
        with:
          tag: ${{ steps.version.outputs.next_tag }}
          version: ${{ steps.version.outputs.next_version }}
          script_name: "script-name.sh"
          commit_sha: ${{ github.sha }}
      
      - name: Repository Dispatch
        if: steps.tag.outputs.tag_created == 'true'
        uses: ./.github/actions/script-repository-dispatch
        with:
          event_type: "script-name-bump"   # per-script type; only that bump workflow reacts
          tag: ${{ steps.version.outputs.next_tag }}
          version: ${{ steps.version.outputs.next_version }}
          commit: ${{ github.sha }}
          script_name: "script-name.sh"
          formula_file: "script-name.rb"
          binary_name: "script-name"
          token: ${{ secrets.GITHUB_TOKEN }}
```

### Formula Bump Pattern (one per script)

```yaml
name: Script-name Formula Bump
on:
  repository_dispatch:
    types: [script-name-bump]        # only this script's type
  push:
    tags: ['scripts/script-name/*']  # only this script's tag glob (fallback)
  workflow_dispatch: {}

# Serialize bumps for this script; don't cancel in-progress runs.
concurrency:
  group: formula-bump-script-name
  cancel-in-progress: false

jobs:
  bump:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout (full)
        uses: actions/checkout@v4
        with:
          fetch-depth: 0
          token: ${{ secrets.GITHUB_TOKEN }}

      - name: Resolve version info
        id: info
        shell: bash
        run: |
          # Fixed per-script identity (script-name.sh / .rb / binary).
          # On repository_dispatch, read tag/version/commit from client_payload;
          # on the tag-push fallback, derive version from scripts/script-name/<version>.

      - name: Update formula
        uses: ./.github/actions/script-formula-update
        with:
          formula_file: ${{ steps.info.outputs.formula_file }}
          tag: ${{ steps.info.outputs.tag }}
          revision: ${{ steps.info.outputs.commit }}
          version: ${{ steps.info.outputs.version }}

      - name: Create Pull Request
        uses: ./.github/actions/script-create-pr
        with:
          formula_file: ${{ steps.info.outputs.formula_file }}
          binary_name: ${{ steps.info.outputs.binary_name }}
          version: ${{ steps.info.outputs.version }}
          tag: ${{ steps.info.outputs.tag }}
          revision: ${{ steps.info.outputs.commit }}
          script_name: ${{ steps.info.outputs.script_name }}
          event_name: ${{ github.event_name }}
          token: ${{ secrets.GITHUB_TOKEN }}
```

## Workflow Features

### Path-Triggered Releases
- A push to a script's `.sh` starts its release via the workflow's `paths` filter (no detection action)
- The next version is read from the formula and bumped automatically
- The formula-update step validates each field it rewrites

### Manual Control
- Manual dispatch with version bump options
- Support for patch, minor, and major bumps
- Full control over release process

### Error Handling
- Comprehensive error messages
- Validation at each step
- Graceful failure handling

### Logging and Summaries
- Detailed step summaries
- Release information
- Update summaries

## Adding New Scripts

Each script owns **two** workflows (a release and a formula-bump). To add a new script:

1. **Create Script**: Add script to `scripts/` directory
2. **Create Formula**: Add formula to `Formula/` directory
3. **Create Release Workflow** `script-baz-release.yml`: copy an existing release workflow and change the script/formula/binary names, the `paths` filter, the `prefix`, and the `event_type` (`baz-bump`)
4. **Create Formula-Bump Workflow** `script-baz-formula-bump.yml`: copy an existing bump workflow and change the dispatch `types` (`baz-bump`), the tag glob (`scripts/baz/*`), the fixed identity (`baz.sh`/`baz.rb`/`baz`), and the `concurrency.group`
5. **Test**: Test the complete pipeline

There is no shared bump workflow to edit — each script's tag glob and dispatch type live in its own dedicated bump workflow.

## Workflow Dependencies

### Script Release → Formula Bump
- The release workflow creates a `scripts/<name>/<semver>` tag and fires a per-script `repository_dispatch`
- The matching per-script bump workflow reacts (via its own dispatch type or, as a fallback, the tag push)
- The bump workflow creates a pull request

### Formula Bump → Pull Request
- Formula updates are submitted via PR on a deterministic `bump-formula-<binary>-<version>` branch (so duplicate runs collapse into one PR)
- Allows review and testing
- Maintains audit trail

## Security Considerations

### Permissions
- Minimal required permissions
- Token scoping
- Branch protection

### Token Usage
- Uses the default `${{ secrets.GITHUB_TOKEN }}`
- No hardcoded secrets
- **Anti-recursion rule:** GitHub does not let events created with `GITHUB_TOKEN` start new workflow runs — **except `workflow_dispatch` and `repository_dispatch`, which always do**. The release → bump handoff rides `repository_dispatch`, so it auto-fires with the default token, no PAT needed. A CI **tag push** (also `GITHUB_TOKEN`) does *not* trigger the bump's `push: tags:` fallback — that fallback is only for manually pushed tags. You'd add a `secrets.RELEASE_PAT` (swap points are commented in the workflows) only to make a CI-pushed tag, or the opened PR, trigger *further* workflows. See the main README's "How the release → bump handoff fires" section.

### Validation
- Input validation
- File existence checks
- Syntax validation

## Monitoring and Debugging

### Workflow Runs
- Check Actions tab for workflow runs
- View detailed logs
- Monitor success/failure rates

### Common Issues
1. **Script not detected**: Check file paths and naming
2. **Tag already exists**: Check version history
3. **Formula update fails**: Check formula syntax
4. **Permission denied**: Check token permissions

### Debug Commands
```bash
# Check workflow syntax
yamllint .github/workflows/*.yml

# Test script detection
git diff --name-only HEAD~1 HEAD

# Check tag existence
git tag --list "scripts/foo/*"

# Validate formula
ruby -c Formula/foo.rb
```

## Best Practices

1. **Modular Design**: Use reusable actions
2. **Error Handling**: Include comprehensive error handling
3. **Documentation**: Document all workflows and steps
4. **Testing**: Test workflows thoroughly
5. **Security**: Use minimal required permissions
6. **Monitoring**: Monitor workflow runs and failures
7. **Maintenance**: Keep workflows up to date

## Contributing

When modifying workflows:
1. Test thoroughly
2. Update documentation
3. Maintain backward compatibility
4. Follow existing patterns
5. Update this README