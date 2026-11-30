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

    clear

    printf '\n'
    printf '%s\n' '================================================'
    printf '%s\n' ' ArchGuard - USB Storage Selection'
    printf '%s\n' '================================================'
    printf '\n'

    printf '%s\n' 'Select a USB drive for the ArchGuard installation media.'
    printf '\n'

    menu_display_generic "usb"
}


# ==============================================================================
# Internal Storage Menu
# ==============================================================================

menu_internal() {

    clear

    printf '\n'
    printf '%s\n' '================================================'
    printf '%s\n' ' ArchGuard - Internal Storage Selection'
    printf '%s\n' '================================================'
    printf '\n'

    printf '%s\n' 'Select an internal disk for the ArchGuard installation.'
    printf '\n'

    menu_display_generic "internal"
}


# ==============================================================================
# Generic Storage Display
# ==============================================================================

menu_display_generic() {

    local storage_type="$1"
    local -n storage_devices

    case "$storage_type" in
        usb)
            storage_devices="STORAGE_USB_DISKS"
            ;;
        internal)
            storage_devices="STORAGE_INTERNAL_DISKS"
            ;;
        *)
            return 1
            ;;
    esac

    local index
    local device

    if (( ${#storage_devices[@]} == 0 )); then
        warn "No $storage_type storage devices available."
        return 1
    fi

    for index in "${!storage_devices[@]}"; do

        device="${storage_devices[$index]}"

        printf ' [ %d ] - %s\n' \
            "$((index + 1))" \
            "$device"

    done

    printf '\n'
    printf '%s\n' 'Press a number to preview a device.'
    printf '%s\n' 'Press ENTER to confirm your selection.'
    printf '%s\n' 'Press R to refresh the device list.'
    printf '%s\n' 'Press Q to cancel.'
    printf '\n'
}
