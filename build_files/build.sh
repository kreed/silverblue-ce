#!/bin/bash

set -ouex pipefail

# Copy the contents of system_files/ of the git repo to /
cp -avf "/ctx/system_files"/. /

### Packages

INCLUDED_PACKAGES=(
  gnome-shell-extension-quad9
  kitty-terminfo
  quad9ctl
  tailscale
)

dnf5 -y \
  --enablerepo=kreed-quad9ctl \
  --enablerepo=tailscale-stable \
  install "${INCLUDED_PACKAGES[@]}"

### Services

systemctl enable tailscaled.service

### Captive portal sign-in

test -x /usr/libexec/quad9ctl-portal-helper
cat > /usr/share/dbus-1/services/org.gnome.Shell.PortalHelper.service <<'EOF'
[D-BUS Service]
Name=org.gnome.Shell.PortalHelper
Exec=/usr/libexec/quad9ctl-portal-helper
EOF

### Container signature policy

# Enforce cosign verification for ghcr.io/kreed/silverblue-ce using the baked-in
# public key; /usr/share/containers/registries.d/kreed-silverblue-ce.yaml
# enables sigstore attachments. Patching /usr/share keeps image policy out of
# ostree's /etc 3-way merge.
#
# bootc refuses `ostree-image-signed:` upgrades if top-level `default` is
# `insecureAcceptAnything`, so set `default` to `reject` and move the
# permissive fallback onto per-transport `""` scopes (matching uBlue) so
# ordinary unsigned podman pulls keep working while signed scopes are enforced.
python3 - <<'EOF'
import json

POLICY = "/usr/share/containers/policy.json"
with open(POLICY) as f:
    policy = json.load(f)

policy["default"] = [{"type": "reject"}]

transports = policy.setdefault("transports", {})
docker = transports.setdefault("docker", {})
docker["ghcr.io/kreed/silverblue-ce"] = [
    {
        "type": "sigstoreSigned",
        "keyPath": "/usr/lib/pki/containers/kreed-silverblue-ce.pub",
        "signedIdentity": {"type": "matchRepository"},
    }
]

for transport in (
    "atomic",
    "containers-storage",
    "dir",
    "docker",
    "docker-archive",
    "docker-daemon",
    "oci",
    "oci-archive",
    "tarball",
):
    transports.setdefault(transport, {}).setdefault(
        "", [{"type": "insecureAcceptAnything"}]
    )

with open(POLICY, "w") as f:
    json.dump(policy, f, indent=4)
    f.write("\n")
EOF

### Nix

# Empty mountpoint for the Determinate installer's nix.mount; it can't be
# created at runtime on a composefs (read-only /) system. See
# https://github.com/DeterminateSystems/nix-installer/issues/1445
mkdir /nix
