# Reusable GitHub Actions - Complete Learning Guide

This directory contains **5 reusable GitHub Actions** that implement the complete script release and formula update pipeline. Each action is designed to be modular, reusable, and educational.

## 🎯 Learning Objectives

By studying these actions, you'll learn:
- **How to create composite actions** with inputs and outputs
- **How to implement error handling** and validation
- **How to use bash scripting** for complex logic
- **How to integrate with Git** and GitHub APIs
- **How to design for reusability** and maintainability

## 📚 Actions Overview

| Action | Purpose | Complexity | Key Learning |
|--------|---------|------------|--------------|
| `script-version-management` | Calculate versions | ⭐⭐⭐ | Semantic versioning, string manipulation |
| `script-tag-management` | Create Git tags | ⭐⭐ | Git operations, conditional logic |
| `script-repository-dispatch` | Trigger workflows | ⭐⭐⭐ | GitHub API, HTTP requests, error handling |
| `script-formula-update` | Update formulas | ⭐⭐⭐ | Text processing, sed, validation |
| `script-create-pr` | Create PRs | ⭐⭐ | Third-party actions (pinned SHA), signed commits, deterministic branch |

## 🔧 Detailed Action Examples

### 1. script-version-management - Semantic Versioning

**Purpose**: Calculate the next version number based on current version and bump type.

**Learning Focus**: Semantic versioning, string parsing, arithmetic operations, version comparison

#### Complete Implementation Walkthrough

```yaml
name: Script Version Management
description: "Get current version from formula and calculate next version"
inputs:
  formula_file:
    description: "Path to the formula file"
    required: true
  version_bump:
    description: "Version bump type (patch, minor, major)"
    required: true
  prefix:
    description: "Tag prefix (e.g., scripts/foo)"
    required: true
outputs:
  current_version:
    description: "Current version from formula"
    value: ${{ steps.version.outputs.current_version }}
  next_version:
    description: "Next version after bump"
    value: ${{ steps.version.outputs.next_version }}
  next_tag:
    description: "Next tag with prefix"
    value: ${{ steps.version.outputs.next_tag }}
```

#### Step-by-Step Learning Example

```bash
# Step 1: Extract current version from formula
formula_file="${{ inputs.formula_file }}"
version_bump="${{ inputs.version_bump }}"
prefix="${{ inputs.prefix }}"

echo "Formula file: $formula_file"
echo "Version bump: $version_bump"
echo "Prefix: $prefix"

# Step 2: Validate formula file exists
if [[ ! -f "Formula/$formula_file" ]]; then
  echo "Error: Formula file Formula/$formula_file not found"
  exit 1
fi

# Step 3: Extract version using grep and sed
current_version=$(grep '^\s*version\s*"' "Formula/$formula_file" | sed -E 's/^\s*version\s*"([0-9.]+)"/\1/')

if [[ -z "$current_version" ]]; then
  echo "Error: Could not extract version from formula"
  exit 1
fi

echo "Current version: $current_version"

# Step 4: Parse version components using IFS
IFS='.' read -r major minor patch <<< "$current_version"
echo "Parsed: major=$major, minor=$minor, patch=$patch"

# Step 5: Apply version bump based on type
case "$version_bump" in
  major)
    major=$((major + 1))  # 1.2.3 -> 2.0.0
    minor=0
    patch=0
    echo "Major bump: $current_version -> $major.$minor.$patch"
    ;;
  minor)
    major=$major          # 1.2.3 -> 1.3.0
    minor=$((minor + 1))
    patch=0
    echo "Minor bump: $current_version -> $major.$minor.$patch"
    ;;
  patch)
    major=$major          # 1.2.3 -> 1.2.4
    minor=$minor
    patch=$((patch + 1))
    echo "Patch bump: $current_version -> $major.$minor.$patch"
    ;;
  *)
    echo "Error: Invalid version bump type: $version_bump"
    echo "Valid types: major, minor, patch"
    exit 1
    ;;
esac

# Step 6: Generate next version and tag
next_version="$major.$minor.$patch"
next_tag="${prefix}/${next_version}"

echo "Next version: $next_version"
echo "Next tag: $next_tag"

# Step 7: Set outputs
echo "current_version=$current_version" >> $GITHUB_OUTPUT
echo "next_version=$next_version" >> $GITHUB_OUTPUT
echo "next_tag=$next_tag" >> $GITHUB_OUTPUT
```

