#!/usr/bin/env bash

# ==============================================================================
# Menu Input Handler
# ==============================================================================
# modules/menu/menu_handle_input.sh
#
# Handles user input for interactive menus.
#
# Responsibilities:
#   - Receive the menu type
#   - Read user selection
#   - Validate numeric input
#   - Validate selection against available menu items
#   - Resolve the selected device
#
# Provides:
#   - menu_handle_input()
#
# Requires:
#   - STORAGE_USB_DISKS
#   - warn()
#   - msg()
#
# Populates:
#   - SELECTED_STORAGE_USB
#
# Constraints:
#   - Definitions only; no source-time side effects.
#   - Does not discover or classify devices.
#   - Does not initialize storage inventory.
#   - Does not display menu entries.
#   - Does not fingerprint or verify devices.
#   - Does not modify storage devices.
# ==============================================================================

menu_handle_usb() {
    menu_handle_input "usb"
}

menu_handle_internal() {
    menu_handle_input "internal"
}

# ==============================================================================
# Handle Menu Input
# ==============================================================================


menu_handle_input() {

    if (( $# != 1 )); then
        warn "menu_handle_input requires exactly one menu type"
        return 1
    fi

    local menu_type="$1"
    local selection
    local selected_index

    # --------------------------------------------------------------------------
    # Read user selection
    # --------------------------------------------------------------------------

    printf 'Selection: '

    if ! IFS= read -r selection; then
        warn "Unable to read menu selection"
        return 1
    fi

    # --------------------------------------------------------------------------
    # Handle refresh request
    # --------------------------------------------------------------------------

    if [[ "$selection" =~ ^[rR]$ ]]; then
        msg "Refreshing storage inventory..."
        return 2
    fi

    # --------------------------------------------------------------------------
    # Validate numeric input
    # --------------------------------------------------------------------------

    if [[ ! "$selection" =~ ^[0-9]+$ ]]; then
        warn "Invalid selection: enter a number or R to refresh"
        return 1
    fi

    selected_index=$((10#$selection - 1))

    # --------------------------------------------------------------------------
    # Resolve menu selection
    # --------------------------------------------------------------------------
    case "$menu_type" in
    
        usb)
    
            if [[ "$selection" =~ ^[rR]$ ]]; then
                menu_usb
                return $?
            fi
    
            if (( selected_index < 0 ||
                  selected_index >= ${#STORAGE_USB_DISKS[@]} )); then
                warn "USB selection is out of range"
                return 1
            fi
    
            SELECTED_STORAGE_USB="${STORAGE_USB_DISKS[selected_index]}"
    
            msg "Selected storage device: $SELECTED_STORAGE_USB"
            ;;
    
        internal)
    
            if [[ "$selection" =~ ^[rR]$ ]]; then
                menu_internal
                return $?
            fi
    
            if (( selected_index < 0 ||
                  selected_index >= ${#STORAGE_INTERNAL_DISKS[@]} )); then
                warn "Internal selection is out of range"
                return 1
            fi
    
            SELECTED_STORAGE_INTERNAL="${STORAGE_INTERNAL_DISKS[selected_index]}"
    
            msg "Selected storage device: $SELECTED_STORAGE_INTERNAL"
            ;;
    
        *)
    
            warn "Unsupported menu type: $menu_type"
            return 1
            ;;
    
    esac

    return 0
}
