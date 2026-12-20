#!/usr/bin/env bash
#
# zfs-install.sh — build-time script: bake uBlue's prebuilt ZFS into the image.
# Invoked by containerfiles/media-zfs/Containerfile with the CoreOS-stable
# kernel RPMs (/tmp/kernel-rpms) and ZFS RPMs (/tmp/zfs-rpms) bind-mounted in.
# Mirrors renner0e/aurora-zfs-example's zfs.sh, adapted for this image.
#
# Kernel policy: the stock Fedora kernel is replaced by uBlue's CoreOS-stable
# kernel because the prebuilt ZFS kmod requires an exact kernel match. Kernel
# updates for this image are therefore gated on OpenZFS support — intentional
# (see the header comment in recipes/recipe-media.yml).

set -eoux pipefail
trap 'echo "ERROR: zfs-install.sh failed at line ${LINENO} (exit ${?})" >&2' ERR

echo "== inputs =="
ls -la /tmp/kernel-rpms /tmp/zfs-rpms

# Drop the stock kernel so only the ZFS-compatible one remains; its modules
# directory and bootloader entries are removed with it.
for pkg in kernel kernel{-core,-modules,-modules-core,-modules-extra}; do
    rpm --erase "${pkg}" --nodeps || true
done
rm -rf /usr/lib/modules

# One transaction, kernel + ZFS together: the kmod's kernel-uname-r dependency
# only depsolves when the matching kernel is part of the same transaction.
echo "== installing kernel + ZFS =="
dnf5 -y install /tmp/kernel-rpms/*.rpm /tmp/zfs-rpms/*.rpm

# Kernel version from the kernel-core RPM filename (the kmod filename also
# embeds the ZFS release, so it can't be parsed for the kernel version).
# Note: /usr/lib/modules/<kver> keeps the arch suffix (7.3.9-300.fc45.x86_64),
# so only ".rpm" is stripped here.
KC_RPM=$(find /tmp/kernel-rpms -maxdepth 1 -name 'kernel-core-*.rpm' | head -n 1)
if [[ -z ${KC_RPM} ]]; then
    echo "ERROR: no kernel-core-*.rpm found in /tmp/kernel-rpms" >&2
    exit 1
fi
KERNEL=$(basename "${KC_RPM}" | sed -E 's/^kernel-core-//; s/\.rpm$//')

echo "== post-install state =="
ls -la /usr/lib/modules || true

if [[ ! -d "/usr/lib/modules/${KERNEL}" ]]; then
    echo "ERROR: kernel ${KERNEL} not present in /usr/lib/modules after install" >&2
    exit 1
fi

depmod -a "${KERNEL}"

echo "ZFS baked in for kernel ${KERNEL}"