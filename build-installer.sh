#!/usr/bin/env bash
# Usage: ./build-installer.sh <variant> <oci-registry-url> [path-to-base.iso]

set -euo pipefail

VARIANT="${1:-}"
OCI_REF="${2:-}"
BASE_ISO="${3:-}"

if [[ -z "$VARIANT" || -z "$OCI_REF" ]]; then
    echo "Error: Missing required arguments."
    echo "Usage: $0 <standard|xe|pro> <oci-registry-url> [path-to-base.iso]"
    exit 1
fi

KS_FILE="cloche-${VARIANT}.ks"
ISO_OUT="cloche-${VARIANT}-installer.iso"

echo "Assembling kickstart for Cloche ${VARIANT^^}..."

# Start with the interactive base
cat kickstarts/00-base-interactive.ks > "$KS_FILE"

# Append variant-specific configurations
if [[ "$VARIANT" == "pro" ]]; then
    # bootc-image-builder automatically injects the container source.
    # We MUST NOT manually add the ostreecontainer directive here.
    cat kickstarts/10-user-setup.ks >> "$KS_FILE"
else
    # For rpm-ostree bases (mkksiso), we use the modern OCI directive 
    # instead of the legacy 'ostreesetup'
    echo "ostreecontainer --url=${OCI_REF}" >> "$KS_FILE"
    cat kickstarts/10-firstboot.ks >> "$KS_FILE"
fi

echo "Kickstart assembly complete. Moving to build phase."

if [[ "$VARIANT" == "pro" ]]; then
    echo "Starting bootc-image-builder for CentOS Stream base..."
    sudo podman run \
        --rm -it --privileged --pull=newer \
        --security-opt label=type:unconfined_t \
        -v "$(pwd)/$KS_FILE":/config.ks:ro \
        -v "$(pwd)":/output \
        quay.io/centos-bootc/bootc-image-builder:latest \
        build --type anaconda-iso --kickstart /config.ks "$OCI_REF"
        
    mv bootc-image-builder-output/image.iso "$ISO_OUT"

elif [[ "$VARIANT" == "standard" || "$VARIANT" == "xe" ]]; then
    if [[ -z "$BASE_ISO" || ! -f "$BASE_ISO" ]]; then
        echo "Error: Base ISO is missing or invalid."
        exit 1
    fi
    
    echo "Injecting kickstart into base ISO using mkksiso..."
    sudo mkksiso --ks "$KS_FILE" "$BASE_ISO" "$ISO_OUT"
else
    echo "Error: Unknown variant '$VARIANT'."
    exit 1
fi

echo "Build complete! Installer saved as: $ISO_OUT"
