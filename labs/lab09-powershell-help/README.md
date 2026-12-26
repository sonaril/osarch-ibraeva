# Lab 9 — The help-system scavenger hunt

Driver first half: Ibrayeva
Pair: Zhanat Nurtas
Machine: DESKTOP-UNL184I (Windows 10.0.26300, VirtualBox guest), PowerShell 7.7.1
Date: 26.12.2026

## Step 3 — The fifteen questions

### Q1 — stop a service
**Answer:** The cmdlet is `Stop-Service`, and the parameter that stops it even when other services depend on it is `-Force` ("Forces the cmdlet to stop a service even if that service has dependent services.").
**Path:** `Get-Command -Verb Stop -Noun Service` → `Get-Help Stop-Service -Examples` → `Get-Help Stop-Service -Parameter Force`

### Q2 — list folder contents recursively
**Answer:** The cmdlet is `Get-ChildItem`, and the parameter to go into every subfolder is `-Recurse`.
**Path:** `Get-Command *ChildItem*` → `Get-Help Get-ChildItem -Parameter Recurse`

### Q3 — show hidden files
**Answer:** The parameter is `-Force`. Yes, there is more than one way: on Windows (FileSystem provider) you can also use `-Attributes Hidden` (or `-Attributes Hidden,System` for both), as well as the `-Hidden` switch.
**Path:** `Get-Help Get-ChildItem -Parameter Force` → `Get-Help Get-ChildItem -Parameter Attributes`

### Q4 — 20 newest events from the System log
**Answer:** `Get-WinEvent -LogName System -MaxEvents 20`
**Path:** `Get-Help Get-WinEvent -Parameter LogName` → `Get-Help Get-WinEvent -Parameter MaxEvents` → `Get-WinEvent -LogName System -MaxEvents 20`

### Q5 — does Get-Process -Name accept wildcards?
**Answer:** Yes. The help line says: `Accept wildcard characters?  true`.
**Path:** `Get-Help Get-Process -Parameter Name`

### Q6 — alias gci and other aliases for the same command
**Answer:** `gci` is an alias for `Get-ChildItem`. Other aliases for `Get-ChildItem` on my machine are `dir` and `ls`.
**Path:** `Get-Alias gci` → `Get-Alias -Definition Get-ChildItem`

### Q7 — every cmdlet with noun Item
**Answer:** There are **9** cmdlets with the noun `Item`: `Clear-Item`, `Copy-Item`, `Get-Item`, `Invoke-Item`, `Move-Item`, `New-Item`, `Remove-Item`, `Rename-Item`, and `Set-Item`.
**Path:** `Get-Command -Noun Item` → `(Get-Command -Noun Item).Count`

### Q8 — approved verb: Create or New?
**Answer:** The approved verb is `New` (not `Create`). The command that shows the list of approved verbs is `Get-Verb`.
**Path:** `Get-Command *Verb*` → `Get-Verb`

### Q9 — properties of a process object holding memory use
**Answer:** Examples of memory-related properties on `System.Diagnostics.Process`: `WorkingSet` / `WorkingSet64`, `PrivateMemorySize` / `PrivateMemorySize64`, `VirtualMemorySize` / `VirtualMemorySize64`, `PagedMemorySize` / `PagedMemorySize64`, and `PeakWorkingSet` / `PeakWorkingSet64`.
**Path:** `Get-Process | Get-Member -MemberType Property` → `Get-Process | Get-Member *Memory*`

### Q10 — full type name of Get-Service output
**Answer:** `System.Service.ServiceController#StartupType` (underlying .NET class `System.ServiceProcess.ServiceController`).
**Path:** `Get-Service | Get-Member`

### Q11 — about_ topic for comparison operators and case-sensitive equality
**Answer:** The topic is `about_Comparison_Operators`, and the case-sensitive equality operator is `-ceq`.
**Path:** `Get-Help about_*` → `Get-Help about_Comparison_Operators`

### Q12 — test TCP port 443 on example.com
**Answer:** `Test-NetConnection -ComputerName example.com -Port 443` (returned `TcpTestSucceeded : True`, `RemoteAddress : 172.66.147.243`).
**Path:** `Get-Command *NetConnection*` → `Get-Help Test-NetConnection -Parameter Port` → `Test-NetConnection -ComputerName example.com -Port 443`

### Q13 — what -WhatIf does and which about_ topic explains it
**Answer:** `-WhatIf` displays a message describing the effect of the command instead of actually executing it. The topic that explains it for every command that supports it is `about_CommonParameters`.
**Path:** `Get-Help about_*` → `Get-Help about_CommonParameters`

### Q14 — export to CSV without overwriting
**Answer:** The cmdlet is `Export-Csv`, and the parameter that stops it from overwriting an existing file is `-NoClobber`.
**Path:** `Get-Command *Csv*` → `Get-Help Export-Csv -Parameter NoClobber`

### Q15 — execution policy right now and changing it for your user only
**Answer:** Current execution policy on my machine: `RemoteSigned`. The cmdlet to change it is `Set-ExecutionPolicy`, and the parameter value that changes it only for your user is `-Scope CurrentUser`.
**Path:** `Get-ExecutionPolicy` → `Get-Help Set-ExecutionPolicy -Parameter Scope`

## CMD comparison

| # | Question topic | PowerShell 7 command | CMD equivalent |
| :--- | :--- | :--- | :--- |
| 1 | List services | `Get-Service` | `sc query state= all` |
| 2 | List processes | `Get-Process` | `tasklist` |
| 3 | Help for listing directory contents | `Get-Help Get-ChildItem -Parameter Recurse` | `dir /?` |

## Which was harder and why
Working in CMD was noticeably harder than in PowerShell 7. PowerShell uses a consistent `Verb-Noun` naming convention and a single help system (`Get-Command`, `Get-Help -Parameter`, `Get-Member`), so finding an unfamiliar command and inspecting its exact options follows the same predictable pattern every time. In CMD, each utility has its own syntax and flags (for example, `sc query state= all` requires a specific space after `=`, and `dir /?` outputs plain unstructured text instead of objects), which makes discovering and parsing information much slower without memorizing every command beforehand.

## What did not work the first time
1. When running `git commit` for the first time on the VM, Git returned `Author identity unknown` because `user.name` and `user.email` were not configured globally yet. Setting them with `git config --global` resolved the error.

## Evidence
* [evidence/help-session.txt](evidence/help-session.txt) — full PowerShell 7 transcript recorded with `Start-Transcript` covering all 15 questions.
* [evidence/cmd-equivalents.txt](evidence/cmd-equivalents.txt) — output of the three equivalent commands run in `cmd.exe`.
