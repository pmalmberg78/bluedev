# bluedev &nbsp; [![bluebuild build badge](https://github.com/pmalmberg78/bluedev/actions/workflows/build.yml/badge.svg)](https://github.com/pmalmberg78/bluedev/actions/workflows/build.yml)

See the [BlueBuild docs](https://blue-build.org/how-to/setup/) for quick setup instructions for setting up your own repository based on this template.

After setup, it is recommended you update this README to describe your custom image.

## Installation

> [!WARNING]  
> [This is an experimental feature](https://www.fedoraproject.org/wiki/Changes/OstreeNativeContainerStable), try at your own discretion.

To rebase an existing atomic Fedora installation to the latest build:

- First rebase to the unsigned image, to get the proper signing keys and policies installed:
  ```
  bootc switch ghcr.io/pmalmberg78/bluedev:latest
  ```
- Reboot to complete the rebase:
  ```
  systemctl reboot
  ```
- Then rebase to the signed image, like so:
  ```
  bootc switch --enforce-container-sigpolicy ghcr.io/pmalmberg78/bluedev:latest
  ```
- Reboot again to complete the installation
  ```
  systemctl reboot
  ```

The `latest` tag will automatically point to the latest build. That build will still always use the Fedora version specified in `recipe.yml`, so you won't get accidentally updated to the next major version.

## Fedora CoreOS variants

Two experimental CoreOS-based images are built from the same recipes directory:

- **`bluedev-server`** — homelab/AI server on the [uCore](https://projectucore.org) base (ZFS, NFS server utilities, podman, distrobox baked in). After switching: create pools with writable mountpoints (`zpool create -m /var/tank tank /dev/sdX`), edit `/etc/exports.d/bluedev.exports`, then run `sudo bluedev-nfs-setup` once. For the LLM stack, run `strata-setup` once (clones [Strata](https://github.com/Niko1221/Strata) and runs its installer).
- **`bluedev-minimal-desktop`** — minimal niri + DankMaterialShell desktop on stock Fedora CoreOS (AMD/Intel GPUs only). Run `/usr/local/bin/install-flatpaks.sh` once after install, same as the Silverblue images. FCOS has no user-creation installer — use `ignition/bluedev-minimal-desktop.bu` at install time (or create your user manually via the `core` account).

Rebase with the same `bootc switch` flow as above, e.g. `bootc switch ghcr.io/pmalmberg78/bluedev-server:latest`.

Full step-by-step install guide for the server image (live ISO + Ignition + rebase + ZFS/NFS setup): [README-server.md](README-server.md).

## bluedev-media (Silverblue + ZFS)

- **`bluedev-media`** — the bluedev desktop (niri + DankMaterialShell) with ZFS support baked in, for the media machine. uBlue dropped ZFS from all Fedora 45-based images (out-of-tree ZFS modules vs. Fedora's kernel cadence — [ublue-os/aurora#1765](https://github.com/ublue-os/aurora/issues/1765)), so this image keeps the stock Silverblue base but swaps the kernel at build time for uBlue's CoreOS-stable kernel + matching prebuilt ZFS kmod (from their `akmods`/`akmods-zfs` images). Kernel updates are therefore gated on OpenZFS support — by design. Rebase with `bootc switch ghcr.io/pmalmberg78/bluedev-media:latest`, run `/usr/local/bin/install-flatpaks.sh` once, then create pools manually (`zpool create -m /var/tank tank /dev/sdX`). Secure Boot machines need uBlue's MOK key enrolled once (see [ublue-os/akmods](https://github.com/ublue-os/akmods)).

### First-boot config (Ignition)

`ignition/bluedev-server.bu` is a Butane template for machine-specific first-boot setup (SSH keys for the `core` user, hostname). Ignition runs **once, on the first boot of a fresh install** — it does not run on `bootc switch` rebases:

```bash
butane --strict ignition/bluedev-server.bu > bluedev-server.ign
sudo coreos-installer install /dev/sdX -i bluedev-server.ign
```

For bare bootc installs, place the compiled `.ign` at `/boot/ignition/config.ign` and add the kernel args `ignition.platform.id=metal ignition.firstboot`. ZFS pools are not supported by Ignition — create them manually after first boot, then run `bluedev-nfs-setup`.

## ISO

If build on Fedora Atomic, you can generate an offline ISO with the instructions available [here](https://blue-build.org/how-to/generate-iso/#_top). These ISOs cannot unfortunately be distributed on GitHub for free due to large sizes, so for public projects something else has to be used for hosting.

## Verification

These images are signed with [Sigstore](https://www.sigstore.dev/)'s [cosign](https://github.com/sigstore/cosign). You can verify the signature by downloading the `cosign.pub` file from this repo and running the following command:

```bash
cosign verify --key cosign.pub ghcr.io/pmalmberg78/bluedev
```
