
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
# Internal functions:
#   - _storage_selection_menu()
#   - _storage_selection_display()
#
# Requires:
#   - STORAGE_USB_DISKS
#   - STORAGE_INTERNAL_DISKS
#   - SELECTED_STORAGE_USB
#   - SELECTED_STORAGE_INTERNAL
#   - msg()
#   - warn()
#   - success()
#   - fatal()
#
# Constraints:
#   - Definitions only; no source-time side effects.
#   - Does not discover storage devices.
#   - Does not classify storage devices.
#   - Does not verify storage devices.
#   - Does not capture storage fingerprints.
#   - Does not modify storage devices.
#   - Does not modify the available-device arrays.
#   - Selection requires explicit user confirmation.
# ==============================================================================


# ==============================================================================
# Storage Selection Display
# ==============================================================================

_storage_selection_display() {

    clear

    local array_name="$1"
    local storage_type="$2"

    local -n storage_devices="$array_name"

    local index
    local device

    printf '\n'
    printf '%s\n' '================================================'
    printf ' ArchGuard - %s Storage Selection\n' "$storage_type"
    printf '%s\n' '================================================'
    printf '\n'

    printf 'Select the %s storage device.\n' "$storage_type"
    printf '\n'

    if (( ${#storage_devices[@]} == 0 )); then
        warn "No $storage_type storage devices available."
        return 1
    fi

    # --------------------------------------------------------------------------
    # Display available devices
    # --------------------------------------------------------------------------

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
    printf '%s\n' 'Press Q to cancel.'
    printf '\n'

    return 0
}


# ==============================================================================
# Storage Selection Menu
# ==============================================================================

_storage_selection_menu() {

    # --------------------------------------------------------------------------
    # Validate function arguments
    # --------------------------------------------------------------------------

    if (( $# != 3 )); then
        fatal "_storage_selection_menu requires an array, storage type and target variable"
        return 1
    fi

    local array_name="$1"
    local storage_type="$2"
    local selected_variable="$3"

    local array_declaration

    local selected_index=0
    local key=""
    local device
    local count

    # --------------------------------------------------------------------------
    # Validate supported selection targets
    # --------------------------------------------------------------------------

    case "$array_name:$storage_type:$selected_variable" in

        STORAGE_USB_DISKS:USB:SELECTED_STORAGE_USB)
            ;;

        STORAGE_INTERNAL_DISKS:Internal:SELECTED_STORAGE_INTERNAL)
            ;;

        *)
            fatal "Invalid storage selection configuration: $array_name / $storage_type / $selected_variable"
            return 1
            ;;

    esac

    # --------------------------------------------------------------------------
    # Verify required storage array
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
    # Verify selected storage variable
    # --------------------------------------------------------------------------

    if ! declare -p "$selected_variable" &>/dev/null; then
        fatal "Required selection variable is not initialized: $selected_variable"
        return 1
    fi

    # --------------------------------------------------------------------------
    # Create references to storage variables
    # --------------------------------------------------------------------------

    local -n storage_devices="$array_name"
    local -n selected_storage="$selected_variable"

    # --------------------------------------------------------------------------
    # Reset previous selection
    # --------------------------------------------------------------------------

    selected_storage=""

    msg "Starting $storage_type storage selection."

    # --------------------------------------------------------------------------
    # Check available devices
    # --------------------------------------------------------------------------

    count="${#storage_devices[@]}"

    if (( count == 0 )); then
        warn "No $storage_type storage devices available for selection."
        return 1
    fi

    # --------------------------------------------------------------------------
    # Require interactive terminal input
    # --------------------------------------------------------------------------

    if [[ ! -t 0 ]]; then
        warn "Storage selection requires interactive terminal input."
        return 1
    fi

    # --------------------------------------------------------------------------
    # Display selection menu
    # --------------------------------------------------------------------------

    _storage_selection_display "$array_name" "$storage_type" || return 1

    # --------------------------------------------------------------------------
    # Process user input
    # --------------------------------------------------------------------------

    while true; do

        key=""

        if ! IFS= read -r -s -n 1 key; then
            printf '\n'
            msg "$storage_type storage selection cancelled (EOF)."
            return 1
        fi

        case "$key" in

            # ------------------------------------------------------------------
            # Confirm selection
            # ------------------------------------------------------------------

            '')

                if (( selected_index == 0 )); then
                    warn "Select a storage device before confirming."
                    continue
                fi

                device="${storage_devices[$((selected_index - 1))]}"

                # Commit the selection.
                selected_storage="$device"

                printf '\n\n'

                success "Selected $storage_type storage: $selected_storage"

                return 0
                ;;

            # ------------------------------------------------------------------
            # Cancel selection
            # ------------------------------------------------------------------

            q|Q)

                printf '\n'

                msg "$storage_type storage selection cancelled."

                return 1
                ;;

            # ------------------------------------------------------------------
            # Numeric selection
            # ------------------------------------------------------------------

            [0-9])

                if (( key == 0 || key > count )); then
                    warn "Invalid storage selection: $key"
                    continue
                fi

                selected_index="$key"

                device="${storage_devices[$((selected_index - 1))]}"

                printf '\r\033[KSelected: %s' "$device"
                ;;

            # ------------------------------------------------------------------
            # Navigate down
            # ------------------------------------------------------------------

            j|J)

                if (( selected_index < count )); then
                    selected_index=$((selected_index + 1))
                fi

                if (( selected_index > 0 )); then
                    device="${storage_devices[$((selected_index - 1))]}"
                    printf '\r\033[KSelected: %s' "$device"
                fi

                ;;

            # ------------------------------------------------------------------
            # Navigate up
            # ------------------------------------------------------------------

            k|K)

                if (( selected_index > 1 )); then
                    selected_index=$((selected_index - 1))
                fi

                if (( selected_index > 0 )); then
                    device="${storage_devices[$((selected_index - 1))]}"
                    printf '\r\033[KSelected: %s' "$device"
                fi

                ;;

            # ------------------------------------------------------------------
            # Ignore unsupported input
            # ------------------------------------------------------------------

            *)
                ;;

        esac

    done
}

# ==============================================================================
# USB Storage Selection
# ==============================================================================

select_storage_usb() {

    storage_disks_discover
    storage_disks_classify

    _storage_selection_menu \
        "STORAGE_USB_DISKS" \
        "USB" \
        "SELECTED_STORAGE_USB"

    storage_fingerprinting_usb "$SELECTED_STORAGE_USB"
}


# ==============================================================================
# Internal Storage Selection
# ==============================================================================

select_storage_internal() {

    storage_disks_discover
    storage_disks_classify

    _storage_selection_menu \
        "STORAGE_INTERNAL_DISKS" \
        "Internal" \
        "SELECTED_STORAGE_INTERNAL"
    
    storage_fingerprinting_internal "$SELECTED_STORAGE_INTERNAL"
}