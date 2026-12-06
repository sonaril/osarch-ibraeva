# Lab 7 — CLI dojo
Pair: Ibraeva Nursaya · Started: 14:24 · Finished: 15:51

| # | Challenge | Command | Time |
|---|-----------|---------|------|
| 1 | Print the current folder | cd | 14:26 |
| 2 | Create C:\dojo\a\b\c | mkdir C:\dojo\a\b\c | 14:26 |
| 3 | Write today's date into info.txt | date /t > C:\dojo\info.txt | 14:27 |
| 4 | Append computer name, print file | hostname >> C:\dojo\info.txt ; type C:\dojo\info.txt | 14:27 |
| 5 | Home folder and computer name | echo %USERPROFILE% ; echo %COMPUTERNAME% | 14:28 |
| 6 | net*.exe in System32 | dir C:\Windows\System32\net*.exe | 14:29 |
| 7 | Count .dll files in System32 | dir /b C:\Windows\System32\*.dll \| find /c /v "" | 14:29 |
| 8 | IPv4 address and default gateway | ipconfig \| findstr "IPv4 Gateway" | 14:29 |
| 9 | MAC address | getmac | 14:29 |
| 10 | Ping gateway twice | ping -n 2 10.0.2.1 | 14:32 |
| 11 | IP of ubuntu.com and DNS server | nslookup ubuntu.com | 14:33 |
| 12 | Route to 8.8.8.8 without name lookups | tracert -d 8.8.8.8 | 14:33 |
| 13 | PID listening on port 135 | netstat -ano \| findstr :135 | 14:33 |
| 14 | PID to program name | tasklist /fi "PID eq 588" | 14:40 |
| 15 | Start Notepad, end it | start notepad ; taskkill /im notepad.exe | 14:43 |
| 16 | svchost.exe and its services | tasklist /svc /fi "imagename eq svchost.exe" | 14:44 |
| 17 | Files in C:\Windows\Logs changed in last 7 days | forfiles /p C:\Windows\Logs /s /d +11/29/2026 /c "cmd /c echo @path @fdate" | 15:03 |
| 18 | Last boot time (Administrator) | systeminfo \| findstr /C:"Boot Time" | 14:55 |
| 19 | Mirror C:\dojo to C:\dojo-copy, skip *.txt, log | robocopy C:\dojo C:\dojo-copy /MIR /XF *.txt /R:1 /W:1 /LOG:%USERPROFILE%\robocopy.log | 15:04 |
| 20 | Check system files without repairing (Administrator) | sfc /verifyonly | 15:03 |

Result of 20: "Windows Resource Protection did not find any integrity violations" — the protected system files are intact; /verifyonly only checks and repairs nothing.

## Read the help
- 17: forfiles /? — the /D switch with + selects files modified on or after the given date, while -dd selects files older than dd days; so for "last 7 days" I used /D +11/29/2026 (today minus 7 days).
- 19: robocopy /? — /MIR mirrors a tree (/E plus /PURGE), /XF excludes files by name or wildcard, /LOG:file writes the output to a log file.

## Five hardest
evidence/output-for-five-hardest.txt — output of challenges 13, 16, 17, 18, 19.

## What did not work the first time
- 10: I typed ping -n 2 <10.0.2.1> with angle brackets; CMD treats < and > as redirection, so it printed "The syntax of the command is incorrect". Without the brackets it worked.
- 15: taskkill /im notepad.exe printed an ERROR for one Notepad process (it can only be ended with /F); the Notepad I started was ended successfully, and tasklist then showed no Notepad left. I did not use /F.
- 20: the first sfc /verifyonly was run in a normal window and said an administrator console is required; in the Administrator window it worked.
- 17: in a normal window forfiles printed "Access is denied" for C:\Windows\Logs\MeasuredBoot and \Telephony (protected folders); all other files were listed, and Administrator rights are not needed for this task.
- The VM froze while Windows Update was installing; I powered it off, checked that C:\dojo, C:\dojo-copy and robocopy.log were intact, and then built the evidence file. After the reboot the service PIDs (challenge 16) and the boot time (challenge 18) in the evidence file differ from the first run; the PID 588 for port 135 (challenges 13 and 14) stayed the same.
- 12: tracert showed only one hop (the VM network is NAT in VirtualBox).

## AI use
Claude: suggested command syntax and explained errors; I ran every command myself in the guest.
