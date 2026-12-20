# bluedev-server — installation guide (Fedora CoreOS)

`bluedev-server` is a homelab/AI server image built with BlueBuild on top of
[uCore](https://projectucore.org) (Fedora CoreOS base with ZFS, NFS server
utilities, podman, distrobox, firewalld baked in), plus this repo's config:
ZFS autoload, an NFS exports template, the `bluedev-nfs-setup` helper, and a
quadlet example for the LLM stack.

This guide walks through a fresh installation using the flow you already know:
**live ISO + Ignition**, then a rebase onto the custom image.

---

## 0. What you need

- A target machine (x86_64), and a second USB stick (or network access) to
  carry files into the live environment
- A Fedora CoreOS live ISO (or a uCore ISO — both work; you rebase onto
  `bluedev-server` in step 3 either way)
- Your SSH **public** key
- `butane` (optional — see step 1)

## 1. Prepare the Ignition config

The repo ships a placeholder template: `ignition/bluedev-server.bu`. Copy it
somewhere local (never commit real values — `.gitignore` blocks `*.ign` and
`*.local.bu`):

```bash
cp ignition/bluedev-server.bu ~/my-server.bu
# edit: your SSH public key under passwd.users[].ssh_authorized_keys,
#       hostname under storage.files[].contents.inline
```

Then either compile it:

```bash
butane --strict ~/my-server.bu > ~/my-server.ign
```

…or skip `butane` entirely — `coreos-installer -i` accepts Butane directly and
transpiles it at first boot. Both work; compiled `.ign` is the more explicit
habit.

> Ignition runs **once, on the first boot** of the install below. It does not
> run on later `bootc switch` rebases.

## 2. Install the base system

Write the CoreOS ISO to USB, boot the target machine, get your config into the
live environment (USB stick or `scp`), then:

```bash
sudo coreos-installer install /dev/sdX -i ~/my-server.ign
```

(`-i` accepts either the `.ign` or the edited `.bu`.) Reboot when done.

## 3. First boot — verify Ignition ran, then rebase

After first boot, check Ignition applied your config:

```bash
cat /etc/hostname            # should match your template value
journalctl -u ignition       # should show a successful run
```

If the hostname is unchanged, the config never ran — the usual cause is a
missing `ignition.firstboot` kernel argument/stamp from the installer.

Now rebase onto the custom image (unsigned first, so signing keys/policies get
installed — same flow as the root README):

```bash
bootc switch ghcr.io/pmalmberg78/bluedev-server:latest
systemctl reboot
bootc switch --enforce-container-sigpolicy ghcr.io/pmalmberg78/bluedev-server:latest
systemctl reboot
```

## 4. ZFS

The ZFS kernel module autoloads at boot (baked-in
`/etc/modules-load.d/zfs.conf`). Verify: `lsmod | grep zfs`.

**Secure Boot machines:** the ZFS module is signed with uCore's key — enroll it
as a MOK once, *before* using ZFS (see
[projectucore.org/docs/secure-boot](https://projectucore.org/docs/secure-boot/);
roughly `sudo mokutil --import` the uCore akmods key shipped in the image, then
enroll at reboot).

Create pools with **writable mountpoints under `/var`** (`/` is immutable):

```bash
sudo zpool create -m /var/tank tank /dev/sdX   # WARNING: /dev/sdX is wiped
sudo systemctl enable --now zfs-scrub-weekly@tank.timer   # optional scrubs
# snapshots/replication: configure /etc/sanoid/sanoid.conf, then systemctl enable sanoid.timer
```

## 5. NFS

Edit the exports template, then run the one-shot helper:

```bash
sudoedit /etc/exports.d/bluedev.exports
sudo bluedev-nfs-setup    # SELinux labels + exportfs -ra + enable nfs-server + firewall
exportfs -v               # verify
```

From a client: `mount -t nfs4 <server>:/var/tank/data /mnt`.

## 6. LLM stack — Strata (optional)

`strata-setup` clones [Strata](https://github.com/Niko1221/Strata) (TUI/API
server) into `~/.local/share/strata` and runs its `setup.sh`. First run:
creates the Python venv, installs dependencies, downloads the model, starts
serving. Later runs (or re-runs to update): just pull + start.

```bash
strata-setup
```

The generic quadlet example for a fully containerized stack stays at
`/usr/share/bluedev/quadlet/stratallm.container.example` if you prefer that
shape:

```bash
mkdir -p ~/.config/containers/systemd
cp /usr/share/bluedev/quadlet/stratallm.container.example ~/.config/containers/systemd/stratallm.container
systemctl --user daemon-reload && systemctl --user start stratallm
```

## 7. Updates

The image builds daily from this repo (`bluedev-server:latest`). Update with:

```bash
bootc upgrade && systemctl reboot
```

Roll back from the boot menu if a build misbehaves. Verify image signatures
with `cosign verify --key cosign.pub ghcr.io/pmalmberg78/bluedev-server` (see
root README).

---

**Alternative — direct install of the custom image:** build an ISO of
`bluedev-server` with [bootc-image-builder](https://github.com/bootcss/bootc-image-builder)
and install with `bootc install to-disk` from the ISO's live environment. For
Ignition there, drop the compiled config at `/boot/ignition/config.ign` on the
installed boot partition and add kernel args `ignition.firstboot
ignition.platform.id=metal`. More moving parts — steps 1–3 above are the
beginner-friendly path.
