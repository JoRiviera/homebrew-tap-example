# Example Repository Template

This repository demonstrates a **complete working example** of shareable GitHub Actions with scripts and Homebrew Formula integration, based on the patterns from the platform-shared repository.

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
git clone <this-repo>
cd example-repo

# Test the scripts locally
./scripts/foo.sh foo    # Output: bar
./scripts/foo.sh test   # Output: blah
./scripts/foo.sh --help # Show detailed help

./scripts/bar.sh bar    # Output: foo
./scripts/bar.sh test   # Output: blah
./scripts/bar.sh --help # Show detailed help
```

### 2. **Explore the Actions** - Understanding Reusable Components
Study the reusable actions to see how complex workflows are broken into modular components:

```bash
# Examine the action structure
ls -la .github/actions/
cat .github/actions/script-detection/action.yml
cat .github/actions/script-version-management/action.yml
```

### 3. **Study the Workflows** - Understanding CI/CD Integration
Look at how the actions are composed into complete workflows:

```bash
# Examine the workflow files
cat .github/workflows/script-foo-release.yml
cat .github/workflows/bump-formula-on-tag.yml
```

### 4. **Understand the Formulas** - Learning Homebrew Integration
See how scripts are packaged for distribution:

```bash
# Examine the Homebrew formulas
cat Formula/foo.rb
cat Formula/bar.rb
```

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
cat .github/actions/script-detection/action.yml

# Look at the inputs and outputs
grep -A 5 "inputs:" .github/actions/script-detection/action.yml
grep -A 5 "outputs:" .github/actions/script-detection/action.yml
```

### Example 3: Understanding Workflow Triggers

```bash
# See what triggers each workflow
grep -A 10 "on:" .github/workflows/script-foo-release.yml
grep -A 10 "on:" .github/workflows/bump-formula-on-tag.yml

# Understand the workflow steps
grep -A 3 "steps:" .github/workflows/script-foo-release.yml
```

## 📖 Detailed Examples

### Scripts - Learning Shell Scripting Best Practices

#### foo.sh - Complete Example

```bash
#!/bin/bash

# foo.sh - Example script for repository template
# When input is "foo" it prints "bar", otherwise "blah"

set -e  # Exit on any error - CRITICAL for CI/CD

# Colors for output - Professional user experience
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output - Reusable logging
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_header() {
    echo -e "${BLUE}[FOO]${NC} $1"
}

# Function to show usage - Essential for user experience
show_usage() {
    echo "Usage: $0 [input]"
    echo ""
    echo "Description:"
    echo "  When input is 'foo', prints 'bar'"
    echo "  Otherwise, prints 'blah'"
    echo ""
    echo "Examples:"
    echo "  $0 foo     # Output: bar"
    echo "  $0 bar     # Output: blah"
    echo "  $0 test    # Output: blah"
    echo "  $0         # Output: blah"
}

# Main function - Clean, testable code structure
main() {
    local input="${1:-}"
    
    # Show help if requested - User-friendly interface
    if [[ "$input" == "--help" || "$input" == "-h" ]]; then
        show_usage
        exit 0
    fi
    
    print_header "Processing input: '$input'"
    
    # Check if input is "foo" - Core business logic
    if [[ "$input" == "foo" ]]; then
        print_status "Input is 'foo' - outputting 'bar'"
        echo "bar"
    else
        print_status "Input is not 'foo' - outputting 'blah'"
        echo "blah"
    fi
}

# Run the main function with all arguments - Proper argument handling
main "$@"
```

**Key Learning Points:**
- `set -e` ensures script fails fast on errors (critical for CI/CD)
- Color-coded output provides professional user experience
- Comprehensive help system improves usability
- Clean function structure makes code testable and maintainable
- Proper argument handling with `"$@"`

#### bar.sh - Similar Pattern with Different Logic

