#!/usr/bin/env bash

echo "::group:: ===$(basename "$0")==="

set -ouex pipefail

IMAGE_PRETTY_NAME="Noctula"
IMAGE_LIKE="fedora"
IMAGE_HOME_URL="https://github.com/Domilopment/noctula"
IMAGE_DOCUMENTATION_URL="https://github.com/Domilopment/noctula"
IMAGE_SUPPORT_URL="https://github.com/Domilopment/noctula/issues"
IMAGE_BUG_SUPPORT_URL="https://github.com/Domilopment/noctula/issues"
IMAGE_CODE_NAME="Nightfall"
BUILD_VERSION="${BUILD_VERSION:-00.00000000}"

OS_RELEASE="/usr/lib/os-release"

trap 'cat ${OS_RELEASE}' EXIT

IMAGE_INFO="/usr/share/ublue-os/image-info.json"
IMAGE_REF="ostree-image-signed:docker://ghcr.io/$IMAGE_VENDOR/$IMAGE_NAME"

BASE_IMAGE_NAME="kinoite"

# Image Flavor
image_flavor="main"
if [[ "${IMAGE_NAME}" =~ nvidia ]]; then
    image_flavor="nvidia"
fi

mkdir -p "$(dirname $IMAGE_INFO)"
cat >$IMAGE_INFO << EOF
{
  "image-name": "$IMAGE_NAME",
  "image-flavor": "$image_flavor",
  "image-vendor": "$IMAGE_VENDOR",
  "image-ref": "$IMAGE_REF",
  "image-tag": "$IMAGE_TAG",
  "base-image-name": "$BASE_IMAGE_NAME",
  "fedora-version": "$FEDORA_MAJOR_VERSION"
}
EOF

# -----------------------------------------------------------------------------
# os-release branding
# -----------------------------------------------------------------------------

# Source the base `os-release` file, so we can fill in some fields that
# can carry over to the new `os-release` file.
# shellcheck disable=SC1091
source /usr/lib/os-release

# Rewrite os-release fields to reflect the Noctula branding and identity.
cat > ${OS_RELEASE} << EOF
NAME="${IMAGE_PRETTY_NAME}"
VERSION="${BUILD_VERSION}"
RELEASE_TYPE="${RELEASE_TYPE}"
ID=${IMAGE_PRETTY_NAME,,}
ID_LIKE="${IMAGE_LIKE}"
VERSION_ID=${FEDORA_MAJOR_VERSION}
VERSION_CODENAME="${IMAGE_CODE_NAME^}"
PRETTY_NAME="${IMAGE_PRETTY_NAME} (Version: ${BUILD_VERSION})"
ANSI_COLOR="${ANSI_COLOR}"
LOGO=${LOGO}
CPE_NAME="cpe:/o:domilopment:${IMAGE_PRETTY_NAME,,}:${FEDORA_MAJOR_VERSION}"
DEFAULT_HOSTNAME="${IMAGE_PRETTY_NAME,}"
HOME_URL="${IMAGE_HOME_URL}"
DOCUMENTATION_URL="${IMAGE_DOCUMENTATION_URL}"
SUPPORT_URL="${IMAGE_SUPPORT_URL}"
BUG_REPORT_URL="${IMAGE_BUG_SUPPORT_URL}"
SUPPORT_END=${SUPPORT_END}
VARIANT="${IMAGE_TAG^} Stream"
VARIANT_ID=${IMAGE_NAME}
OSTREE_VERSION='${OSTREE_VERSION}'
BUILD_ID="${SHA_HEAD_SHORT}"
BOOTLOADER_NAME="${IMAGE_PRETTY_NAME} (${BUILD_VERSION})"
IMAGE_ID="${IMAGE_NAME}"
IMAGE_VERSION="${BUILD_VERSION}"
EOF

# Ensure grub2-mkconfig uses "Noctula" as the distributor name.
echo "${IMAGE_PRETTY_NAME} release ${FEDORA_MAJOR_VERSION} (${BASE_IMAGE_NAME^})" > /etc/system-release

# Debugging
cat /usr/lib/os-release

# Fix issues caused by changing ID from fedora
sed -i 's|^EFIDIR=.*|EFIDIR="fedora"|' /usr/sbin/grub2-switch-to-blscfg

echo "::endgroup::"
