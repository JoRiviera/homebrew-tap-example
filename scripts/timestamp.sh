#!/bin/bash

# timestamp.sh - Print the current timestamp
#
# Default output is an ISO-8601 UTC timestamp (e.g. 2026-07-08T13:45:12Z).
# Options let you switch to unix-epoch seconds, local time, or an arbitrary
# `date` format string.
#
# Like foo.sh/bar.sh: all log/status lines go to STDERR (`>&2`); ONLY the
# timestamp payload is written to STDOUT, so callers (and the Homebrew
# `test do` block) can capture it cleanly.

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output.
# Logs go to STDERR so STDOUT carries only the timestamp payload.
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1" >&2
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1" >&2
}

print_header() {
    echo -e "${BLUE}[TIMESTAMP]${NC} $1" >&2
}

# Function to show usage
show_usage() {
    echo "Usage: $0 [options] [+FORMAT]"
    echo ""
    echo "Description:"
    echo "  Prints the current timestamp. Default is ISO-8601 in UTC."
    echo ""
    echo "Options:"
    echo "  --epoch        Print unix time (seconds since 1970-01-01T00:00:00Z)"
    echo "  --utc          Force UTC (default)"
    echo "  --local        Use the local timezone instead of UTC"
    echo "  +FORMAT        Pass a custom format string straight to date(1)"
    echo "  --help, -h     Show this help"
    echo ""
    echo "Examples:"
    echo "  $0                 # Output: 2026-07-08T13:45:12Z"
    echo "  $0 --epoch         # Output: 1783345512"
    echo "  $0 --local         # Output: 2026-07-08T15:45:12+0200"
    echo "  $0 +%Y-%m-%d       # Output: 2026-07-08"
}

# Main function
main() {
    local use_utc=1        # default to UTC
    local mode="iso"       # iso | epoch | custom
    local custom_format="" # populated when a +FORMAT arg is given

    # Parse arguments. Order is flexible; the last mode-setting flag wins.
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --help | -h)
                show_usage
                exit 0
                ;;
            --epoch)
                mode="epoch"
                ;;
            --utc)
                use_utc=1
                ;;
            --local)
                use_utc=0
                ;;
            +*)
                mode="custom"
                custom_format="$1"
                ;;
            *)
                print_error "Unknown argument: '$1'"
                show_usage
                exit 1
                ;;
        esac
        shift
    done

    # Build the date(1) argument list based on the resolved mode.
    local -a date_args=()
    if [[ "$use_utc" -eq 1 ]]; then
        date_args+=("-u")
    fi

    case "$mode" in
        epoch)
            print_header "Emitting unix epoch seconds"
            date_args+=("+%s")
            ;;
        custom)
            print_header "Emitting custom format: '$custom_format'"
            date_args+=("$custom_format")
            ;;
        iso)
            local zone="UTC"
            [[ "$use_utc" -eq 1 ]] || zone="local time"
            print_header "Emitting ISO-8601 timestamp ($zone)"
            if [[ "$use_utc" -eq 1 ]]; then
                # Trailing Z marks UTC explicitly.
                date_args+=("+%Y-%m-%dT%H:%M:%SZ")
            else
                # Local time keeps a numeric UTC offset (e.g. +0200).
                date_args+=("+%Y-%m-%dT%H:%M:%S%z")
            fi
            ;;
    esac

    # Only the timestamp payload reaches STDOUT.
    date "${date_args[@]}"
}

# Run the main function with all arguments
main "$@"