#### Version Bump Examples

```bash
# Current version: 1.2.3

# Patch bump (bug fixes)
version_bump="patch"
# Result: 1.2.4

# Minor bump (new features, backward compatible)
version_bump="minor"  
# Result: 1.3.0

# Major bump (breaking changes)
version_bump="major"
# Result: 2.0.0

# Edge cases handled:
# 0.9.9 + patch = 0.9.10
# 0.9.9 + minor = 0.10.0
# 0.9.9 + major = 1.0.0
```

#### Key Learning Points

1. **String Parsing**: `grep` + `sed` for extracting version from formula
2. **IFS Usage**: `IFS='.' read -r major minor patch` for splitting version
3. **Arithmetic Operations**: `$((variable + 1))` for incrementing numbers
4. **Case Statements**: Pattern matching for different bump types
5. **Error Handling**: Validation and clear error messages
6. **Version Semantics**: Understanding MAJOR.MINOR.PATCH meaning

#### Usage Examples

```yaml
# Basic usage
- name: Calculate next version
  id: version
  uses: ./.github/actions/script-version-management
  with:
    formula_file: "foo.rb"
    version_bump: "patch"
    prefix: "scripts/foo"

# Access outputs
- name: Show version info
  run: |
    echo "Current: ${{ steps.version.outputs.current_version }}"
    echo "Next: ${{ steps.version.outputs.next_version }}"
    echo "Tag: ${{ steps.version.outputs.next_tag }}"

# Use in conditional logic
- name: Create tag
  if: steps.version.outputs.next_version != steps.version.outputs.current_version
  run: echo "Version changed, creating tag"
```

### 2. script-tag-management - Git Tag Creation

**Purpose**: Create and push Git tags with proper validation and messaging.

**Learning Focus**: Git operations, tag management, conditional logic, error handling

#### Complete Implementation Walkthrough

```yaml
name: Script Tag Management
description: "Create and push Git tags with validation"
inputs:
  tag:
    description: "Tag to create"
    required: true
  version:
    description: "Version number"
    required: true
  script_name:
    description: "Name of the script"
    required: true
  commit_sha:
    description: "Commit SHA to tag"
    required: true
outputs:
  tag_exists:
    description: "Whether tag already exists"
    value: ${{ steps.tag.outputs.tag_exists }}
  tag_created:
    description: "Whether tag was created"
    value: ${{ steps.tag.outputs.tag_created }}
```

#### Step-by-Step Learning Example

```bash
# Step 1: Configure Git for automation
git config --global user.name "GitHub Actions"
git config --global user.email "actions@github.com"

# Step 2: Extract input parameters
tag="${{ inputs.tag }}"
version="${{ inputs.version }}"
script_name="${{ inputs.script_name }}"
commit_sha="${{ inputs.commit_sha }}"

echo "Tag: $tag"
echo "Version: $version"
echo "Script: $script_name"
echo "Commit: $commit_sha"

# Step 3: Check if tag already exists
echo "Checking if tag $tag exists..."
if git rev-parse "$tag" >/dev/null 2>&1; then
  echo "Tag $tag already exists"
  echo "tag_exists=true" >> $GITHUB_OUTPUT
  echo "tag_created=false" >> $GITHUB_OUTPUT
else
  echo "Tag $tag does not exist, creating..."
  
  # Step 4: Create annotated tag with descriptive message
  git tag -a "$tag" -m "Release $version

Script release for $script_name

This release was automatically created when the script was modified.
The Homebrew formula will be updated automatically by the matching per-script formula-bump workflow."

  # Step 5: Push tag to remote repository
  git push origin "$tag"
  
  echo "✅ Tag $tag created and pushed successfully"
  echo "tag_exists=false" >> $GITHUB_OUTPUT
  echo "tag_created=true" >> $GITHUB_OUTPUT
fi
```

#### Tag Message Examples

```bash
# Example tag message for scripts/foo/1.2.3:
Release 1.2.3

Script release for foo.sh

This release was automatically created when the script was modified.
The Homebrew formula will be updated automatically by the matching per-script formula-bump workflow.
```

#### Key Learning Points