```bash
#!/bin/bash

# bar.sh - Example script for repository template
# When input is "bar" it prints "foo", otherwise "blah"

set -e  # Exit on any error

# [Similar structure to foo.sh but with different core logic]
# ... (see actual file for complete implementation)

# Core business logic - Different from foo.sh
if [[ "$input" == "bar" ]]; then
    print_status "Input is 'bar' - outputting 'foo'"
    echo "foo"
else
    print_status "Input is not 'bar' - outputting 'blah'"
    echo "blah"
fi
```

**Key Learning Points:**
- Same structure as foo.sh but different core logic
- Demonstrates code reusability and consistency
- Shows how to maintain patterns across multiple scripts

## Repository Structure

```
example-repo/
├── .github/
│   ├── actions/                    # Reusable GitHub Actions
│   │   ├── script-detection/       # Detect changed scripts
│   │   ├── script-version-management/ # Version calculation
│   │   ├── script-tag-management/  # Git tag creation
│   │   ├── script-repository-dispatch/ # Trigger downstream workflows
│   │   ├── script-formula-update/  # Update Homebrew formulas
│   │   ├── script-create-pr/       # Create pull requests
│   │   └── script-release/         # Complete release workflow
│   └── workflows/                  # GitHub Workflows
│       ├── script-foo-release.yml # Foo script release workflow
│       ├── script-bar-release.yml # Bar script release workflow
│       └── bump-formula-on-tag.yml # Formula update workflow
├── scripts/                        # Shell scripts
│   ├── foo.sh                     # Example foo script
│   └── bar.sh                     # Example bar script
├── Formula/                        # Homebrew formulas
│   ├── foo.rb                     # Foo formula
│   └── bar.rb                     # Bar formula
└── README.md                      # This file
```

## Reusable Actions

### Core Actions

1. **script-detection** - Convention-based script detection
   - Auto-detects changed scripts from git diff
   - Validates corresponding formula files exist
   - Supports manual script specification

2. **script-version-management** - Version calculation
   - Extracts current version from formula file
   - Supports semantic versioning (patch/minor/major)
   - Generates prefixed tags

3. **script-tag-management** - Git tag creation
   - Creates annotated tags with descriptive messages
   - Pushes tags to remote repository
   - Handles tag existence validation

4. **script-repository-dispatch** - Workflow triggering
   - Sends repository dispatch events
   - Triggers downstream formula update workflows
   - Provides comprehensive metadata

5. **script-formula-update** - Formula updates
   - Updates tag, revision, and version in formula files
   - Uses cross-platform sed patterns
   - Validates updates with sanity checks

6. **script-create-pr** - Pull request creation
   - Creates descriptive PRs for formula updates
   - Auto-deletes branches after merge
   - Handles branch protection requirements

7. **script-release** - Complete release workflow
   - Combines all release steps into a single action
   - Processes scripts with full automation
   - Provides comprehensive logging

## Workflows

### Script Release Workflows

Each script has its own release workflow that:
1. Detects script changes
2. Calculates next version
3. Creates and pushes Git tags
4. Triggers formula update workflow

**Triggers:**
- Push to `scripts/foo.sh` or `scripts/bar.sh`
- Manual dispatch with version bump options

### Formula Update Workflow

The formula update workflow:
1. Receives repository dispatch events
2. Updates Homebrew formulas with new versions
3. Creates pull requests for formula changes
4. Handles both automatic and manual triggers

**Triggers:**
- Repository dispatch events
- Tag pushes for `scripts/foo/*` and `scripts/bar/*`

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
# Add the tap (when this becomes a real repository)
brew tap example/example-repo git@github.com:example/example-repo.git

# Install the scripts
brew install foo
brew install bar

# Use the scripts
foo foo    # Output: bar
bar bar    # Output: foo
```

## Development Workflow

### Adding a New Script

1. Create script in `scripts/` directory
2. Create corresponding formula in `Formula/` directory
3. Create release workflow in `.github/workflows/`
4. Update this README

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

# Step 4: Trigger formula update
- name: Trigger formula bump workflow
  if: steps.tag.outputs.tag_created == 'true'  # Only if tag was created
  uses: ./.github/actions/script-repository-dispatch
  with:
    event_type: "bump-formula"
    tag: "scripts/foo/0.1.1"
    version: "0.1.1"
    commit: "abc123def456"
    script_name: "foo.sh"
    formula_file: "foo.rb"
    binary_name: "foo"

# This action sends a repository dispatch event to trigger
# the bump-formula-on-tag.yml workflow
```

