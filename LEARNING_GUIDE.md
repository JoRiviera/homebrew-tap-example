# Complete Learning Guide

This comprehensive learning guide will take you from beginner to expert in understanding and using the example repository template. Follow this step-by-step approach to master all the concepts.

## 🎯 Learning Objectives

By the end of this guide, you will understand:
- **GitHub Actions fundamentals** and composite actions
- **Shell scripting best practices** and error handling
- **Git operations** and version management
- **Homebrew formula development** and distribution
- **CI/CD pipeline design** and automation
- **Semantic versioning** and release management
- **API integration** and workflow communication

## 📚 Prerequisites

Before starting, ensure you have:
- Basic knowledge of Git and GitHub
- Familiarity with command line interfaces
- Understanding of YAML syntax
- Basic shell scripting knowledge (bash)

## 🚀 Learning Path

### Phase 1: Understanding the Basics (30 minutes)

#### Step 1: Explore the Repository Structure

```bash
# Clone the repository
git clone https://github.com/JoRiviera/homebrew-tap-example.git
cd homebrew-tap-example

# Explore the structure
tree -a
# or
find . -type f -name "*.md" -o -name "*.yml" -o -name "*.rb" -o -name "*.sh" | sort
```

**What you'll see:**
```
homebrew-tap-example/
├── .github/
│   ├── actions/          # 5 reusable composite actions
│   └── workflows/        # 4 workflows (release + formula-bump per script)
├── scripts/              # 2 example scripts
├── Formula/              # 2 Homebrew formulas
├── README.md             # Main documentation
└── LEARNING_GUIDE.md     # This guide
```

**Learning Points:**
- Actions are in `.github/actions/`
- Workflows are in `.github/workflows/`
- Scripts follow naming convention: `scripts/name.sh`
- Formulas follow naming convention: `Formula/name.rb`

#### Step 2: Test the Scripts Locally

```bash
# Make scripts executable
chmod +x scripts/*.sh

# Test foo.sh
echo "Testing foo.sh:"
./scripts/foo.sh foo     # Expected: bar
./scripts/foo.sh bar     # Expected: blah
./scripts/foo.sh test    # Expected: blah
./scripts/foo.sh --help  # Show help

# Test bar.sh
echo "Testing bar.sh:"
./scripts/bar.sh bar     # Expected: foo
./scripts/bar.sh foo     # Expected: blah
./scripts/bar.sh test    # Expected: blah
./scripts/bar.sh --help  # Show help
```

**Learning Points:**
- Scripts have consistent structure and error handling
- Help functionality improves usability
- Color-coded output provides better user experience

#### Step 3: Examine the Formulas

```bash
# Look at foo formula
cat Formula/foo.rb

# Look at bar formula
cat Formula/bar.rb

# Check formula syntax
ruby -c Formula/foo.rb
ruby -c Formula/bar.rb
```

**Learning Points:**
- Formulas use Git download strategy
- Tag and revision pin exact versions
- Test cases ensure functionality
- Binary installation makes scripts available system-wide

### Phase 2: Understanding Actions (45 minutes)

#### Step 4: Study Action Structure

```bash
# Look at action directory structure
ls -la .github/actions/

# Examine a simple action
cat .github/actions/script-tag-management/action.yml
```

**Key Learning Points:**
- Actions have `inputs`, `outputs`, and `runs` sections
- Composite actions use `using: "composite"`
- Steps can have `id` for referencing outputs
- Shell scripts handle the actual logic

#### Step 5: Understand Input/Output Patterns

```bash
# Look at inputs in script-version-management
grep -A 10 "inputs:" .github/actions/script-version-management/action.yml

# Look at outputs
grep -A 10 "outputs:" .github/actions/script-version-management/action.yml
```

**Learning Points:**
- Inputs define what the action needs
- Outputs define what the action provides
- All inputs should have descriptions
- Outputs are set using `$GITHUB_OUTPUT`

#### Step 6: Study the Implementation Logic

```bash
# Look at the actual implementation
cat .github/actions/script-version-management/action.yml | grep -A 50 "runs:"
```

**Key Learning Points:**
- Bash scripts handle complex logic
- Error handling with `exit 1`
- JSON generation without external dependencies
- Validation before processing

### Phase 3: Understanding Workflows (30 minutes)

#### Step 7: Examine Workflow Structure

```bash
# Look at a complete workflow
cat .github/workflows/script-foo-release.yml
```

