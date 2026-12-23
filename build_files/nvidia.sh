#!/bin/bash

echo "::group:: ===$(basename "$0")==="

set -ouex pipefail

### Nvidia AKMODS

# Copied from https://github.com/ublue-os/aurora/blob/main/build_files/base/03-install-kernel-akmods.sh

# Install Nvidia RPMs
IMAGE_NAME="kinoite" AKMODNV_PATH="/tmp/rpms/nvidia" MULTILIB=0 /tmp/rpms/nvidia/ublue-os/nvidia-install.sh
rm -f /usr/share/vulkan/icd.d/nouveau_icd.*.json
ln -sf libnvidia-ml.so.1 /usr/lib64/libnvidia-ml.so

rsync -rvKl /ctx/system_files/nvidia/ /

cat >> /usr/lib/systemd/system-preset/89-aurora-nvidia.preset << 'EOF'
# workaround nvidia flatpak driver mismatch with host
# https://github.com/flatpak/flatpak/issues/3907
enable ublue-nvidia-flatpak-runtime-sync.service
EOF

# -- Copy nvidia-modeset.conf if present --
# Ensure the modeset configuration is available in /usr/lib/modprobe.d
# for early kernel module loading.
if [[ -f "/etc/modprobe.d/nvidia-modeset.conf" ]]; then
    echo "    Copying nvidia-modeset.conf to /usr/lib/modprobe.d..."
    cp /etc/modprobe.d/nvidia-modeset.conf /usr/lib/modprobe.d/nvidia-modeset.conf
fi

echo "::endgroup::"