### Example 2: Formula Update Process

When the formula update workflow receives the dispatch:

```bash
# 1. bump-formula-on-tag.yml workflow triggers
# 2. Extracts information from the dispatch payload:

tag="scripts/foo/0.1.1"
version="0.1.1"
commit="abc123def456"
script_name="foo.sh"
formula_file="foo.rb"
binary_name="foo"

# 3. Updates the formula file:

# Before (Formula/foo.rb):
class Foo < Formula
  url "git@github.com:example/example-repo.git",
      using:    :git,
      tag:      "scripts/foo/0.1.0",           # OLD
      revision: "old1234567890abcdef1234567890abcdef12345678"  # OLD
  version "0.1.0"  # OLD
end

# After (Formula/foo.rb):
class Foo < Formula
  url "git@github.com:example/example-repo.git",
      using:    :git,
      tag:      "scripts/foo/0.1.1",           # NEW
      revision: "abc123def4567890abcdef1234567890abcdef1234"  # NEW
  version "0.1.1"  # NEW
end

# 4. Creates a pull request with these changes
# 5. After merge, users can install the new version:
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

To add a new script (e.g., `baz.sh`):

```bash
# 1. Create the script
cat > scripts/baz.sh << 'EOF'
#!/bin/bash
set -e

# Colors for output
GREEN='\033[0;32m'
NC='\033[0m'

print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

# Main logic
if [[ "$1" == "baz" ]]; then
    print_status "Input is 'baz' - outputting 'qux'"
    echo "qux"
else
    print_status "Input is not 'baz' - outputting 'blah'"
    echo "blah"
fi
EOF

chmod +x scripts/baz.sh

# 2. Create the formula
cat > Formula/baz.rb << 'EOF'
class Baz < Formula
  desc "Example baz script - prints 'qux' when input is 'baz', otherwise 'blah'"
  homepage "https://github.com/example/example-repo"
  url "git@github.com:example/example-repo.git",
      using:    :git,
      tag:      "scripts/baz/0.1.0",
      revision: "0000000000000000000000000000000000000000"
  version "0.1.0"

  def install
    bin.install "scripts/baz.sh" => "baz"
    chmod 0755, bin/"baz"
  end

  test do
    assert_equal "qux", shell_output("#{bin}/baz baz").strip
    assert_equal "blah", shell_output("#{bin}/baz test").strip
  end
end
EOF

# 3. Create the workflow
cat > .github/workflows/script-baz-release.yml << 'EOF'
name: Baz Script Release

on:
  push:
    branches: [main]
    paths:
      - 'scripts/baz.sh'
  workflow_dispatch:
    inputs:
      version_bump:
        description: 'Version bump type'
        required: true
        default: 'patch'
        type: choice
        options: [patch, minor, major]

permissions:
  contents: write
  pull-requests: write

jobs:
  release:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout (full)
        uses: actions/checkout@v4
        with:
          fetch-depth: 0
          token: ${{ secrets.GITHUB_TOKEN }}

      - name: Get current version and calculate next
        id: version
        uses: ./.github/actions/script-version-management
        with:
          formula_file: "baz.rb"
          version_bump: ${{ github.event.inputs.version_bump || 'patch' }}
          prefix: "scripts/baz"

      - name: Create and push tag
        id: tag
        uses: ./.github/actions/script-tag-management
        with:
          tag: ${{ steps.version.outputs.next_tag }}
          version: ${{ steps.version.outputs.next_version }}
          script_name: "baz.sh"
          commit_sha: ${{ github.sha }}

      - name: Trigger formula bump workflow
        if: steps.tag.outputs.tag_created == 'true'
        uses: ./.github/actions/script-repository-dispatch
        with:
          event_type: "bump-formula"
          tag: ${{ steps.version.outputs.next_tag }}
          version: ${{ steps.version.outputs.next_version }}
          commit: ${{ github.sha }}
          script_name: "baz.sh"
          formula_file: "baz.rb"
          binary_name: "baz"
          token: ${{ secrets.GITHUB_TOKEN }}
