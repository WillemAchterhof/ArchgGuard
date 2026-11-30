#!/usr/bin/env bash

# ==============================================================================
# Storage Selection
# ==============================================================================
# modules/storage_handling/storage_selection.sh
#
# Handles user selection of storage devices.
#
# Provides:
#   - select_storage_usb()
#   - select_storage_internal()
#
# Requires:
#   - STORAGE_USB_DISKS
#   - STORAGE_INTERNAL_DISKS
#   - SELECTED_STORAGE_USB
#   - SELECTED_STORAGE_INTERNAL
#   - storage_disks_discover()
#   - storage_disks_classify()
#   - menu_storage_usb()
#   - storage_fingerprinting_usb()
#   - storage_fingerprinting_internal()
# ==============================================================================


# ==============================================================================
# USB Storage Selection
# ==============================================================================

select_storage_usb() {

    storage_disks_discover
    storage_disks_classify

    menu_storage_usb || return 1

    storage_fingerprinting_usb "$SELECTED_STORAGE_USB"
}


# ==============================================================================
# Internal Storage Selection
# ==============================================================================

select_storage_internal() {

    storage_disks_discover
    storage_disks_classify

    # Internal menu handling will be extracted separately.

    storage_fingerprinting_internal "$SELECTED_STORAGE_INTERNAL"
}