1. **Git Configuration**: Set user name/email for automation
2. **Tag Existence Check**: `git rev-parse "$tag"` checks if tag exists
3. **Annotated Tags**: `git tag -a` creates tags with messages
4. **Tag Messages**: Descriptive messages for release history
5. **Remote Pushing**: `git push origin "$tag"` pushes specific tag
6. **Output Management**: Set outputs for conditional workflow steps

#### Usage Examples

```yaml
# Basic usage
- name: Create and push tag
  id: tag
  uses: ./.github/actions/script-tag-management
  with:
    tag: "scripts/foo/1.2.3"
    version: "1.2.3"
    script_name: "foo.sh"
    commit_sha: ${{ github.sha }}

# Conditional logic based on outputs
- name: Trigger next step
  if: steps.tag.outputs.tag_created == 'true'
  run: echo "Tag was created, proceeding with next step"

- name: Skip if tag exists
  if: steps.tag.outputs.tag_exists == 'true'
  run: echo "Tag already exists, skipping creation"
```

### 3. script-repository-dispatch - Workflow Communication

**Purpose**: Trigger other workflows using GitHub's repository dispatch API.

**Learning Focus**: HTTP requests, JSON handling, API integration, error handling

#### Complete Implementation Walkthrough

```yaml
name: Script Repository Dispatch
description: "Trigger downstream workflows via repository dispatch"
inputs:
  event_type:
    description: "Type of event to dispatch"
    required: true
  tag:
    description: "Tag that triggered the event"
    required: true
  version:
    description: "Version number"
    required: true
  commit:
    description: "Commit SHA"
    required: true
  script_name:
    description: "Name of the script"
    required: true
  formula_file:
    description: "Formula file name"
    required: true
  binary_name:
    description: "Binary name for the formula"
    required: true
  token:
    description: "GitHub token"
    required: false
    default: ${{ github.token }}
outputs:
  dispatched:
    description: "Whether dispatch was successful"
    value: ${{ steps.dispatch.outputs.dispatched }}
```

#### Step-by-Step Learning Example

```bash
# Step 1: Extract input parameters
event_type="${{ inputs.event_type }}"
tag="${{ inputs.tag }}"
version="${{ inputs.version }}"
commit="${{ inputs.commit }}"
script_name="${{ inputs.script_name }}"
formula_file="${{ inputs.formula_file }}"
binary_name="${{ inputs.binary_name }}"
token="${{ inputs.token }}"

echo "Sending repository dispatch event: $event_type"

# Step 2: Create client payload JSON
client_payload=$(cat <<EOF
{
  "tag": "$tag",
  "version": "$version",
  "commit": "$commit",
  "script_name": "$script_name",
  "formula_file": "$formula_file",
  "binary_name": "$binary_name"
}
EOF
)

echo "Client payload: $client_payload"

# Step 3: Send repository dispatch using curl
response=$(curl -s -w "\n%{http_code}" -X POST \
  -H "Accept: application/vnd.github.v3+json" \
  -H "Authorization: token $token" \
  -H "Content-Type: application/json" \
  -d "{\"event_type\":\"$event_type\",\"client_payload\":$client_payload}" \
  "https://api.github.com/repos/${{ github.repository }}/dispatches")

# Step 4: Parse response
http_code=$(echo "$response" | tail -n1)
response_body=$(echo "$response" | head -n -1)

echo "HTTP Status: $http_code"
echo "Response: $response_body"

# Step 5: Handle response
if [[ "$http_code" == "204" ]]; then
  echo "✅ Repository dispatch sent successfully"
  echo "dispatched=true" >> $GITHUB_OUTPUT
else
  echo "❌ Repository dispatch failed with status $http_code"
  echo "dispatched=false" >> $GITHUB_OUTPUT
  exit 1
fi
```

#### JSON Payload Examples

```json
// Example payload for a foo-bump event
{
  "tag": "scripts/foo/1.2.3",
  "version": "1.2.3",
  "commit": "abc123def4567890abcdef1234567890abcdef1234",
  "script_name": "foo.sh",
  "formula_file": "foo.rb",
  "binary_name": "foo"
}
```

#### Key Learning Points

