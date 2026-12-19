#!/usr/bin/env bash

echo "::group:: ===$(basename "$0")==="

set -ouex pipefail

IMAGE_PRETTY_NAME="Noctula"
IMAGE_LIKE="fedora"
HOME_URL="https://github.com/Domilopment/noctula"
DOCUMENTATION_URL="https://github.com/Domilopment/noctula"
SUPPORT_URL="https://github.com/Domilopment/noctula/issues"
BUG_SUPPORT_URL="https://github.com/Domilopment/noctula/issues"
CODE_NAME="Nightfall"
VERSION="${VERSION:-00.00000000}"

IMAGE_INFO="/usr/share/ublue-os/image-info.json"
IMAGE_REF="ostree-image-signed:docker://ghcr.io/$IMAGE_VENDOR/$IMAGE_NAME"

BASE_IMAGE_NAME="kinoite"

# Image Flavor
image_flavor="main"
if [[ "${IMAGE_NAME}" =~ nvidia ]]; then
    image_flavor="nvidia"
fi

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
tee /usr/lib/os-release << EOF
NAME="${IMAGE_PRETTY_NAME}"
VERSION="${VERSION}"
RELEASE_TYPE=${RELEASE_TYPE}
ID=${IMAGE_PRETTY_NAME,}
ID_LIKE="${IMAGE_LIKE}"
VERSION_ID=${VERSION_ID}
VERSION_CODENAME="${CODE_NAME^}"
PRETTY_NAME="${IMAGE_PRETTY_NAME} (Version: ${VERSION})"
ANSI_COLOR="0;38;2;60;110;180"
LOGO=fedora-logo-icon
CPE_NAME="cpe:/o:domilopment:${IMAGE_PRETTY_NAME,}"
DEFAULT_HOSTNAME="${IMAGE_PRETTY_NAME,}"
HOME_URL="${HOME_URL}"
DOCUMENTATION_URL="${DOCUMENTATION_URL}"
SUPPORT_URL="${SUPPORT_URL}"
BUG_REPORT_URL="${BUG_SUPPORT_URL}"
SUPPORT_END=${SUPPORT_END}
VARIANT="${VARIANT}"
VARIANT_ID=${IMAGE_NAME}
OSTREE_VERSION='${VERSION}'
BUILD_ID="${SHA_HEAD_SHORT}"
BOOTLOADER_NAME="${IMAGE_PRETTY_NAME} ${VERSION_PRETTY}"
IMAGE_ID="${IMAGE_NAME}"
IMAGE_VERSION="${VERSION}"
EOF

# Ensure grub2-mkconfig uses "Noctula" as the distributor name.
echo "${IMAGE_PRETTY_NAME} release ${FEDORA_MAJOR_VERSION} (${BASE_IMAGE_NAME^})" > /etc/system-release

# Debugging
cat /usr/lib/os-release

# Fix issues caused by changing ID from fedora
sed -i 's|^EFIDIR=.*|EFIDIR="fedora"|' /usr/sbin/grub2-switch-to-blscfg

echo "::endgroup::"
