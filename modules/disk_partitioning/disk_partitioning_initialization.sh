#!/usr/bin/env bash

# ==============================================================================
# Disk Partitioning Initialization
# ==============================================================================
# modules/disk_partitioning/disk_partitioning_initialization.sh
#
# Coordinates preparation of the ArchGuard installation USB.
#
# Responsibilities:
#   - Coordinate disk cleaning
#   - Coordinate individual partition creation
#   - Coordinate the complete USB preparation workflow
#
# Provides:
#   - prepare_usb()
#
# Requires:
#   - disk_cleaning()
#   - partition_agboot()
#   - partition_agiso()
#   - partition_agkeys()
#   - partition_aginstall()
#
# Constraints:
#   - Definitions only; no source-time side effects.
#   - Does not implement disk cleaning.
#   - Does not implement individual partition creation.
#   - Does not format or encrypt partitions directly.
#   - Does not discover or select storage devices.
# ==============================================================================

# ==============================================================================
# Prepare USB
# ==============================================================================

prepare_usb() {

    disk_cleaning_warning
    
    storage_verification "$SELECTED_STORAGE_USB" "usb" || {
        fatal "Selected USB failed storage verification. Disk cleaning aborted."
    }
    
    disk_wipe "$SELECTED_STORAGE_USB"

    #partition_agboot
    #partition_agiso
    #partition_agkeys
    #partition_aginstall

    return 0
}
