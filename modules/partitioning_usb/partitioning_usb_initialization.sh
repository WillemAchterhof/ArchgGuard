#!/usr/bin/env bash

# ==============================================================================
# USB Partitioning Initialization
# ==============================================================================
# modules/partitioning_usb/partitioning_usb_initialization.sh
#
# Coordinates preparation of the selected ArchGuard installation USB.
#
# Responsibilities:
#   - Coordinate USB cleaning
#   - Coordinate individual USB partition creation
#   - Coordinate the complete USB preparation workflow
#
# Provides:
#   - prepare_usb()
#
# Requires:
#   - SELECTED_STORAGE_USB
#   - disk_cleaning_warning()
#   - storage_verification()
#   - disk_wipe()
#
# Constraints:
#   - Definitions only; no source-time side effects.
#   - Operates exclusively on SELECTED_STORAGE_USB.
#   - Does not discover or select storage devices.
#   - Does not implement disk cleaning.
#   - Does not implement individual partition creation.
#   - Does not format or encrypt partitions directly.
# ==============================================================================

# ==============================================================================
# Prepare USB
# ==============================================================================


#!/usr/bin/env bash

# ==============================================================================
# USB Partitioning Initialization
# ==============================================================================

prepare_usb() {
    
    disk_cleaning_warning

    storage_verification_usb ||
        fatal "Selected USB failed storage verification. Disk cleaning aborted."

    disk_wipe

    #partition_agboot
    #partition_agiso
    #partition_agkeys
    #partition_aginstall

    success "Completed: USB preparation"

    return 0
}
