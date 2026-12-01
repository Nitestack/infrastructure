# SSH access to NixOS-WSL hosts

NixOS-WSL hosts run `sshd` with the shared settings from
`modules/nixos/base.nix`: key-only login and no root login. The NixOS firewall
opens port 22 by default.

Inside WSL2 that is not enough by itself. The default NAT networking gives the
WSL instance its own virtual address, so other machines on the LAN or tailnet
cannot reach it. Use Windows' mirrored networking mode, so WSL shares the
Windows host's network addresses.

The examples use `wslstation` as the host. Replace the names and addresses for
other WSL hosts.

## Windows side (one-time)

These steps are outside the Nix configuration.

1. Set `networkingMode=mirrored` in `%UserProfile%\.wslconfig`:

   ```ini
   [wsl2]
   networkingMode=mirrored
   ```

2. Set the network profile of the LAN adapter to Private (Settings → Network &
   internet → the adapter → Network profile). Windows treats unknown networks as
   Public by default, and the firewall rule below only applies to Private.

3. Allow inbound TCP 22 from the LAN and from the tailnet on the Private
   profile. Run this in an elevated PowerShell:

   ```powershell
   New-NetFirewallRule -DisplayName "WSL SSH (LAN + Tailscale)" -Direction Inbound -Protocol TCP -LocalPort 22 -Action Allow -Profile Private -RemoteAddress LocalSubnet,100.64.0.0/10,fd7a:115c:a1e0::/48
   ```

   `LocalSubnet` is the local LAN. `100.64.0.0/10` and `fd7a:115c:a1e0::/48` are
   the Tailscale address ranges. Tailnet access is still limited by your
   Tailscale ACLs.

   Check the rule with `Get-NetFirewallRule -DisplayName "WSL SSH (LAN + Tailscale)"`.
   Remove it with `Remove-NetFirewallRule -DisplayName "WSL SSH (LAN + Tailscale)"`.

   Tailscale runs as a Windows service, not inside WSL. With mirrored networking,
   WSL uses the Windows network stack, so the Windows host's tailnet address
   reaches sshd without starting Tailscale inside WSL.

4. Restart WSL so the mode takes effect:

   ```powershell
   wsl --shutdown
   ```

5. Apply the NixOS change with `nix-switch` inside the WSL host.

## Test

From a machine on the same LAN, or another tailnet device in the same tailnet:

```sh
ssh <user>@<windows-lan-ip>       # LAN
ssh <user>@<windows-tailnet-ip>   # Tailscale
```

Inside WSL, `systemctl status sshd` should show the service as running, and
`ss -tlnp | grep :22` should show it listening.

## Troubleshooting

| Symptom | Check |
| --- | --- |
| Connection times out | `networkingMode=mirrored` is set and `wsl --shutdown` was run; the firewall rule exists for the Private profile of the adapter in use. |
| Connection refused | `systemctl status sshd` inside WSL; no other OpenSSH server on Windows is bound to port 22. |
| `no matching peer` from Tailscale | The client and the Windows host are not in the same tailnet, or the Tailscale ACL does not allow the client. Compare `tailscale status` on both sides. |
| `Permission denied (publickey)` | The client's public key is missing from the shared list in `modules/nixos/base.nix`. |

## Limitations

- Mirrored networking is a Windows setting. It is not declarative and is not
  applied by `nix-switch`.
- The authorized keys come from the shared list in `modules/nixos/base.nix`.
  Every host that imports `base` accepts those keys. Remove a key there if a
  device should not reach these hosts.
