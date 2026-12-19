# Ticket 3 — The intern cannot see the shared folder

**Partners:** Zhanat Nurtas (Ubuntu Linux) & Ibraeva Nursaya (Windows)

## 1. What was asked

> **From:** Madina S. (Accounts) · **Subject:** internet not working on the new machines
>
> "The intern cannot open the shared folder and says the internet is broken. I checked on my machine and everything is fine. Both new computers have the problem. It was working on Friday. Please fix today, we have reporting."

## 2. What was actually needed

Madina's message gives two key clues: *"It was working on Friday"* means something changed in the configuration, and *"I checked on my machine and everything is fine"* means the office network and internet itself are **not** broken — the fault is local to the two new machines. What was missing from the report was which layer failed (adapter, IP addressing, routing, DNS, or firewall). We assumed the physical/virtual link was likely intact and diagnosed both machines from the bottom up via CLI only, aiming for a persistent fix that survives a reboot.

## 3. What I did

* **Windows ([transcript-windows.md](transcript-windows.md)):** Checked the adapter state (`netsh interface show interface`), then inspected IP settings (`ipconfig /all` and `netsh interface ip show config`).
  * **Root cause:** DHCP was disabled (`DHCP enabled: No`) with no static IPv4, gateway, or DNS configured, causing Windows to fall back to an APIPA address (`169.254.97.211/16`).
  * **Fix:** Re-enabled DHCP for both IP and DNS using `netsh interface ip set address` and `netsh interface ip set dns`, then rebooted and verified gateway, IP (`8.8.8.8`), and name (`google.com`) reachability.
* **Ubuntu Linux ([transcript-linux.md](transcript-linux.md)):** Checked the link (`ip link`), IP address (`ip addr`), routing table (`ip route`), and `/etc/netplan/00-installer-config.yaml`.
  * **Root cause:** Netplan had `dhcp4: false` with a static IP (`10.0.9.15/24`) in a different subnet from its configured gateway (`10.0.2.1`), causing the kernel to drop the default route.
  * **Fix:** Updated `/etc/netplan/00-installer-config.yaml` to `dhcp4: true`, ran `sudo netplan apply`, rebooted, and verified gateway, IP, and DNS reachability.
* **Which shell was easier:** **Linux (bash)** made the fault easier to find because `ip addr` clearly flagged the static lease (`valid_lft forever`), `ip route` immediately exposed the missing default route in one line, and the entire persistent configuration lives in a single readable YAML file (`/etc/netplan/00-installer-config.yaml`), whereas Windows required combining `ipconfig /all` and verbose `netsh` subcommands.

## 4. Evidence

* `evidence/linux-before-fault.txt` / `evidence/windows-before-fault.txt` — baseline connectivity before the fault scripts were run ("working on Friday").
* `evidence/win-ipconfig-before.txt` — proves Windows had DHCP disabled and fell back to APIPA `169.254.97.211` with no IPv4 gateway.
* `evidence/win-netsh-before.txt` — confirms `DHCP enabled: No` and no static DNS servers on the `Ethernet` interface.
* `evidence/win-after-reboot.txt` — proves Windows kept its DHCP lease and reached the gateway, `8.8.8.8`, and `google.com` after a reboot.
* `evidence/linux-ip-addr-before.txt` — proves `enp0s3` had a static IP (`10.0.9.15/24`) instead of a DHCP lease.
* `evidence/linux-route-before.txt` — proves the default route was missing from the Linux routing table.
* `evidence/linux-netplan-before.txt` — shows the broken `/etc/netplan/00-installer-config.yaml` with `dhcp4: false` and mismatched IP/gateway subnets.
* `evidence/linux-after-reboot.txt` — proves Ubuntu kept its DHCP lease, default route, and full connectivity after a reboot.

## 5. What I would do differently

On Windows I looked at `netsh interface show interface` and `ipconfig /all` first, and only then opened `netsh interface ip show config`. The `169.254.x.x` address in `ipconfig /all` already pointed to DHCP, so I could have gone straight to the netsh output and saved a few steps.
After switching DHCP back on, I rebooted right away. Next time I would first try `ipconfig /release` and `ipconfig /renew` to see the new lease at once, and only then reboot to confirm the fix persists.