**Key Learning Points:**
- Workflows have `on` triggers
- `jobs` contain the actual work
- `steps` use actions to perform tasks
- `permissions` control what the workflow can do

#### Step 8: Understand Workflow Triggers

```bash
# Look at different trigger patterns
grep -A 8 "on:" .github/workflows/script-foo-release.yml
grep -A 12 "on:" .github/workflows/script-foo-formula-bump.yml
```

**Learning Points:**
- `push` triggers on file changes
- `workflow_dispatch` allows manual triggering
- `repository_dispatch` enables workflow-to-workflow communication — here each bump workflow subscribes to only its own per-script type (`foo-bump` / `bar-bump`)
- Path filters and tag globs limit when workflows run

#### Step 9: Study Step Composition

```bash
# Look at how steps are composed
grep -A 3 "steps:" .github/workflows/script-foo-release.yml
```

**Learning Points:**
- Steps run sequentially
- Outputs from one step can be inputs to another
- Conditional logic with `if` statements
- Action reuse across workflows

### Phase 4: Understanding the Complete Pipeline (45 minutes)

#### Step 10: Trace a Complete Release

Let's trace what happens when you modify `scripts/foo.sh`:

```bash
# 1. Make a change to the script
echo "# Updated comment" >> scripts/foo.sh
git add scripts/foo.sh
git commit -m "feat: update foo script"
git push origin main

# 2. The workflow triggers automatically
# 3. Let's understand what happens step by step
```

**Step-by-Step Process:**

1. **Push Detection**: GitHub detects push to `scripts/foo.sh`
2. **Workflow Trigger**: `script-foo-release.yml` workflow starts
3. **Checkout**: Full repository is checked out
4. **Version Management**: Current version is read from `Formula/foo.rb`
5. **Version Calculation**: Next version is calculated (patch bump)
6. **Tag Creation**: Git tag is created and pushed
7. **Repository Dispatch**: Formula update workflow is triggered
8. **Formula Update**: Formula is updated with new version
9. **Pull Request**: PR is created for formula changes

#### Step 11: Understand Version Management

```bash
# Look at current version in formula
grep version Formula/foo.rb

# Understand version bumping logic
cat .github/actions/script-version-management/action.yml | grep -A 20 "case"
```

**Learning Points:**
- Semantic versioning: MAJOR.MINOR.PATCH
- Patch: 1.0.0 → 1.0.1 (bug fixes)
- Minor: 1.0.0 → 1.1.0 (new features)
- Major: 1.0.0 → 2.0.0 (breaking changes)

#### Step 12: Understand Tag Management

```bash
# Look at tag creation logic
cat .github/actions/script-tag-management/action.yml | grep -A 10 "git tag"
```

**Learning Points:**
- Annotated tags include metadata
- Tag existence checking prevents duplicates
- Git configuration for automation
- Remote pushing for distribution

### Phase 5: Advanced Concepts (60 minutes)

#### Step 13: Understand JSON Processing

```bash
# Look at JSON generation in script-repository-dispatch
cat .github/actions/script-repository-dispatch/action.yml | grep -A 10 "client_payload"
```

**Learning Points:**
- Manual JSON creation without jq (a here-doc builds the `client_payload`)
- String interpolation for the payload fields
- Output formatting for GitHub Actions

#### Step 14: Understand API Integration

```bash
# Look at repository dispatch logic
cat .github/actions/script-repository-dispatch/action.yml | grep -A 15 "curl"
```

**Learning Points:**
- HTTP requests with curl
- JSON payload creation
- Response parsing and error handling
- GitHub API authentication

#### Step 15: Understand Text Processing

```bash
# Look at formula update logic
cat .github/actions/script-formula-update/action.yml | grep -A 5 "sed"
```

**Learning Points:**
- Regular expressions for pattern matching
- Sed for text replacement
- These patterns rely on **GNU** `sed`/`grep` (validated on `ubuntu-latest`; use GNU coreutils locally on macOS/BSD)
- Validation after updates

### Phase 6: Hands-On Practice (90 minutes)

#### Step 16: Create Your Own Script

```bash
# Create a new script following the pattern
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

# Test the script
./scripts/baz.sh baz    # Should output: qux
./scripts/baz.sh test   # Should output: blah
```

#### Step 17: Create the Formula

