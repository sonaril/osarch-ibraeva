#!/usr/bin/env bash
set -euo pipefail

if [[ "$#" -ne 1 ]]; then
    echo "Error: Exactly one level number is required." >&2
    echo "Usage: $0 <level>" >&2
    exit 1
fi

level="$1"

if [[ ! "$level" =~ ^[0-9]+$ ]]; then
    echo "Error: Level must be a non-negative integer, got '$level'." >&2
    echo "Usage: $0 <level>" >&2
    exit 1
fi

if [[ "$level" -gt 34 ]]; then
    echo "Error: Bandit levels range from 0 to 34, got '$level'." >&2
    exit 1
fi

user="bandit${level}"
host="bandit.labs.overthewire.org"

exec ssh "${user}@${host}" -p 2220
bandit.sh: I need exactly one argument, the level number.
Usage: ./scripts/bandit.sh <level>
