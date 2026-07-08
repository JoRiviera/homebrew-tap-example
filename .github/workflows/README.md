# GitHub Workflows

This directory contains GitHub Actions workflows that implement the complete CI/CD pipeline for script releases and formula updates.

## Workflow Overview

| Workflow | Purpose | Triggers | Actions Used |
|----------|---------|----------|--------------|
| `script-foo-release.yml` | Release foo script | Push to `scripts/foo.sh`, manual dispatch | `script-version-management`, `script-tag-management`, `script-repository-dispatch` |
| `script-bar-release.yml` | Release bar script | Push to `scripts/bar.sh`, manual dispatch | `script-version-management`, `script-tag-management`, `script-repository-dispatch` |
| `bump-formula-on-tag.yml` | Update formulas | Repository dispatch, tag push | `script-formula-update`, `script-create-pr` |

## Workflow Details

### Script Release Workflows

Both `script-foo-release.yml` and `script-bar-release.yml` follow the same pattern:

#### Triggers
- **Push**: When script files are modified
- **Manual Dispatch**: With version bump options

#### Steps
1. **Checkout**: Full repository checkout with history
2. **Version Management**: Calculate current and next versions
3. **Tag Management**: Create and push Git tags
4. **Repository Dispatch**: Trigger formula update workflow
5. **Summary**: Generate release summary

#### Permissions
- `contents: write` - For creating tags and pushing changes
- `pull-requests: write` - For creating pull requests

### Formula Update Workflow

`bump-formula-on-tag.yml` handles formula updates:

#### Triggers
- **Repository Dispatch**: From script release workflows
- **Tag Push**: Direct tag pushes for `scripts/foo/*` and `scripts/bar/*`

#### Steps
1. **Checkout**: Full repository checkout
2. **Tag Information**: Extract version info from tag or dispatch
3. **Formula Update**: Update Homebrew formula
4. **Pull Request**: Create PR for formula changes
5. **Summary**: Generate update summary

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
          event_type: "bump-formula"
          tag: ${{ steps.version.outputs.next_tag }}
          version: ${{ steps.version.outputs.next_version }}
          commit: ${{ github.sha }}
          script_name: "script-name.sh"
          formula_file: "script-name.rb"
          binary_name: "script-name"
          token: ${{ secrets.GITHUB_TOKEN }}
```

### Formula Update Pattern

```yaml
name: Bump Formula on Tag
on:
  repository_dispatch:
    types: [bump-formula]
  push:
    tags: ['scripts/script-name/*']

jobs:
  bump-formula:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4
        with:
          fetch-depth: 0
          token: ${{ secrets.GITHUB_TOKEN }}
      
      - name: Extract Tag Information
        id: tag_info
        shell: bash
        run: |
          # Extract version info from tag or dispatch
          # Set outputs for downstream steps
      
      - name: Update Formula
        uses: ./.github/actions/script-formula-update
        with:
          formula_file: ${{ steps.tag_info.outputs.formula_file }}
          tag: ${{ steps.tag_info.outputs.tag }}
          revision: ${{ steps.tag_info.outputs.commit }}
          version: ${{ steps.tag_info.outputs.version }}
      
      - name: Create Pull Request
        uses: ./.github/actions/script-create-pr
        with:
          formula_file: ${{ steps.tag_info.outputs.formula_file }}
          binary_name: ${{ steps.tag_info.outputs.binary_name }}
          version: ${{ steps.tag_info.outputs.version }}
          tag: ${{ steps.tag_info.outputs.tag }}
          revision: ${{ steps.tag_info.outputs.commit }}
          script_name: ${{ steps.tag_info.outputs.script_name }}
          event_name: ${{ github.event_name }}
          token: ${{ secrets.GITHUB_TOKEN }}
```

## Workflow Features

### Automatic Detection
- Scripts are automatically detected when modified
- Corresponding formulas are validated
- Version bumps are calculated automatically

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

To add a new script workflow:

1. **Create Script**: Add script to `scripts/` directory
2. **Create Formula**: Add formula to `Formula/` directory
3. **Create Workflow**: Copy existing workflow and modify:
   - Change script name references
   - Update formula file name
   - Update binary name
   - Update tag patterns
4. **Update Formula Workflow**: Add new tag pattern to `bump-formula-on-tag.yml`
5. **Test**: Test the complete workflow

### Example: Adding `baz.sh`

1. Create `scripts/baz.sh`
2. Create `Formula/baz.rb`
3. Create `script-baz-release.yml`:
   ```yaml
   name: Baz Script Release
   on:
     push:
       branches: [main]
       paths: ['scripts/baz.sh']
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
         # ... same pattern as foo/bar workflows
         # Change references to baz
   ```
4. Update `bump-formula-on-tag.yml`:
   ```yaml
   on:
     push:
       tags:
         - 'scripts/foo/*'
         - 'scripts/bar/*'
         - 'scripts/baz/*'  # Add this line
   ```

## Workflow Dependencies

### Script Release → Formula Update
- Script release creates tags
- Tags trigger formula update workflow
- Formula update creates pull requests

### Formula Update → Pull Request
- Formula updates are submitted via PR
- Allows review and testing
- Maintains audit trail

## Security Considerations

### Permissions
- Minimal required permissions
- Token scoping
- Branch protection

### Token Usage
- Uses `${{ secrets.GITHUB_TOKEN }}`
- Proper token scoping
- No hardcoded secrets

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