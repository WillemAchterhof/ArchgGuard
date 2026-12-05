#!/usr/bin/env bash

# ==============================================================================
# Disk Cleaning
# ==============================================================================
# modules/partitioning_usb/partitioning_usb_cleaning.sh
#
# Prepares the selected storage device for new partition creation.
#
# Provides:
#   - disk_wipe()
#
# Private functions:
#   - _disk_wipe_validate_target()
#   - _disk_wipe_cleanup()
#
# Requires:
#   - SELECTED_STORAGE_USB
#   - msg()
#   - success()
#   - fatal()
#   - sudo
#   - wipefs
#   - sgdisk
#   - lsblk
#   - umount
#
# Constraints:
#   - Definitions only; no source-time operations.
#   - Uses SELECTED_STORAGE_USB as its exclusive target.
#   - Does not accept positional arguments.
#   - Does not discover or select storage devices.
#   - Does not perform storage fingerprint verification.
#   - Does not request user confirmation.
#   - Does not overwrite disk contents.
#   - Does not create partitions or filesystems.
#   - Stops when a destructive operation fails.
# ==============================================================================


# ==============================================================================
# Target Validation and Unmounting
# ==============================================================================

_disk_wipe_validate_target() {

    local command
    local mountpoint
    local mountpoints_output
    local index

    local -a mountpoints=()

    [[ -n "${SELECTED_STORAGE_USB:-}" ]] ||
        fatal "No USB storage device has been selected."

    [[ -b "$SELECTED_STORAGE_USB" ]] ||
        fatal "Selected USB is not a valid block device: $SELECTED_STORAGE_USB"

    for command in sudo wipefs sgdisk lsblk umount; do
        command -v "$command" >/dev/null 2>&1 ||
            fatal "Required command is unavailable: $command"
    done

    msg "Checking target disk mountpoints: $SELECTED_STORAGE_USB"

    mountpoints_output=$(lsblk -nrpo MOUNTPOINT "$SELECTED_STORAGE_USB") ||
        fatal "Unable to inspect target disk mountpoints."

    # No mounted filesystems is a valid state.
    if [[ -z "$mountpoints_output" ]]; then
        msg "No mounted filesystems found. Continuing."
        return 0
    fi

    mapfile -t mountpoints <<< "$mountpoints_output"

    # Unmount child filesystems before their parent filesystems.
    for (( index=${#mountpoints[@]}-1; index>=0; index-- )); do

        mountpoint="${mountpoints[index]}"

        [[ -n "$mountpoint" ]] || continue

        msg "Unmounting: $mountpoint"

        sudo umount -- "$mountpoint" ||
            fatal "Failed to unmount: $mountpoint"

    done

    return 0
}


# ==============================================================================
# Metadata Cleanup
# ==============================================================================

_disk_wipe_cleanup() {

    msg "Removing filesystem signatures: $SELECTED_STORAGE_USB"

    sudo wipefs --all --force "$SELECTED_STORAGE_USB" ||
        fatal "Failed to remove filesystem signatures: $SELECTED_STORAGE_USB"

    success "Filesystem signatures removed."

    msg "Removing partition-table metadata: $SELECTED_STORAGE_USB"

    sudo sgdisk --zap-all "$SELECTED_STORAGE_USB" ||
        fatal "Failed to remove partition-table metadata: $SELECTED_STORAGE_USB"

    success "Partition-table metadata removed."

    return 0
}


# ==============================================================================
# Disk Wipe
# ==============================================================================

disk_wipe() {

    [[ -n "${SELECTED_STORAGE_USB:-}" ]] ||
        fatal "No USB storage device has been selected."

    _disk_wipe_validate_target

    msg "Starting USB storage preparation: $SELECTED_STORAGE_USB"

    _disk_wipe_cleanup

    success "USB storage preparation completed: $SELECTED_STORAGE_USB"

    return 0
}