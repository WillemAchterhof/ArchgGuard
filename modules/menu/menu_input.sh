#!/usr/bin/env bash

# ==============================================================================
# Menu Input
# ==============================================================================
# modules/menu/menu_input.sh
#
# Handles interactive storage menu input.
#
# Provides:
#   - menu_input_handle()
#
# Requires:
#   - storage_devices (array nameref from caller)
#   - selected_storage (variable nameref from caller)
#   - count (number of available devices from caller)
#   - msg()
#   - warn()
#   - success()
#
# Constraints:
#   - Definitions only; no source-time side effects.
#   - Does not display the device list.
#   - Does not discover or classify devices.
#   - Does not verify devices.
#   - Does not modify available-device arrays.
# ==============================================================================

# ==============================================================================
# Menu Input Handler
# ==============================================================================

menu_input_handle() {

    local storage_type="$1"
    local array_name
    local selection_name

    case "$storage_type" in
        usb)
            array_name="STORAGE_USB_DISKS"
            selection_name="SELECTED_STORAGE_USB"
            ;;
        internal)
            array_name="STORAGE_INTERNAL_DISKS"
            selection_name="SELECTED_STORAGE_INTERNAL"
            ;;
        *)
            return 1
            ;;
    esac

    local -n storage_devices="$array_name"
    local -n selected_storage="$selection_name"

    local count="${#storage_devices[@]}"
    local key=""
    local selected_index=0
    local device

    # Your existing input loop continues here.
}
