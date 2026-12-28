#!/usr/bin/env bash
# Install the pinned Universal Blue NVIDIA RPMs without letting dnf select a
# different kernel. The image is mounted read-only by the Containerfile.
set -euo pipefail

export IMAGE_NAME=silverblue
export MULTILIB=0
export AKMODNV_PATH=/tmp/akmods-rpms

mapfile -t installed_kernels < <(rpm -q --queryformat '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel-core)
if (( ${#installed_kernels[@]} != 1 )); then
    printf 'Expected exactly one installed kernel, found: %s\n' "${installed_kernels[*]:-none}" >&2
    exit 1
fi
installed_kernel="${installed_kernels[0]}"

# shellcheck disable=SC1091
source "${AKMODNV_PATH}/kmods/nvidia-vars"
if [[ "${KERNEL_VERSION}" != "${installed_kernel}" ]]; then
    printf 'Kernel mismatch: base has %s, NVIDIA akmods targets %s\n' \
        "${installed_kernel}" "${KERNEL_VERSION}" >&2
    exit 1
fi

# This is the upstream installer bundled in the pinned akmods image. It uses
# MULTILIB=0 to avoid the 32-bit Mesa conflicts noted in the recipe.
"${AKMODNV_PATH}/ublue-os/nvidia-install.sh"

rpm -q kmod-nvidia nvidia-driver >/dev/null
