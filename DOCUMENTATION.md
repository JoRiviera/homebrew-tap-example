# Complete Documentation

This document provides comprehensive documentation for the example repository template, demonstrating a complete working example of shareable GitHub Actions with scripts and Homebrew Formula integration.

## Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Scripts](#scripts)
- [Formulas](#formulas)
- [Reusable Actions](#reusable-actions)
- [Workflows](#workflows)
- [Usage Examples](#usage-examples)
- [Development Workflow](#development-workflow)
- [Troubleshooting](#troubleshooting)
- [Best Practices](#best-practices)
- [Contributing](#contributing)

## Overview

This repository template demonstrates a complete CI/CD pipeline for script releases and Homebrew formula updates. It includes:

- **Two example scripts** with their own Homebrew formulas
- **Reusable GitHub Actions** for modular workflow components
- **Automated workflows** for complete CI/CD pipeline
- **Homebrew integration** with automatic formula updates
- **Comprehensive documentation** and examples

## Architecture

### System Components

The system consists of several interconnected components:

1. **Scripts** (`scripts/`) - Shell scripts with specific functionality
2. **Formulas** (`Formula/`) - Homebrew formulas for script installation
3. **Reusable Actions** (`.github/actions/`) - Modular workflow components
4. **Workflows** (`.github/workflows/`) - Complete CI/CD pipelines
5. **Documentation** - Comprehensive guides and examples

### Data Flow

```
Script Modification
        ↓
Script Release Workflow
        ↓
Version Calculation
        ↓
Tag Creation
        ↓
Repository Dispatch
        ↓
Formula Update Workflow
        ↓
Formula Update
        ↓
Pull Request Creation
        ↓
Review and Merge
```

### File Structure

```
homebrew-tap-example/
├── .github/
│   ├── actions/                        # 5 reusable composite actions
│   │   ├── script-version-management/  # Version calculation
│   │   ├── script-tag-management/      # Git tag creation
│   │   ├── script-repository-dispatch/ # Trigger per-script bump workflow
│   │   ├── script-formula-update/      # Update formulas (GNU sed)
│   │   ├── script-create-pr/           # Create pull requests
│   │   └── README.md                   # Actions documentation
│   └── workflows/                      # 4 workflows (one release + one bump per script)
│       ├── script-foo-release.yml      # Foo release: tag + foo-bump dispatch
│       ├── script-bar-release.yml      # Bar release: tag + bar-bump dispatch
│       ├── script-foo-formula-bump.yml # Foo formula bump (foo-bump / scripts/foo/*)
│       ├── script-bar-formula-bump.yml # Bar formula bump (bar-bump / scripts/bar/*)
│       └── README.md                   # Workflows documentation
├── scripts/                            # Shell scripts
│   ├── foo.sh                          # Example foo script
│   └── bar.sh                          # Example bar script
├── Formula/                            # Homebrew formulas
│   ├── foo.rb                          # Foo formula
│   ├── bar.rb                          # Bar formula
│   └── README.md                       # Formulas documentation
├── README.md                           # Main documentation (start here)
├── LEARNING_GUIDE.md                   # Step-by-step tutorial
└── DOCUMENTATION.md                    # This reference appendix
```

## Scripts

### foo.sh

**Purpose**: When input is "foo", prints "bar"; otherwise prints "blah"

**Features**:
- Color-coded output
- Help documentation
- Error handling
- Input validation

**Usage**:
```bash
./scripts/foo.sh foo    # Output: bar
./scripts/foo.sh test   # Output: blah
./scripts/foo.sh --help # Show help
```

**Implementation**:
- Uses bash with `set -e` for error handling
- Color-coded output for better UX
- Comprehensive help system
- Input validation and processing

### bar.sh

**Purpose**: When input is "bar", prints "foo"; otherwise prints "blah"

**Features**:
- Color-coded output
- Help documentation
- Error handling
- Input validation

**Usage**:
```bash
./scripts/bar.sh bar    # Output: foo
./scripts/bar.sh test   # Output: blah
./scripts/bar.sh --help # Show help
```

**Implementation**:
- Uses bash with `set -e` for error handling
- Color-coded output for better UX
- Comprehensive help system
- Input validation and processing

## Formulas

### foo.rb

**Purpose**: Homebrew formula for foo script

**Key Components**:
- Git download strategy
- Tag-based versioning
- Binary installation
- Test cases

**Formula Structure**:
```ruby
class Foo < Formula
  desc "Example foo script - prints 'bar' when input is 'foo', otherwise 'blah'"
  homepage "https://github.com/JoRiviera/homebrew-tap-example"
  url "https://github.com/JoRiviera/homebrew-tap-example.git",
      using:    :git,
      tag:      "scripts/foo/0.1.0",
      revision: "0000000000000000000000000000000000000000"
  version "0.1.0"

  def install
    bin.install "scripts/foo.sh" => "foo"
    chmod 0755, bin/"foo"
  end

  test do
    assert_equal "bar", shell_output("#{bin}/foo foo").strip
    assert_equal "blah", shell_output("#{bin}/foo test").strip
    assert_equal "blah", shell_output("#{bin}/foo").strip
  end
end
```

### bar.rb

**Purpose**: Homebrew formula for bar script

**Key Components**:
- Git download strategy
- Tag-based versioning
- Binary installation
- Test cases

**Formula Structure**:
```ruby
class Bar < Formula
  desc "Example bar script - prints 'foo' when input is 'bar', otherwise 'blah'"
  homepage "https://github.com/JoRiviera/homebrew-tap-example"
  url "https://github.com/JoRiviera/homebrew-tap-example.git",
      using:    :git,
      tag:      "scripts/bar/0.1.0",
      revision: "0000000000000000000000000000000000000000"
  version "0.1.0"

  def install
    bin.install "scripts/bar.sh" => "bar"
    chmod 0755, bin/"bar"
  end

  test do
    assert_equal "foo", shell_output("#{bin}/bar bar").strip
    assert_equal "blah", shell_output("#{bin}/bar test").strip
    assert_equal "blah", shell_output("#{bin}/bar").strip
  end
end
```

## Reusable Actions

There are **5** composite actions. Each release workflow uses `script-version-management` → `script-tag-management` → `script-repository-dispatch`; each formula-bump workflow uses `script-formula-update` → `script-create-pr`.

### script-version-management

**Purpose**: Version calculation and management

**Inputs**:
- `formula_file`: Path to formula file
- `version_bump`: Version bump type (patch/minor/major)
- `prefix`: Tag prefix (e.g., "scripts/foo")

**Outputs**:
- `current_version`: Current version from formula
- `next_version`: Next version after bump
- `next_tag`: Next tag with prefix

**Features**:
- Extracts current version from formula file
- Supports semantic versioning (patch/minor/major)
- Generates prefixed tags
- Handles version parsing and calculation

### script-tag-management

**Purpose**: Git tag creation and management

**Inputs**:
- `tag`: Tag to create
- `version`: Version number
- `script_name`: Name of the script
- `commit_sha`: Commit SHA to tag

**Outputs**:
- `tag_exists`: Whether tag already exists
- `tag_created`: Whether tag was created

**Features**:
- Checks if tag already exists
- Creates annotated tags with descriptive messages
- Pushes tags to remote repository
- Configures Git user for automation

### script-repository-dispatch

**Purpose**: Trigger downstream workflows

**Inputs**:
- `event_type`: Type of event to dispatch
- `tag`: Tag that triggered the event
- `version`: Version number
- `commit`: Commit SHA
- `script_name`: Name of the script
- `formula_file`: Formula file name
- `binary_name`: Binary name for the formula
- `token`: GitHub token

**Outputs**:
- `dispatched`: Whether dispatch was successful

**Features**:
- Sends repository dispatch events
- Provides comprehensive metadata
- Handles both automatic and manual dispatch
- Includes error handling and logging

### script-formula-update

**Purpose**: Update Homebrew formulas

**Inputs**:
- `formula_file`: Path to formula file
- `tag`: New tag
- `revision`: New revision (commit SHA)
- `version`: New version

**Outputs**:
- `updated`: Whether formula was updated

**Features**:
- Updates tag, revision, and version in formula files
- Uses cross-platform sed patterns
- Validates updates with sanity checks
- Handles formula file parsing and updating

### script-create-pr

**Purpose**: Create pull requests for formula updates

**Inputs**:
- `formula_file`: Path to formula file
- `binary_name`: Binary name for the formula
- `version`: Version number
- `tag`: Tag that triggered the update
- `revision`: Commit SHA
- `script_name`: Name of the script
- `event_name`: GitHub event name
- `token`: GitHub token

**Outputs**:
- `pr_number`: Pull request number
- `pr_url`: Pull request URL

**Features**:
- Wraps `peter-evans/create-pull-request`, pinned to a commit SHA (v8)
- `sign-commits: true` for verified commits
- Deterministic branch `bump-formula-<binary>-<version>` — duplicate runs collapse into one PR
- Creates descriptive PR titles and bodies; auto-deletes the branch after merge

## Workflows

### Script Release Workflows

#### script-foo-release.yml

**Purpose**: Release foo script

**Triggers**:
- Push to `scripts/foo.sh`
- Manual dispatch with version bump options

**Steps**:
1. Checkout repository
2. Calculate version
3. Create and push tag
4. Trigger formula update
5. Generate summary

#### script-bar-release.yml

**Purpose**: Release bar script

**Triggers**:
- Push to `scripts/bar.sh`
- Manual dispatch with version bump options

**Steps**:
1. Checkout repository
2. Calculate version
3. Create and push tag
4. Fire per-script `repository_dispatch` (`foo-bump` / `bar-bump`)
5. Generate summary

### Formula Bump Workflows

Each script has its own bump workflow — there is no shared bump workflow.

#### script-foo-formula-bump.yml / script-bar-formula-bump.yml

**Purpose**: Update the matching formula when its script is released

**Triggers** (each workflow subscribes only to its own):
- `repository_dispatch` of its own type (`foo-bump` / `bar-bump`)
- Push of its own tag glob (`scripts/foo/*` / `scripts/bar/*`) — fallback path
- `workflow_dispatch`

**Concurrency**: guarded (`group: formula-bump-foo` / `formula-bump-bar`, `cancel-in-progress: false`) so overlapping releases of the same script serialize.

**Steps**:
1. Checkout repository (full)
2. Resolve version info (fixed per-script identity; from dispatch payload or the pushed tag)
3. Update formula
4. Create pull request (deterministic branch dedupes duplicate runs)

## Usage Examples

### Testing Scripts Locally

```bash
# Test foo.sh
./scripts/foo.sh foo    # Output: bar
./scripts/foo.sh test   # Output: blah
./scripts/foo.sh --help # Show help

# Test bar.sh
./scripts/bar.sh bar    # Output: foo
./scripts/bar.sh test   # Output: blah
./scripts/bar.sh --help # Show help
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
brew install foo
brew install bar

# Use the scripts
foo foo    # Output: bar
bar bar    # Output: foo
```

### Using Reusable Actions

```yaml
# Version management (used by the release workflows)
- uses: ./.github/actions/script-version-management
  with:
    formula_file: "foo.rb"
    version_bump: "minor"
    prefix: "scripts/foo"

# Formula update (used by the bump workflows)
- uses: ./.github/actions/script-formula-update
  with:
    formula_file: "foo.rb"
    tag: "scripts/foo/1.2.3"
    revision: "abc123..."
    version: "1.2.3"
```

## Development Workflow

### Adding a New Script

1. **Create Script**: Add script to `scripts/` directory
2. **Create Formula**: Add formula to `Formula/` directory
3. **Create Release Workflow**: Copy an existing `script-*-release.yml`, update the names/`paths`/`prefix`/`event_type`
4. **Create Formula-Bump Workflow**: Copy an existing `script-*-formula-bump.yml`, update the dispatch `types`, tag glob, fixed identity, and `concurrency.group`
5. **Test**: Test the complete pipeline

### Modifying Existing Scripts

1. Make changes to script files
2. Commit and push to main branch
3. Workflow automatically detects changes and creates release
4. Formula gets updated automatically via pull request

### Adding New Actions

1. Create action directory in `.github/actions/`
2. Add `action.yml` file with action definition
3. Implement action logic
4. Add error handling and validation
5. Update documentation
6. Test thoroughly

## Troubleshooting

### Common Issues

1. **Script not detected**: Ensure script follows naming convention and has corresponding formula
2. **Tag already exists**: Check if version was already released
3. **Formula update fails**: Verify formula file exists and has correct format
4. **Permission denied**: Check GitHub token permissions
5. **Workflow not triggering**: Check workflow syntax and trigger conditions

### Debug Commands

```bash
# Check script syntax
bash -n scripts/foo.sh

# Test script locally
./scripts/foo.sh --help

# Check formula syntax
ruby -c Formula/foo.rb

# List all tags
git tag --list "scripts/foo/*"

# Check workflow runs
gh run list --workflow="script-foo-release.yml"

# View specific run logs
gh run view <run-id> --log
```

### Debugging Actions

A composite `action.yml` is workflow YAML, not a shell script — you cannot run it with `bash action.yml`. Instead:

```bash
# Option A: run the workflow locally with `act` (https://github.com/nektos/act)
act push

# Option B: add debug echo's to the action's run: block, push, and read the
# step output in the GitHub Actions run logs.

# Check action syntax
yamllint .github/actions/*/action.yml
```

## Best Practices

### Script Development

1. **Error Handling**: Use `set -e` and proper error messages
2. **Input Validation**: Validate all inputs and provide helpful messages
3. **Documentation**: Include comprehensive help and usage examples
4. **Testing**: Include test cases in formulas
5. **Conventions**: Follow naming and structure conventions

### Action Development

1. **Modular Design**: Keep actions small and focused
2. **Error Handling**: Include comprehensive error handling
3. **Validation**: Validate all inputs and outputs
4. **Documentation**: Document all inputs, outputs, and usage
5. **Testing**: Test actions thoroughly before use

### Workflow Development

1. **Reusability**: Use reusable actions where possible
2. **Error Handling**: Include proper error handling and recovery
3. **Logging**: Provide detailed logging and summaries
4. **Security**: Use minimal required permissions
5. **Maintenance**: Keep workflows up to date and documented

### Formula Development

1. **Conventions**: Follow Homebrew naming and structure conventions
2. **Testing**: Include comprehensive test cases
3. **Documentation**: Provide clear descriptions and homepages
4. **Versioning**: Use semantic versioning consistently
5. **Dependencies**: Specify required dependencies

## Contributing

### Getting Started

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

### Development Guidelines

1. **Code Quality**: Follow existing patterns and conventions
2. **Testing**: Test all changes thoroughly
3. **Documentation**: Update documentation for all changes
4. **Commits**: Use clear, descriptive commit messages
5. **Pull Requests**: Provide detailed descriptions of changes

### Review Process

1. **Automated Checks**: All workflows must pass
2. **Code Review**: Changes must be reviewed by maintainers
3. **Testing**: All changes must be tested
4. **Documentation**: Documentation must be updated
5. **Approval**: Changes must be approved before merging

## Support

### Getting Help

1. **Documentation**: Check this documentation first
2. **Issues**: Search existing GitHub issues
3. **Discussions**: Use GitHub discussions for questions
4. **Pull Requests**: Submit pull requests for improvements

### Reporting Issues

1. **Check Existing**: Search for similar issues first
2. **Provide Details**: Include reproduction steps and error messages
3. **Include Logs**: Provide relevant logs and context
4. **Be Specific**: Describe the expected vs actual behavior

### Feature Requests

1. **Check Existing**: Search for similar requests first
2. **Describe Use Case**: Explain why the feature is needed
3. **Provide Examples**: Show how the feature would be used
4. **Consider Impact**: Think about the impact on existing users