1. **HTTP Requests**: `curl` for API communication
2. **JSON Generation**: Here-doc for complex JSON creation
3. **Response Parsing**: Extract HTTP status and body separately
4. **Error Handling**: Check status codes and handle failures
5. **GitHub API**: Repository dispatch endpoint usage
6. **Authentication**: Token-based authentication

#### Usage Examples

```yaml
# Basic usage — the event_type is per-script so only that bump workflow reacts
- name: Trigger formula bump
  uses: ./.github/actions/script-repository-dispatch
  with:
    event_type: "foo-bump"
    tag: "scripts/foo/1.2.3"
    version: "1.2.3"
    commit: ${{ github.sha }}
    script_name: "foo.sh"
    formula_file: "foo.rb"
    binary_name: "foo"
    token: ${{ secrets.GITHUB_TOKEN }}

# Conditional dispatch
- name: Trigger if tag was created
  if: steps.tag.outputs.tag_created == 'true'
  uses: ./.github/actions/script-repository-dispatch
  with:
    event_type: "foo-bump"
    # ... other parameters
```

### 4. script-formula-update - Homebrew Formula Updates

**Purpose**: Update Homebrew formula files with new version information.

**Learning Focus**: Text processing, GNU `sed`/`grep` patterns, validation

#### Complete Implementation Walkthrough

```yaml
name: Script Formula Update
description: "Update Homebrew formula with new version, tag, and revision"
inputs:
  formula_file:
    description: "Path to the formula file"
    required: true
  tag:
    description: "New tag"
    required: true
  revision:
    description: "New revision (commit SHA)"
    required: true
  version:
    description: "New version"
    required: true
outputs:
  updated:
    description: "Whether formula was updated"
    value: ${{ steps.update.outputs.updated }}
```

#### Step-by-Step Learning Example

```bash
# Step 1: Extract input parameters
formula_file="${{ inputs.formula_file }}"
tag="${{ inputs.tag }}"
revision="${{ inputs.revision }}"
version="${{ inputs.version }}"

echo "Updating formula: Formula/$formula_file"
echo "Tag: $tag"
echo "Revision: $revision"
echo "Version: $version"

# Step 2: Validate formula file exists
if [[ ! -f "Formula/$formula_file" ]]; then
  echo "Error: Formula file Formula/$formula_file not found"
  exit 1
fi

# Step 3: Create backup
cp "Formula/$formula_file" "Formula/${formula_file}.backup"
echo "Created backup: Formula/${formula_file}.backup"

# Step 4: Update tag using sed with regex
echo "Updating tag..."
sed -i.bak "s|tag:\s*\"[^\"]*\"|tag:      \"$tag\"|g" "Formula/$formula_file"

# Step 5: Update revision using sed with regex
echo "Updating revision..."
sed -i.bak "s|revision:\s*\"[0-9a-f]\{40\}\"|revision: \"$revision\"|g" "Formula/$formula_file"

# Step 6: Update version using sed with regex
echo "Updating version..."
sed -i.bak "s|^\s*version\s*\"[0-9][^\"]*\"|  version \"$version\"|g" "Formula/$formula_file"

# Step 7: Clean up backup files
rm -f "Formula/${formula_file}.bak"
echo "Cleaned up temporary files"

# Step 8: Verify updates
echo "Verifying formula updates..."

# Check tag update
if grep -q "tag:\s*\"$tag\"" "Formula/$formula_file"; then
  echo "✅ Tag updated to $tag"
else
  echo "❌ Tag update failed"
  exit 1
fi

# Check revision update
if grep -q "revision:\s*\"$revision\"" "Formula/$formula_file"; then
  echo "✅ Revision updated to $revision"
else
  echo "❌ Revision update failed"
  exit 1
fi

# Check version update
if grep -q "^\s*version\s*\"$version\"" "Formula/$formula_file"; then
  echo "✅ Version updated to $version"
else
  echo "❌ Version update failed"
  exit 1
fi

echo "updated=true" >> $GITHUB_OUTPUT
echo "✅ Formula updated successfully"
```

#### Before and After Examples

