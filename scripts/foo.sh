#!/bin/bash

# foo.sh - Example script for repository template
# When input is "foo" it prints "bar", otherwise "blah"

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output.
# Logs go to STDERR so STDOUT carries only the payload (bar/blah).
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1" >&2
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1" >&2
}

print_header() {
    echo -e "${BLUE}[FOO]${NC} $1" >&2
}

# Function to show usage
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

# Main function
main() {
    local input="${1:-}"
    
    # Show help if requested
    if [[ "$input" == "--help" || "$input" == "-h" ]]; then
        show_usage
        exit 0
    fi
    
    print_header "Processing input: '$input'"
    
    # Check if input is "foo"
    if [[ "$input" == "foo" ]]; then
        print_status "Input is 'foo' - outputting 'bar'"
        echo "bar"
    else
        print_status "Input is not 'foo' - outputting 'blah'"
        echo "blah"
    fi
}

# Run the main function with all arguments
main "$@"