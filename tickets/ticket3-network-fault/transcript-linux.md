# Diagnostic Transcript — Ubuntu Linux Guest

| Command | Expected | Got | Concluded |
| --- | --- | --- | --- |
| `ip link` | `enp0s3` in state `UP` | `enp0s3: ... state UP` | Interface is up; Layer 1/2 is fine, check IP address next |
| `ip addr` | DHCP IPv4 in VirtualBox NAT (`10.0.2.x/24`) | Static `10.0.9.15/24` (`valid_lft forever`) ([evidence](evidence/linux-ip-addr-before.txt)) | Suspicious static IP in wrong subnet; check routing table next |
| `ip route` | `default via 10.0.2.x` | Only `10.0.9.0/24 dev enp0s3 proto kernel scope link src 10.0.9.15` — no default route ([evidence](evidence/linux-route-before.txt)) | Missing default route explains why external traffic fails |
| `ping -c 4 8.8.8.8` | 4 replies | `ping: connect: Network is unreachable` | Confirmed no route to the internet |
| `cat /etc/netplan/*.yaml` | View netplan configuration | `Permission denied` | **minor dead end:** netplan file is root-readable only; re-run with `sudo` |
| `sudo cat /etc/netplan/*.yaml` | `dhcp4: true` | `dhcp4: false`, static `10.0.9.15/24`, default route via `10.0.2.1` ([evidence](evidence/linux-netplan-before.txt)) | Root cause found: static IP (`10.0.9.15/24`) and gateway (`10.0.2.1`) are in different subnets, so the kernel drops the default route |
| `sudo nano /etc/netplan/00-installer-config.yaml` | Edit config to enable DHCP | Changed `enp0s3` to `dhcp4: true` and removed mismatched static IP/route/DNS | Fixed persistent configuration |
| `sudo netplan apply` | Apply config without errors | Applied cleanly | New network configuration active |
| `ip addr` & `ip route` | Valid DHCP IP and `default via ...` route | IPv4 `[10.0.2.x/24]`, `default via [10.0.2.2]` | Interface obtained valid address and default gateway |
| `ping -c 4 8.8.8.8` & `ping -c 4 google.com` | 4 replies, 0% loss | 4 replies for both, 0% loss | Internet access and DNS resolution restored; reboot to verify persistence |
| `sudo reboot` | Clean reboot | Rebooted | Testing persistence after restart |
| `ip addr`, `ip route`, `ping -c 4 [10.0.2.2]`, `ping -c 4 8.8.8.8`, `ping -c 4 google.com` *(after reboot)* | Valid DHCP lease, default route, and replies | All succeeded, 0% loss ([evidence](evidence/linux-after-reboot.txt)) | Fix survived reboot; Linux machine is fully restored |