```ruby
# Before update
class Foo < Formula
  url "https://github.com/JoRiviera/homebrew-tap-example.git",
      using:    :git,
      tag:      "scripts/foo/1.2.0",           # OLD
      revision: "old1234567890abcdef1234567890abcdef12345678"  # OLD
  version "1.2.0"  # OLD
end

# After update
class Foo < Formula
  url "https://github.com/JoRiviera/homebrew-tap-example.git",
      using:    :git,
      tag:      "scripts/foo/1.2.3",           # NEW
      revision: "abc123def4567890abcdef1234567890abcdef1234"  # NEW
  version "1.2.3"  # NEW
end
```

#### Sed Pattern Explanations

```bash
# Tag pattern: matches "tag:      \"old-value\""
s|tag:\s*\"[^\"]*\"|tag:      \"$tag\"|g

# Revision pattern: matches "revision: \"40-char-hex\""
s|revision:\s*\"[0-9a-f]\{40\}\"|revision: \"$revision\"|g

# Version pattern: matches "  version \"1.2.3\""
s|^\s*version\s*\"[0-9][^\"]*\"|  version \"$version\"|g
```

#### Key Learning Points

1. **Sed Patterns**: Regular expressions for text replacement
2. **Backup Creation**: Safety before modifications
3. **Validation**: Verify updates were successful
4. **GNU-flavored regex**: The `\s`, `[[:space:]]`, `\{40\}` (BRE) patterns in the `sed`/`grep` calls rely on **GNU** `sed`/`grep`. They are validated on GitHub's `ubuntu-latest` runners; if you run them locally on macOS/BSD, install GNU coreutils (`gsed`/`ggrep`) — they are not portable BSD `sed`.
5. **Error Handling**: Exit on validation failures
6. **Regex Patterns**: Understanding character classes and quantifiers

#### Usage Examples

```yaml
# Basic usage
- name: Update formula
  uses: ./.github/actions/script-formula-update
  with:
    formula_file: "foo.rb"
    tag: "scripts/foo/1.2.3"
    revision: "abc123def456"
    version: "1.2.3"

# Conditional update
- name: Update if tag was created
  if: steps.tag.outputs.tag_created == 'true'
  uses: ./.github/actions/script-formula-update
  with:
    formula_file: "foo.rb"
    tag: ${{ steps.version.outputs.next_tag }}
    revision: ${{ github.sha }}
    version: ${{ steps.version.outputs.next_version }}
```

### 5. script-create-pr - Pull Request Creation

**Purpose**: Create pull requests for formula updates using the create-pull-request action.

**Learning Focus**: Third-party actions, PR management, conditional logic

#### Complete Implementation Walkthrough

```yaml
name: Script Create Pull Request
description: "Create pull requests for formula updates"
inputs:
  formula_file:
    description: "Path to the formula file"
    required: true
  binary_name:
    description: "Binary name for the formula"
    required: true
  version:
    description: "Version number"
    required: true
  tag:
    description: "Tag that triggered the update"
    required: true
  revision:
    description: "Commit SHA"
    required: true
  script_name:
    description: "Name of the script"
    required: true
  event_name:
    description: "GitHub event name"
    required: true
  token:
    description: "GitHub token"
    required: false
    default: ${{ github.token }}
outputs:
  pr_number:
    description: "Pull request number"
    value: ${{ steps.create_pr.outputs.pr_number }}
  pr_url:
    description: "Pull request URL"
    value: ${{ steps.create_pr.outputs.pr_url }}
```

#### Step-by-Step Learning Example

```yaml
# This action wraps peter-evans/create-pull-request, pinned to a commit SHA
# (best practice for third-party actions — a tag can be moved, a SHA cannot).

- name: Create Pull Request
  id: create_pr
  uses: peter-evans/create-pull-request@5f6978faf089d4d20b00c7766989d076bb2fc7f1 # v8
  with:
    token: ${{ inputs.token }}
    sign-commits: true
    commit-message: "chore: update ${{ inputs.binary_name }} formula to ${{ inputs.version }}"
    title: "Update ${{ inputs.binary_name }} formula to ${{ inputs.version }}"
    body: |
      ## Formula Update

      This PR updates the ${{ inputs.binary_name }} formula to version ${{ inputs.version }}.

      **Changes:**
      - Updated tag to `${{ inputs.tag }}`
      - Updated revision to `${{ inputs.revision }}`
      - Updated version to `${{ inputs.version }}`

      **Triggered by:** ${{ inputs.event_name }}
      **Script:** ${{ inputs.script_name }}
      **Formula:** ${{ inputs.formula_file }}

      This update was automatically created when the script was modified and tagged.
    # Deterministic branch: reruns for the same binary+version reuse this branch,
    # so duplicate bump runs collapse into a single PR instead of piling up.
    branch: "bump-formula-${{ inputs.binary_name }}-${{ inputs.version }}"
    delete-branch: true
    labels: |
      formula-update
      automated
    assignees: ${{ github.actor }}
    reviewers: ${{ github.actor }}
```

