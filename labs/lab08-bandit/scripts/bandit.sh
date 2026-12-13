mkdir -p scripts evidence
cat > scripts/bandit.sh <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

# bandit.sh - connect to a Bandit level by its number
# Usage: ./scripts/bandit.sh <level>

if [[ $# -ne 1 ]]; then
    echo "bandit.sh: I need exactly one argument, the level number." >&2
    echo "Usage: ./scripts/bandit.sh <level>" >&2
    exit 1
fi

level=$1

if [[ ! $level =~ ^[0-9]+$ ]]; then
    echo "bandit.sh: '$level' is not a number, please give digits only (for example 5)." >&2
    exit 1
fi

# The game has levels 0-34, so anything above that cannot exist
if (( 10#$level > 34 )); then
    echo "bandit.sh: level $level does not exist, the game goes from 0 to 34." >&2
    exit 1
fi

user="bandit${level}"
ssh "${user}@bandit.labs.overthewire.org" -p 2220
EOF
chmod +x scripts/bandit.sh
ls -l scripts
./scripts/bandit.sh
bandit.sh: I need exactly one argument, the level number.
Usage: ./scripts/bandit.sh <level>
