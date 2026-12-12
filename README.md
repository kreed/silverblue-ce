# Silverblue Cursed Edition

This builds directly on top of [Fedora Silverblue](https://fedoraproject.org/atomic-desktops/silverblue/) (`quay.io/fedora-ostree-desktops/silverblue`) with a minimal set of system-level additions:

- Add an empty `/nix` mountpoint for the Determinate Nix installer
- Include Tailscale (`tailscaled` enabled)
- Resolve public DNS through Quad9 DNS over QUIC, configurable via [quad9ctl](https://github.com/kreed/quad9ctl), with its GNOME Shell extension and captive-portal wrapper
- Include `kitty-terminfo` for system/non-Nix CLI tools
- Apply laptop power tunables (`sysctl` + PCI runtime PM) and the Framework 13 touchpad wakeup udev rule
- Bake in cosign verification policy for `ghcr.io/kreed/silverblue-ce`

User-level packages, GNOME Shell extensions, Nerd Fonts, and Flatpaks are managed separately by `~/.dotfiles`.

This project was generated from the Universal Blue
[image-template](https://github.com/ublue-os/image-template). See its
[development documentation](https://github.com/ublue-os/image-template#repository-contents)
for details about the build system and local development commands.

# Installation

Install [Fedora Silverblue](https://fedoraproject.org/atomic-desktops/silverblue/) (x86_64), then rebase to `silverblue-ce`:

```bash
sudo bootc switch ghcr.io/kreed/silverblue-ce:latest
```

Once booted into `silverblue-ce`, the image ships its own cosign policy for `ghcr.io/kreed/silverblue-ce` so subsequent `bootc upgrade` calls verify signatures automatically.
