
#!/usr/bin/env bash

# ==============================================================================
# Storage Initialization
# ==============================================================================
# modules/storage_handling/storage_initialization.sh
#
# Initializes the storage device inventory.
#
# Responsibilities:
#   - Coordinate storage device discovery
#   - Coordinate storage device classification
#   - Prepare storage inventory for subsequent operations
#
# Provides:
#   - storage_disks_initialize()
#
# Requires:
#   - storage_disks_discover()
#   - storage_disks_classify()
#   - msg()
#
# Populates:
#   - STORAGE_DISKS
#   - STORAGE_USB_DISKS
#   - STORAGE_INTERNAL_DISKS
#   - STORAGE_OTHER_DISKS
#
# Constraints:
#   - Definitions only; no source-time side effects.
#   - Does not discover devices directly.
#   - Does not classify devices directly.
#   - Does not display selection menus.
#   - Does not select storage devices.
#   - Does not fingerprint or verify devices.
#   - Does not modify storage devices.
# ==============================================================================


# ==============================================================================
# Initialize Storage Inventory
# ==============================================================================

storage_disks_initialize() {

    # --------------------------------------------------------------------------
    # Discover available storage devices
    # --------------------------------------------------------------------------

    storage_disks_discover

    # --------------------------------------------------------------------------
    # Classify discovered storage devices
    # --------------------------------------------------------------------------

    storage_disks_classify

    # --------------------------------------------------------------------------
    # Report completion
    # --------------------------------------------------------------------------

    msg "Storage inventory initialized"

    return 0
}