EOF

# 4. Update the formula update workflow to include baz tags
# Add "scripts/baz/*" to the tags list in bump-formula-on-tag.yml

# 5. Test the new script
./scripts/baz.sh baz    # Should output: qux
./scripts/baz.sh test   # Should output: blah

# 6. Commit and push
git add .
git commit -m "feat: add baz script with complete CI/CD pipeline"
git push origin main

# 7. The workflow will automatically trigger and create a release!
```

## 🎯 Key Learning Points

### 1. **Modular Design**
- Each action has a single responsibility
- Actions can be composed into complex workflows
- Reusability reduces duplication and maintenance

### 2. **Convention Over Configuration**
- Scripts follow naming patterns: `scripts/name.sh`
- Formulas follow patterns: `Formula/name.rb`
- Automatic detection reduces setup complexity

### 3. **Semantic Versioning**
- Clear version progression: 1.0.0 → 1.0.1 → 1.1.0 → 2.0.0
- Different bump types have different meanings
- Version history provides clear change tracking

### 4. **Git Integration**
- Tags provide immutable version references
- Commit SHAs ensure exact reproducibility
- Git diff enables automatic change detection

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

### Example 6: Complex Workflow with Multiple Scripts

Handling multiple scripts in a single workflow:

```yaml
name: Multi-Script Release

on:
  push:
    branches: [main]
    paths: ['scripts/*.sh']

jobs:
  release:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - name: Detect all changed scripts
        id: detect
        uses: ./.github/actions/script-detection
        with:
          event_name: ${{ github.event_name }}

      - name: Process each script
        id: process
        shell: bash
        run: |
          # Parse detected scripts
          scripts_json='${{ steps.detect.outputs.scripts }}'
          
          # Convert JSON to array
          scripts_array=()
          if [[ "$scripts_json" != "[]" ]]; then
            scripts_clean=$(echo "$scripts_json" | sed 's/\[//g' | sed 's/\]//g' | sed 's/"//g')
            IFS=',' read -ra scripts_array <<< "$scripts_clean"
          fi
          
          # Process each script
          for script in "${scripts_array[@]}"; do
            echo "Processing: $script"
            # Extract script name and formula
            base_name=$(basename "$script" .sh)
            formula_file="${base_name}.rb"
            
            # Calculate version
            current_version=$(grep '^\s*version\s*"' "Formula/$formula_file" | sed -E 's/^\s*version\s*"([0-9.]+)"/\1/')
            
            # Calculate next version (patch bump)
            IFS='.' read -r major minor patch <<< "$current_version"
            patch=$((patch + 1))
            next_version="$major.$minor.$patch"
            next_tag="scripts/$base_name/$next_version"
            
            # Create tag
            git tag -a "$next_tag" -m "Release $next_version for $script"
            git push origin "$next_tag"
            
            echo "✅ Released $script as $next_tag"
          done
```

## 🔍 Troubleshooting Examples

### Problem: Script not detected

```bash
# Check if script follows naming convention
ls -la scripts/
# Should see: foo.sh, bar.sh

# Check if corresponding formula exists
ls -la Formula/
# Should see: foo.rb, bar.rb

# Check git diff to see what changed
git diff --name-only HEAD~1 HEAD
# Should include: scripts/foo.sh

# Debug the detection action
cd .github/actions/script-detection
bash action.yml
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
5. Share your improvements with the community!

---

**Based on**: [platform-shared](https://github.com/Leakmited/platform-shared) repository patterns  
**Last Updated**: $(date)  
**Version**: 1.0.0