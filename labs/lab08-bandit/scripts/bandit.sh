#!/usr/bin/env bash
set -euo pipefail

# bandit.sh - connect to a Bandit level by its number (levels 0-12)
# Usage: ./scripts/bandit.sh <level>

if [[ $# -ne 1 ]]; then
    echo "Error: exactly one argument is required, the level number." >&2
    echo "Usage: $0 <level>" >&2
    exit 1
fi

level="$1"

if [[ ! "$level" =~ ^[0-9]+$ ]]; then
    echo "Error: '$level' is not a number, please give digits only." >&2
    echo "Usage: $0 <level>" >&2
    exit 1
fi

if (( 10#$level > 12 )); then
    echo "Error: level $level is outside the range 0-12." >&2
    exit 1
fi

user="bandit${level}"
ssh "${user}@bandit.labs.overthewire.org" -p 2220
