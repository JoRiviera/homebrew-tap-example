# Homebrew Formulas

This directory contains Homebrew formulas for the example scripts.

## Formulas

### foo.rb
- **Script**: `scripts/foo.sh`
- **Binary**: `foo`
- **Description**: Example foo script - prints 'bar' when input is 'foo', otherwise 'blah'

### bar.rb
- **Script**: `scripts/bar.sh`
- **Binary**: `bar`
- **Description**: Example bar script - prints 'foo' when input is 'bar', otherwise 'blah'

## Formula Structure

Each formula follows the standard Homebrew structure:

```ruby
class ScriptName < Formula
  desc "Description of the script"
  homepage "https://github.com/JoRiviera/homebrew-tap-example"
  url "https://github.com/JoRiviera/homebrew-tap-example.git",
      using:    :git,
      tag:      "scripts/script-name/0.1.0",
      revision: "<full 40-char commit SHA>"
  version "0.1.0"

  def install
    bin.install "scripts/script-name.sh" => "binary-name"
    chmod 0755, bin/"binary-name"
  end

  test do
    # Test cases
  end
end
```

## Key Components

### URL and Versioning
- Uses Git download strategy
- References specific tags for versioning
- Includes revision (commit SHA) for reproducibility

### Installation
- Installs script as binary in `bin/` directory
- Sets executable permissions
- Follows Homebrew conventions

### Testing
- Includes test cases to verify functionality
- Tests expected input/output behavior
- Ensures script works after installation

## Automated Updates

Formulas are automatically updated when scripts are released:

1. **Script Release**: When a script is modified and tagged
2. **Version Detection**: Workflow detects the new tag and version
3. **Formula Update**: Formula is updated with new tag, revision, and version
4. **Pull Request**: Changes are submitted via pull request
5. **Review and Merge**: Changes are reviewed and merged

## Manual Updates

To manually update a formula (GNU `sed`; on macOS/BSD install GNU coreutils or use `gsed`):

```bash
# Update tag
sed -i 's/tag:\s*"[^"]*"/tag:      "scripts\/foo\/1.2.3"/g' Formula/foo.rb

# Update revision
sed -i 's/revision:\s*"[0-9a-f]\{40\}"/revision: "abc123..."/g' Formula/foo.rb

# Update version
sed -i 's/^\s*version\s*"[0-9][^"]*"/  version "1.2.3"/g' Formula/foo.rb
```

## Installing via Homebrew

```bash
# Add the tap (Homebrew strips the leading "homebrew-" from the repo name)
brew tap joriviera/tap-example https://github.com/JoRiviera/homebrew-tap-example.git

# Install (tap-qualified, or bare once the tap is added)
brew install joriviera/tap-example/foo
brew install foo
```

## Testing Formulas

Test formulas locally:

```bash
# Install formula
brew install --build-from-source Formula/foo.rb

# Test binary
foo foo    # Should output: bar
foo test   # Should output: blah

# Run formula tests
brew test foo
```

## Version Management

### Tag Format
- `scripts/foo/1.2.3`
- `scripts/bar/1.2.3`

### Version Format
- Semantic versioning: `1.2.3`
- No 'v' prefix in version field
- Tag includes prefix for organization

### Revision Format
- Full 40-character commit SHA
- Ensures exact commit reference
- Provides reproducibility

## Dependencies

Formulas can specify dependencies:

```ruby
depends_on "jq"        # External dependency
depends_on "awscli"    # External dependency
```

Current formulas have no external dependencies.

## Best Practices

1. **Descriptive Names**: Use clear, descriptive class and binary names
2. **Comprehensive Tests**: Include test cases for all functionality
3. **Version Pinning**: Use specific tags and revisions
4. **Documentation**: Include clear descriptions and homepages
5. **Conventions**: Follow Homebrew naming and structure conventions

## Troubleshooting

### Common Issues

1. **Installation Fails**: Check script permissions and syntax
2. **Tests Fail**: Verify script behavior and test cases
3. **Version Mismatch**: Ensure tag and version are consistent
4. **Missing Dependencies**: Add required dependencies to formula

### Debug Commands

```bash
# Check formula syntax
ruby -c Formula/foo.rb

# Validate formula
brew audit Formula/foo.rb

# Test installation
brew install --build-from-source Formula/foo.rb

# Check installed binary
which foo
foo --help
```

## Contributing

When adding new formulas:
1. Follow existing naming conventions
2. Include comprehensive test cases
3. Update this README
4. Test installation and functionality
5. Ensure automated updates work correctly