#!/usr/bin/env bash

# ==============================================================================
# USB Storage Menu
# ==============================================================================
# modules/menu/menu_storage_usb.sh
#
# Handles interactive USB storage device selection.
#
# Provides:
#   - menu_storage_usb()
#
# Internal functions:
#   - _menu_storage_usb_display()
#
# Requires:
#   - STORAGE_USB_DISKS
#   - SELECTED_STORAGE_USB
#   - msg()
#   - warn()
#   - success()
#   - fatal()
#
# Return codes:
#   - 0: Selection confirmed.
#   - 1: Selection cancelled or unavailable.
#   - 2: Refresh requested.
#
# Constraints:
#   - Definitions only; no source-time side effects.
#   - Does not discover storage devices.
#   - Does not classify storage devices.
#   - Does not verify storage devices.
#   - Does not capture storage fingerprints.
#   - Does not modify storage devices.
#   - Does not modify available-device arrays.
# ==============================================================================


# ==============================================================================
# USB Storage Display
# ==============================================================================

_menu_storage_usb_display() {

    clear

    local array_name="$1"
    local -n storage_devices="$array_name"

    local index
    local device

    printf '\n'
    printf '%s\n' '================================================'
    printf '%s\n' ' ArchGuard - USB Storage Selection'
    printf '%s\n' '================================================'
    printf '\n'

    printf '%s\n' 'Select the USB storage device.'
    printf '\n'

    if (( ${#storage_devices[@]} == 0 )); then
        warn "No USB storage devices available."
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
    printf '%s\n' 'Use J/K to navigate the list.'
    printf '%s\n' 'Press ENTER to confirm your selection.'
    printf '%s\n' 'Press R to refresh available devices.'
    printf '%s\n' 'Press Q to cancel.'
    printf '\n'

    return 0
}


# ==============================================================================
# USB Storage Menu
# ==============================================================================

menu_storage_usb() {

    local array_name="STORAGE_USB_DISKS"
    local selected_variable="SELECTED_STORAGE_USB"

    local array_declaration

    local selected_index=0
    local key=""
    local device
    local count

    # --------------------------------------------------------------------------
    # Verify storage array
    # --------------------------------------------------------------------------

    if ! array_declaration=$(declare -p "$array_name" 2>/dev/null); then
        fatal "Required storage array is not initialized: $array_name"
        return 1
    fi

    if [[ "$array_declaration" != "declare -a "* ]]; then
        fatal "Storage selection requires an indexed array: $array_name"
        return 1
    fi

    # --------------------------------------------------------------------------
    # Verify selection variable
    # --------------------------------------------------------------------------

    if ! declare -p "$selected_variable" &>/dev/null; then
        fatal "Required selection variable is not initialized: $selected_variable"
        return 1
    fi

    # --------------------------------------------------------------------------
    # Create references
    # --------------------------------------------------------------------------

    local -n storage_devices="$array_name"
    local -n selected_storage="$selected_variable"

    selected_storage=""

    # --------------------------------------------------------------------------
    # Require interactive terminal input
    # --------------------------------------------------------------------------

    if [[ ! -t 0 ]]; then
        warn "USB storage selection requires interactive terminal input."
        return 1
    fi

    # --------------------------------------------------------------------------
    # Display menu
    # --------------------------------------------------------------------------

    _menu_storage_usb_display "$array_name" || return 1

    count="${#storage_devices[@]}"

    # --------------------------------------------------------------------------
    # Process keyboard input
    # --------------------------------------------------------------------------

    while true; do

        key=""

        if ! IFS= read -r -s -n 1 key; then
            printf '\n'
            msg "USB storage selection cancelled (EOF)."
            return 1
        fi

        case "$key" in

            '')

                if (( selected_index == 0 )); then
                    warn "Select a USB storage device before confirming."
                    continue
                fi

                device="${storage_devices[$((selected_index - 1))]}"

                selected_storage="$device"

                printf '\n\n'

                success "Selected USB storage: $selected_storage"

                return 0
                ;;

            q|Q)

                printf '\n'
                msg "USB storage selection cancelled."

                return 1
                ;;

            r|R)

                printf '\n'
                msg "USB storage refresh requested."

                return 2
                ;;

            [0-9])

                if (( key == 0 || key > count )); then
                    warn "Invalid USB storage selection: $key"
                    continue
                fi

                selected_index="$key"

                device="${storage_devices[$((selected_index - 1))]}"

                printf '\r\033[KSelected: %s' "$device"
                ;;

            j|J)

                if (( selected_index < count )); then
                    selected_index=$((selected_index + 1))
                fi

                if (( selected_index > 0 )); then
                    device="${storage_devices[$((selected_index - 1))]}"
                    printf '\r\033[KSelected: %s' "$device"
                fi

                ;;

            k|K)

                if (( selected_index > 1 )); then
                    selected_index=$((selected_index - 1))
                fi

                if (( selected_index > 0 )); then
                    device="${storage_devices[$((selected_index - 1))]}"
                    printf '\r\033[KSelected: %s' "$device"
                fi

                ;;

            *)
                ;;
        esac

    done
}