```bash
# Create the formula
cat > Formula/baz.rb << 'EOF'
class Baz < Formula
  desc "Example baz script - prints 'qux' when input is 'baz', otherwise 'blah'"
  homepage "https://github.com/JoRiviera/homebrew-tap-example"
  url "https://github.com/JoRiviera/homebrew-tap-example.git",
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

# Test the formula
ruby -c Formula/baz.rb
```

#### Step 18: Create the Workflow

```bash
# Create the workflow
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
          event_type: "baz-bump"   # per-script type; only the baz bump workflow reacts
          tag: ${{ steps.version.outputs.next_tag }}
          version: ${{ steps.version.outputs.next_version }}
          commit: ${{ github.sha }}
          script_name: "baz.sh"
          formula_file: "baz.rb"
          binary_name: "baz"
          token: ${{ secrets.GITHUB_TOKEN }}
EOF
```

#### Step 19: Create the Formula-Bump Workflow

Each script owns its own bump workflow — there is no shared workflow to edit. Copy `script-bar-formula-bump.yml` to `script-baz-formula-bump.yml` and change the dispatch type, tag glob, fixed identity, and concurrency group:

```bash
cat > .github/workflows/script-baz-formula-bump.yml << 'EOF'
name: Baz Formula Bump

on:
  repository_dispatch:
    types: [baz-bump]        # only baz's dispatch type
  push:
    tags:
      - "scripts/baz/*"      # only baz's tag glob (fallback)
  workflow_dispatch: {}

permissions:
  contents: write
  pull-requests: write

concurrency:
  group: formula-bump-baz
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
      # ... resolve version info (fixed identity: baz.sh/baz.rb/baz),
      #     then script-formula-update + script-create-pr
      #     (see script-bar-formula-bump.yml for the full body)
EOF
```

#### Step 20: Test the Complete Pipeline

```bash
# Commit and push to trigger the workflow
git add .
git commit -m "feat: add baz script with complete CI/CD pipeline"
git push origin main

# Watch the workflow run in GitHub Actions
# Check that the tag was created
git tag --list "scripts/baz/*"

# Check that the formula was updated
grep version Formula/baz.rb
```

### Phase 7: Troubleshooting and Debugging (30 minutes)

#### Step 21: Common Issues and Solutions

**Issue 1: Script not detected**
```bash
# Check naming convention
ls -la scripts/
# Should see: foo.sh, bar.sh, baz.sh

# Check corresponding formulas
ls -la Formula/
# Should see: foo.rb, bar.rb, baz.rb

# Check git diff
git diff --name-only HEAD~1 HEAD
# Should include your script
```

**Issue 2: Tag already exists**
```bash
# Check existing tags
git tag --list "scripts/baz/*"

# Check current version
grep version Formula/baz.rb

# This is normal - no duplicate releases
```

**Issue 3: Formula update fails**
```bash
# Check formula syntax
ruby -c Formula/baz.rb

# Check formula structure
grep -E "(tag:|revision:|version)" Formula/baz.rb

# Test sed patterns
sed -n 's/tag:\s*"[^"]*"/tag:      "test"/p' Formula/baz.rb
```

#### Step 22: Debug Actions

A composite `action.yml` is workflow YAML, not a shell script — you can't run it with `bash action.yml`. Debug it by running the workflow locally with `act`, or by adding debug `echo`s and reading the Actions run logs.

```bash
# Run the workflow locally (https://github.com/nektos/act)
act push

# Check action syntax
yamllint .github/actions/*/action.yml

# Test workflow syntax
yamllint .github/workflows/*.yml
```

### Phase 8: Advanced Topics (60 minutes)

#### Step 23: Custom Action Development

Create a custom action for your specific needs:

```bash
# Create custom validation action
mkdir -p .github/actions/custom-validation
cat > .github/actions/custom-validation/action.yml << 'EOF'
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
EOF
```

#### Step 24: Complex Workflow Design

This template deliberately splits release/bump **per script** so each pipeline is independent and its dispatch/tag wiring is unambiguous. If you instead wanted a single workflow to tag every changed script in one pass, you'd loop over the scripts yourself (no detection action needed):