#### PR Content Examples

```markdown
## Formula Update

This PR updates the foo formula to version 1.2.3.

**Changes:**
- Updated tag to `scripts/foo/1.2.3`
- Updated revision to `abc123def4567890abcdef1234567890abcdef1234`
- Updated version to `1.2.3`

**Triggered by:** push
**Script:** foo.sh
**Formula:** foo.rb

This update was automatically created when the script was modified and tagged.
```

#### Key Learning Points

1. **Third-party Actions**: Using established actions for complex tasks
2. **SHA Pinning**: The wrapped action is pinned to a commit SHA (not a moveable tag) for supply-chain safety
3. **Signed Commits**: `sign-commits: true` produces verified commits
4. **Deterministic Branch**: `bump-formula-<binary>-<version>` means duplicate runs reuse the branch and collapse into one PR (natural dedupe)
5. **Dynamic Content**: Using inputs in PR titles and bodies
6. **Labeling & Assignment**: Automatic labels, assignee/reviewer set to the workflow actor

#### Usage Examples

```yaml
# Basic usage
- name: Create Pull Request
  uses: ./.github/actions/script-create-pr
  with:
    formula_file: "foo.rb"
    binary_name: "foo"
    version: "1.2.3"
    tag: "scripts/foo/1.2.3"
    revision: "abc123def456"
    script_name: "foo.sh"
    event_name: ${{ github.event_name }}
    token: ${{ secrets.GITHUB_TOKEN }}

# Access outputs
- name: Show PR info
  run: |
    echo "PR Number: ${{ steps.create_pr.outputs.pr_number }}"
    echo "PR URL: ${{ steps.create_pr.outputs.pr_url }}"
```

## 🎯 Advanced Learning Examples

### Example 1: Custom Action Development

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

## 🔍 Troubleshooting Examples

### Debugging a composite action

A composite `action.yml` is workflow YAML, **not** a shell script — you cannot run it with `bash action.yml`. To debug an action:

```bash
# Option A: run the workflow locally with `act`
#   https://github.com/nektos/act
act push

# Option B: add debug `echo`s to the action's run: block, push, and read the
# step output under the Actions run logs in the GitHub UI.
```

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

# Test sed patterns manually
sed -n 's/tag:\s*"[^"]*"/tag:      "test"/p' Formula/foo.rb
# Should show the tag line with replacement
```

## 📚 Learning Resources

### GitHub Actions Documentation
- [Actions Documentation](https://docs.github.com/en/actions)
- [Composite Actions](https://docs.github.com/en/actions/creating-actions/creating-a-composite-action)
- [Workflow Syntax](https://docs.github.com/en/actions/using-workflows/workflow-syntax-for-github-actions)

### Shell Scripting Best Practices
- [Bash Guide](https://mywiki.wooledge.org/BashGuide)
- [Shell Scripting Best Practices](https://github.com/koalaman/shellcheck)
- [Google Shell Style Guide](https://google.github.io/styleguide/shellguide.html)

### Git and GitHub
- [Git Documentation](https://git-scm.com/doc)
- [GitHub API Documentation](https://docs.github.com/en/rest)
- [Repository Dispatch Events](https://docs.github.com/en/actions/using-workflows/events-that-trigger-workflows#repository_dispatch)

## 🎉 Success!

You now have a complete understanding of:
- ✅ How to create reusable GitHub Actions
- ✅ How to implement error handling and validation
- ✅ How to use bash scripting for complex logic
- ✅ How to integrate with Git and GitHub APIs
- ✅ How to design for reusability and maintainability
- ✅ Best practices for action development

**Next Steps:**
1. Study each action in detail
2. Try modifying the actions with your own logic
3. Create new actions for your specific needs
4. Share your improvements with the community!

