#!/usr/bin/env bash

# ==============================================================================
# Storage Menu Display
# ==============================================================================
# modules/menu_storage/menu_storage_display.sh
#
# Displays available storage devices.
#
# Responsibilities:
#   - Display detected USB storage devices
#   - Display detected internal storage devices
#   - Display a numbered list of available devices
#   - Provide device information for user selection
#
# Provides:
#   - menu_display_usb()
#   - menu_display_internal()
#   - menu_display()
#
# Requires:
#   - STORAGE_USB_DISKS
#   - STORAGE_INTERNAL_DISKS
#   - lsblk
#   - msg()
#   - warn()
#
# Constraints:
#   - Definitions only; no source-time side effects.
#   - Does not discover or classify devices.
#   - Does not initialize storage inventory.
#   - Does not process user input.
#   - Does not select storage devices.
#   - Does not fingerprint or verify devices.
#   - Does not modify storage devices.
# ==============================================================================

# ==============================================================================
# Public Display Functions
# ==============================================================================

menu_display_usb() {
    menu_display_storage "usb"
}

menu_display_internal() {
    menu_display_storage "internal"
}

menu_display_base() {

    printf '\n'
    printf '%s\n' "--------------------------------------------------"
    printf '%s\n' " Press R to refresh available storage devices."
    printf '%s\n' " Enter the number of your preferred device."
    printf '%s\n' "--------------------------------------------------"
    printf '\n'

    return 0
}

# ==============================================================================
# Display Storage Devices
# ==============================================================================

menu_display_storage() {

    local storage_type="$1"
    local storage_array
    local device
    local model
    local size
    local index=1

    # --------------------------------------------------------------------------
    # Determine storage inventory
    # --------------------------------------------------------------------------

    case "$storage_type" in

        usb)
            storage_array="STORAGE_USB_DISKS"
            ;;

        internal)
            storage_array="STORAGE_INTERNAL_DISKS"
            ;;

        *)
            warn "Invalid storage type: $storage_type"
            return 1
            ;;

    esac

    # --------------------------------------------------------------------------
    # Verify storage inventory
    # --------------------------------------------------------------------------

    if ! declare -p "$storage_array" &>/dev/null; then
        warn "Storage inventory not initialized: $storage_array"
        return 1
    fi

    # --------------------------------------------------------------------------
    # Display available storage devices
    # --------------------------------------------------------------------------

    local -n storage_disks="$storage_array"

    if (( ${#storage_disks[@]} == 0 )); then
        warn "No $storage_type storage devices available for selection"
    fi

    printf "Available %s storage devices:\n\n" "$storage_type"

    clear
    
    for device in "${storage_disks[@]}"; do

        model=$(lsblk -dnro MODEL "$device" 2>/dev/null)
        size=$(lsblk -dnro SIZE "$device" 2>/dev/null)

        printf '  %d) %s | %s | %s\n' \
            "$index" \
            "$device" \
            "${model:-Unknown model}" \
            "${size:-Unknown size}"

        ((index++))
    
    done

    menu_display_base
    
    return 0
}