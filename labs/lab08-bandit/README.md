# Lab 8 — Bandit 0–12, and my first bash script
Pair: Zhanat Nurtas / Ibraeva Nursaya · Driver first half: <кто>
Machine: <host>, guest lab01-ubuntu (Ubuntu Server)
Date: 13.12.2026

## Levels

| Level | Command | Reasoning (one sentence) |
| :--- | :--- | :--- |
| 0 → 1 | `cat readme` | The level goal states the password is in a file named `readme` in the home directory, which `ls` confirmed. |
| 1 → 2 | `cat ./-` | Because `cat -` reads from standard input, prefixing the filename with `./` forces `cat` to treat `-` as a file path in the current directory. |
| 2 → 3 | `cat "./--spaces in this filename--"` | Wrapping the path in double quotes prevents the shell from splitting the filename on spaces into separate arguments, while `./` prevents leading dashes from being parsed as options. |
| 3 → 4 | `ls -la inhere && cat inhere/...Hiding-From-You` | The goal mentions a hidden file inside `inhere`, so `ls -la` was needed to reveal dotfiles starting with `.` before reading the file with `cat`. |
| 4 → 5 | `file inhere/* && cat inhere/-file07` | Since only one file is human-readable, running `file` on every entry in `inhere/` identified `-file07` as `ASCII text` among binary data files. |
| 5 → 6 | `find inhere -type f -size 1033c ! -executable -exec cat {} +` | The goal specifies three exact file attributes—human-readable regular file, 1033 bytes (`1033c`), and not executable (`! -executable`)—which `find` filters directly. |
| 6 → 7 | `find / -user bandit7 -group bandit6 -size 33c 2>/dev/null -exec cat {} +` | Searching from `/` with owner, group, and 33-byte size filters locates the target file anywhere on the system while `2>/dev/null` hides permission-denied noise. |
| 7 → 8 | `grep "millionth" data.txt` | Because the password sits next to the word `millionth` inside a large text file, `grep` filters and prints only the matching line. |
| 8 → 9 | `sort data.txt \| uniq -u` | `uniq -u` prints only lines that appear once, and sorting `data.txt` first is required because `uniq` only compares adjacent lines. |
| 9 → 10 | `strings data.txt \| grep "==="` | Since `data.txt` is binary data containing a human-readable password preceded by several `=` characters, `strings` extracts printable sequences and `grep` isolates the marked lines. |
| 10 → 11 | `base64 -d data.txt` | The level page states `data.txt` contains Base64-encoded data, so `base64 -d` decodes it back into plain text. |
| 11 → 12 | `tr 'A-Za-z' 'N-ZA-Mn-za-m' < data.txt` | All uppercase and lowercase letters were rotated by 13 positions (ROT13), so `tr` maps each alphabetical half to the opposite half to restore the original text. |
| 12 → 13 | `cd "$(mktemp -d)" && cp ~/data.txt . && xxd -r data.txt > data.bin` (followed by iterative `file` and `gunzip` / `bunzip2` / `tar -xf`) | Working in a writable temporary directory, `xxd -r` reversed the hexdump into binary data, and running `file` after each step revealed whether to unpack the next layer with `gunzip`, `bunzip2`, or `tar -xf` until plain ASCII text remained. |

## The script

`scripts/bandit.sh` takes one argument, the level number, and connects to `bandit<level>` on `bandit.labs.overthewire.org`, port `2220`. It refuses with a message on standard error and exit code 1 if the argument is missing, is not a number, or is above 34.

```bash
./scripts/bandit.sh <level>
```

## What did not work the first time
- On level 0 I typed the password wrong several times and got `Permission denied`; the connection was closed after three attempts. The password is typed blind (nothing is echoed), so I retyped it slowly and with the English keyboard layout.
- I ran `sudo apt install shellcheck` while logged in to the Bandit server and got `sudo must be owned by uid 0`. I was on the game server, not in my own VM; ShellCheck has to be installed in my own Ubuntu guest.
- <добавь свой пример с уровней, например `cat -` на уровне 1 завис>

## Evidence
