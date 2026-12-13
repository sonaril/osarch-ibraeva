# Lab 8 — Bandit 0–12, and my first bash script
Pair: Zhanat Nurtas / Ibraeva Nursaya 
Date: 13.12.2026

## Levels

| Level | Command | Reasoning (one sentence) |
| :--- | :--- | :--- |
| 0 → 1 | `cat readme` | The level page says the password is in a file called `readme` in the home folder, `ls` showed me that file, and `cat` printed it. |
| 1 → 2 | `cat ./-` | The file is called `-`, but `cat -` means "read standard input" (my first try just hung), so I wrote `./-` to turn it into an ordinary path. |
| 2 → 3 | `cat "./--spaces in this filename--"` | The name contains spaces and starts with dashes, so the quotes keep it as one argument and the `./` stops `cat` from reading the dashes as options. |
| 3 → 4 | `ls -la inhere`, then `cat inhere/<hidden file>` | The file is hidden (its name starts with a dot), so plain `ls` shows nothing in `inhere` and I needed `ls -la` to see it. |
| 4 → 5 | `file inhere/*`, then `cat inhere/-file07` | Only one of the files holds readable text, and `file` tells me the type of each one, so I picked the one reported as ASCII text. |
| 5 → 6 | `find inhere -type f -size 1033c ! -executable -exec cat {} +` | The goal gives exact properties (1033 bytes, not executable), and `find` can test both, so it left me the one matching file to print. |
| 6 → 7 | `find / -user bandit7 -group bandit6 -size 33c 2>/dev/null -exec cat {} +` | The file could be anywhere on the server, so I searched from `/` by owner, group and size, and sent the "permission denied" noise to `/dev/null`. |
| 7 → 8 | `grep "millionth" data.txt` | The password is on the line next to the word `millionth` in a huge file, and `grep` prints only that line. |
| 8 → 9 | `sort data.txt \| uniq -u` | I need the one line that appears once, `uniq -u` shows unique lines, and the file must be sorted first because `uniq` only compares neighbouring lines. |
| 9 → 10 | `strings data.txt \| grep "=="` | The file is mostly binary, so `strings` pulls out the readable parts and `grep` keeps the line with the several `=` signs in front of the password. |
| 10 → 11 | `base64 -d data.txt` | The level page says the file is Base64, so decoding it with `base64 -d` gives back the text. |
| 11 → 12 | `tr 'A-Za-z' 'N-ZA-Mn-za-m' < data.txt` | The text was rotated by 13 letters (ROT13), and `tr` maps each letter to the one 13 places away, which undoes it. |
| 12 → 13 | `cd "$(mktemp -d)"`, `cp ~/data.txt .`, `xxd -r data.txt > data.bin`, then `file` and `gunzip` / `bunzip2` / `tar -xf` | My home folder is read-only, so I worked in a temporary folder, turned the hexdump back into binary with `xxd -r`, and after each step used `file` to see which unpacking tool the next layer needed until plain text was left. |

## The script

`scripts/bandit.sh` takes one argument, the level number, and runs `ssh bandit<N>@bandit.labs.overthewire.org -p 2220`. It stops with a message on standard error and exit code 1 when the argument is missing, is not a number, or is above 34 (the game's last level). There is no password in the script, SSH asks for it itself.

```bash
./scripts/bandit.sh <level>
```

## What did not work the first time
- On level 0 I typed the password wrong several times and got `Permission denied`, then the connection closed. The password is typed blind (nothing is echoed), so I retyped it slowly with the English keyboard layout.
- I ran `sudo apt install shellcheck` while logged in to the Bandit server and got `sudo must be owned by uid 0`. I was on the game server, not in my own VM, so I logged out and installed it in the VM.
- My first version of the script failed with `syntax error near unexpected token 'then'` on line 3. I printed that line with `sed -n 3p scripts/bandit.sh` and saw I had typed `if[[` without a space; bash only knows `if` when it is a separate word. After fixing it, `bash -n scripts/bandit.sh` printed nothing, so the syntax was fine.
- The next error was `invalid regular expression '^[0-9]+$': Unmatched [` on line 5: I had mistyped the brackets in the number check, and a leftover `exit 1; fi` line from an earlier edit was still in the file. I retyped the line and deleted the leftover one.
- I created `bandit.sh` in Notepad on Windows, but the file was 0 bytes when I looked at it (`dir` showed `Length 0`), so it never reached the VM through git. I recreated the script inside the VM instead, where line endings are also correct (LF, not CRLF).
- When I committed the script, the whole terminal session (the `cat > ... <<'EOF'` command and its output) ended up inside `scripts/bandit.sh`, and `bash -n` reported a syntax error on line 35. I replaced the file with only the script code.

## Evidence
- [evidence/script-run-level-5.txt](evidence/script-run-level-5.txt) — the script connecting as bandit5
- [evidence/script-run-no-argument.txt](evidence/script-run-no-argument.txt) — the refusal and its exit code
- [evidence/shellcheck-clean.txt](evidence/shellcheck-clean.txt) — ShellCheck with no findings