```bash
cat > .github/workflows/multi-script-release.yml << 'EOF'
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
          # Compare against the previous commit to find changed scripts.
          for script in $(git diff --name-only HEAD~1 HEAD -- 'scripts/*.sh'); do
            base_name=$(basename "$script" .sh)
            formula_file="${base_name}.rb"
            [ -f "Formula/$formula_file" ] || { echo "No formula for $script"; exit 1; }

            # Read current version from the formula and patch-bump it.
            current_version=$(grep '^\s*version\s*"' "Formula/$formula_file" | sed -E 's/^\s*version\s*"([0-9.]+)"/\1/')
            IFS='.' read -r major minor patch <<< "$current_version"
            next_version="$major.$minor.$((patch + 1))"
            next_tag="scripts/$base_name/$next_version"

            git tag -a "$next_tag" -m "Release $next_version for $script"
            git push origin "$next_tag"
            echo "Released $script as $next_tag"
          done
EOF
```

The per-script tag push then feeds each script's own `script-<name>-formula-bump.yml` via its `scripts/<name>/*` fallback trigger.

#### Step 25: Integration Testing

Test the complete system:

```bash
# Test script functionality
./scripts/foo.sh foo
./scripts/bar.sh bar
./scripts/baz.sh baz

# Test formula syntax
ruby -c Formula/foo.rb
ruby -c Formula/bar.rb
ruby -c Formula/baz.rb

# Test workflow syntax
yamllint .github/workflows/*.yml

# Test action syntax
yamllint .github/actions/*/action.yml
```

## 🎯 Key Learning Outcomes

After completing this guide, you should understand:

### 1. **GitHub Actions Fundamentals**
- How to create composite actions
- Input/output management
- Error handling and validation
- Action composition and reuse

### 2. **Shell Scripting Best Practices**
- Error handling with `set -e`
- Color-coded output for UX
- Input validation and help systems
- Function organization and reusability

### 3. **Git Operations**
- Tag creation and management
- Version control best practices
- Remote operations and automation
- Git configuration for CI/CD

### 4. **Homebrew Integration**
- Formula development and structure
- Version management and tagging
- Binary installation and testing
- Distribution and updates

### 5. **CI/CD Pipeline Design**
- Workflow triggers and conditions
- Step composition and dependencies
- Error handling and recovery
- Automation and monitoring

### 6. **API Integration**
- HTTP requests and responses
- JSON handling and parsing
- Authentication and security
- Error handling and retries

### 7. **Text Processing**
- Regular expressions and patterns
- Sed for text replacement
- Cross-platform compatibility
- Validation and verification

## 🚀 Next Steps

### Immediate Actions
1. **Practice**: Try modifying the existing scripts and workflows
2. **Experiment**: Create your own scripts following the patterns
3. **Extend**: Add new features to the existing actions
4. **Test**: Verify everything works as expected

### Advanced Learning
1. **Study**: Examine other GitHub Actions repositories
2. **Contribute**: Submit improvements to this template
3. **Share**: Create your own templates based on these patterns
4. **Teach**: Help others learn these concepts

### Real-World Application
1. **Adapt**: Use these patterns in your own projects
2. **Scale**: Apply to larger, more complex systems
3. **Optimize**: Improve performance and reliability
4. **Maintain**: Keep systems up to date and secure

## 📚 Additional Resources

### Documentation
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Homebrew Formula Cookbook](https://docs.brew.sh/Formula-Cookbook)
- [Bash Guide](https://mywiki.wooledge.org/BashGuide)

### Tools
- [yamllint](https://yamllint.readthedocs.io/) - YAML syntax checking
- [shellcheck](https://github.com/koalaman/shellcheck) - Shell script analysis
- [GitHub CLI](https://cli.github.com/) - Command line interface

### Community
- [GitHub Actions Community](https://github.com/actions)
- [Homebrew Community](https://github.com/Homebrew)
- [Shell Scripting Community](https://github.com/koalaman/shellcheck)

## 🎉 Congratulations!

You've completed the comprehensive learning guide! You now have a deep understanding of:

- ✅ **GitHub Actions** development and best practices
- ✅ **Shell scripting** with proper error handling
- ✅ **Git operations** and version management
- ✅ **Homebrew formula** development and distribution
- ✅ **CI/CD pipeline** design and automation
- ✅ **API integration** and workflow communication
- ✅ **Text processing** and validation techniques

**You're now ready to:**
- Build your own GitHub Actions
- Create automated CI/CD pipelines
- Develop Homebrew formulas
- Design maintainable workflows
- Integrate with external APIs
- Handle complex text processing

**Remember:** The best way to learn is by doing. Keep experimenting, building, and sharing your knowledge with the community!

---

**Learning Time**: ~6 hours total