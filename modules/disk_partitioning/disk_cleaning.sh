
#!/usr/bin/env bash

# ==============================================================================
# Disk Cleaning
# ==============================================================================
# modules/disk_partitioning/disk_cleaning.sh
#
# Performs controlled wiping of the selected storage device.
#
# Responsibilities:
#   - Validate the selected disk and wipe mode
#   - Perform the requested wiping operation
#   - Remove filesystem signatures
#   - Remove partition-table metadata
#
# Provides:
#   - disk_cleaning()
#
# Requires:
#   - AG_P_DISK
#   - AG_P_DISK_WIPE_MODE
#   - msg()
#   - success()
#   - fatal()
#   - wipefs
#   - sgdisk
#   - blockdev
#   - head
#   - dd
#
# Constraints:
#   - Definitions only; no source-time side effects.
#   - Does not discover or select storage devices.
#   - Does not request user confirmation.
#   - Does not create partitions or filesystems.
# ==============================================================================


# ==============================================================================
# Random Data Overwrite
# ==============================================================================

_disk_cleaning_random_pass() {
    local disk="$1"
    local disk_size="$2"

    (
        set -o pipefail

        head -c "$disk_size" /dev/urandom |
            dd of="$disk" \
                bs=4M \
                iflag=fullblock \
                conv=fsync \
                status=progress
    ) || fatal "Random-data overwrite failed: $disk"

    return 0
}


# ==============================================================================
# Disk Cleaning
# ==============================================================================

disk_cleaning() {

    local disk="${AG_P_DISK:-}"
    local wipe_mode="${AG_P_DISK_WIPE_MODE:-}"

    local disk_size
    local pass
    local command

    # --------------------------------------------------------------------------
    # Validate selected disk
    # --------------------------------------------------------------------------

    [[ -n "$disk" ]] ||
        fatal "No disk has been selected for cleaning."

    [[ -b "$disk" ]] ||
        fatal "Selected disk is not a valid block device: $disk"

    # --------------------------------------------------------------------------
    # Validate wipe mode
    # --------------------------------------------------------------------------

    case "$wipe_mode" in
        quick|secure|paranoia)
            ;;
        *)
            fatal "Unknown disk wipe mode: $wipe_mode"
            ;;
    esac

    # --------------------------------------------------------------------------
    # Check required commands
    # --------------------------------------------------------------------------

    for command in wipefs sgdisk; do
        command -v "$command" >/dev/null 2>&1 ||
            fatal "Required command is unavailable: $command"
    done

    if [[ "$wipe_mode" != "quick" ]]; then
        for command in blockdev head dd; do
            command -v "$command" >/dev/null 2>&1 ||
                fatal "Required command is unavailable: $command"
        done

        disk_size=$(blockdev --getsize64 "$disk") ||
            fatal "Unable to determine disk size: $disk"

        [[ "$disk_size" =~ ^[0-9]+$ ]] &&
            (( disk_size > 0 )) ||
            fatal "Invalid disk size: $disk"
    fi

    # --------------------------------------------------------------------------
    # Perform selected wipe operation
    # --------------------------------------------------------------------------

    case "$wipe_mode" in

        quick)
            msg "Wiping disk (quick): $disk"
            ;;

        secure)
            msg "Wiping disk (secure, 1 pass): $disk"
            msg "Writing random data across the entire disk."
            msg "This may take a while."

            _disk_cleaning_random_pass "$disk" "$disk_size"
            ;;

        paranoia)
            for pass in 1 2 3; do
                msg "Wiping disk (paranoia, pass $pass/3): $disk"

                _disk_cleaning_random_pass "$disk" "$disk_size"
            done
            ;;

    esac

    # --------------------------------------------------------------------------
    # Remove filesystem signatures
    # --------------------------------------------------------------------------

    msg "Removing filesystem signatures: $disk"

    wipefs -a "$disk" ||
        fatal "Failed to remove filesystem signatures: $disk"

    # --------------------------------------------------------------------------
    # Remove partition-table metadata
    # --------------------------------------------------------------------------

    msg "Removing partition-table metadata: $disk"

    sgdisk --zap-all "$disk" ||
        fatal "Failed to remove partition-table metadata: $disk"

    # --------------------------------------------------------------------------
    # Complete
    # --------------------------------------------------------------------------

    success "Disk cleaning completed: $disk"

    return 0
}
