# Diagnostic Transcript — Windows Guest

| Command | Expected | Got | Concluded |
| --- | --- | --- | --- |
| `netsh interface show interface` | `Ethernet` Enabled and Connected | `Enabled / Connected / Dedicated / Ethernet` | Network adapter is up; Layer 1/2 is fine, check IP configuration next |
| `ipconfig /all` | Valid IPv4 (e.g. `10.0.2.x`), `DHCP Enabled: Yes`, IPv4 gateway | `DHCP Enabled: No`, APIPA `169.254.97.211/16`, no IPv4 gateway ([evidence](evidence/win-ipconfig-before.txt)) | IPv4 is broken: DHCP is disabled and Windows fell back to APIPA |
| `ping 8.8.8.8` | 4 replies | `PING: transmit failed. General failure.` (100% loss) | Confirmed no external IPv4 connectivity |
| `netsh interface ip show config` | DHCP enabled, valid IP and DNS | `DHCP enabled: No`, IP `169.254.97.211`, Statically Configured DNS `None` ([evidence](evidence/win-netsh-before.txt)) | Root cause found: DHCP was turned off with no valid static IP, gateway, or DNS |
| `netsh interface ip set address name="Ethernet" source=dhcp` | Command succeeds without error | Succeeded (no error output) | Re-enabled DHCP for IPv4 address and gateway |
| `netsh interface ip set dns name="Ethernet" source=dhcp` | Command succeeds without error | Succeeded (no error output) | Re-enabled DHCP for DNS servers |
| `ipconfig /all` | `DHCP Enabled: Yes`, valid IPv4 and gateway | `DHCP Enabled: Yes`, IPv4 `[10.0.2.x]`, Gateway `[10.0.2.2]` | Adapter received a valid lease from DHCP |
| `ping 8.8.8.8` & `ping google.com` | 4 replies, 0% loss | 4 replies for both, 0% loss | Connectivity and DNS resolution restored; reboot to verify persistence |
| `shutdown /r /t 0` | Clean reboot | Rebooted | Testing persistence after restart |
| `ipconfig /all`, `ping [10.0.2.2]`, `ping 8.8.8.8`, `ping google.com` *(after reboot)* | Valid DHCP lease and replies from gateway, IP, and domain | All succeeded, 0% loss ([evidence](evidence/win-after-reboot.txt)) | Fix survived reboot; Windows machine is fully restored |
