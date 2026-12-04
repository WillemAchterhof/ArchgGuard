#!/usr/bin/env bash

# ==============================================================================
# Disk Cleaning
# ==============================================================================
# modules/disk_partitioning/disk_cleaning.sh
#
# Performs a secure wipe of the selected storage device.
#
# Provides:
#   - disk_wipe()
#
# Private functions:
#   - _disk_wipe_validate_target()
#   - _disk_wipe_random_data()
#   - _disk_wipe_cleanup()
#
# Dependencies:
#   - msg()
#   - success()
#   - fatal()
#   - blockdev
#   - head
#   - dd
#   - wipefs
#   - sgdisk
#
# Constraints:
#   - Definitions only; no source-time operations.
#   - Target disk is supplied as an argument.
#   - Does not discover or select storage devices.
#   - Does not perform storage fingerprint verification.
#   - Does not request user confirmation.
#   - Does not create partitions or filesystems.
#   - Stops when a destructive operation fails.
# ==============================================================================

# ==============================================================================
# Target Validation
# ==============================================================================

_disk_wipe_validate_target() {

    local target_disk="$1"
    local command

    [[ -n "$target_disk" ]] ||
        fatal "No target disk provided for wiping."

    [[ -b "$target_disk" ]] ||
        fatal "Target is not a valid block device: $target_disk"

    for command in blockdev head dd wipefs sgdisk; do
        command -v "$command" >/dev/null 2>&1 ||
            fatal "Required command is unavailable: $command"
    done

    
    msg "Unmounting target disk: $target_disk"
    
    lsblk -nrpo MOUNTPOINT "$target_disk" |
        grep -v '^$' |
        sort -r |
        while IFS= read -r mountpoint; do
            umount -l "$mountpoint" ||
                fatal "Failed to unmount: $mountpoint"
        done

    return 0
}

# ==============================================================================
# Random Data Overwrite
# ==============================================================================

_disk_wipe_random_data() {

    local target_disk="$1"
    local disk_size

    disk_size=$(blockdev --getsize64 "$target_disk") ||
        fatal "Unable to determine target disk size: $target_disk"

    [[ "$disk_size" =~ ^[0-9]+$ ]] &&
        (( disk_size > 0 )) ||
        fatal "Invalid target disk size: $target_disk"

    (
        set -o pipefail

        head -c "$disk_size" /dev/urandom |
            dd of="$target_disk" \
                bs=4M \
                iflag=fullblock \
                conv=fsync \
                status=progress
    ) || fatal "Random-data overwrite failed: $target_disk"

    return 0
}

# ==============================================================================
# Metadata Cleanup
# ==============================================================================

_disk_wipe_cleanup() {

    local target_disk="$1"

    msg "Removing filesystem signatures: $target_disk"

    wipefs -a "$target_disk" ||
        fatal "Failed to remove filesystem signatures: $target_disk"

    msg "Removing partition-table metadata: $target_disk"

    sgdisk --zap-all "$target_disk" ||
        fatal "Failed to remove partition-table metadata: $target_disk"

    return 0
}

# ==============================================================================
# Disk Wipe
# ==============================================================================

disk_wipe() {

    local target_disk="$1"

    _disk_wipe_validate_target "$target_disk"

    msg "Starting secure disk wipe: $target_disk"
    msg "Writing random data across the entire disk."
    msg "This may take a while."

    _disk_wipe_random_data "$target_disk"

    msg "Cleaning remaining disk metadata."

    _disk_wipe_cleanup "$target_disk"

    success "Secure disk wipe completed: $target_disk"

    return 0
}
