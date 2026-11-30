#!/usr/bin/env bash

# ==============================================================================
# Menu Display
# ==============================================================================
# modules/menu/menu_display.sh
#
# Provides:
#   - menu_usb()
#   - menu_internal()
#   - menu_display_generic()
#
# Requires:
#   - STORAGE_USB_DISKS
#   - STORAGE_INTERNAL_DISKS
#   - msg()
#   - warn()
#
# Constraints:
#   - Definitions only; no source-time side effects.
#   - Displays storage information only.
#   - Does not handle keyboard input.
#   - Does not discover, classify or verify devices.
#   - Does not modify storage arrays.
# ==============================================================================


# ==============================================================================
# USB Storage Menu
# ==============================================================================


menu_usb() {

    local result

    while true; do

        storage_disks_discover
        storage_disks_classify

        clear

        printf '\n'
        printf '%s\n' '================================================'
        printf '%s\n' ' ArchGuard - USB Storage Selection'
        printf '%s\n' '================================================'
        printf '\n'

        printf '%s\n' 'Select a USB drive for the ArchGuard installation media.'
        printf '\n'

        menu_display_generic "usb"

        menu_input_handle "usb"
        result=$?

        case "$result" in
            0)
                storage_fingerprinting_usb "$SELECTED_STORAGE_USB"
                return $?
                ;;
            1)
                return 1
                ;;
            2)
                msg "Refreshing USB storage devices."
                ;;
        esac

    done
}
