#!/usr/bin/env bash

# ==============================================================================
# INTERNAL Menu Display
# ==============================================================================
# modules/menu/menu_display_internal.sh
#
# Displays available INTERNAL storage devices.
#
# Responsibilities:
#   - Display detected INTERNAL storage devices
#   - Display a numbered list of available devices
#   - Provide device information for user selection
#
# Provides:
#   - menu_display_internal()
#
# Requires:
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
# Display INTERNAL Storage Devices
# ==============================================================================

menu_display_internal() {

    local device
    local model
    local size
    local index=1

    # --------------------------------------------------------------------------
    # Verify INTERNAL storage inventory
    # --------------------------------------------------------------------------

    if (( ${#STORAGE_INTERNAL_DISKS[@]} == 0 )); then
        warn "No INTERNAL storage devices available for selection"
        return 1
    fi


    # --------------------------------------------------------------------------
    # Display INTERNAL storage devices
    # --------------------------------------------------------------------------

    printf "Available USB storage devices:\n\n"

    for device in "${STORAGE_INTERNAL_DISKS[@]}"; do

        model=$(lsblk -dnro MODEL "$device" 2>/dev/null)
        size=$(lsblk -dnro SIZE "$device" 2>/dev/null)

        printf '  %d) %s | %s | %s\n' \
            "$index" \
            "$device" \
            "${model:-Unknown model}" \
            "${size:-Unknown size}"

        ((index++))

    done

    return 0
}
