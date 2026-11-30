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

    local key=""
    local selected_index=0
    local device

    # --------------------------------------------------------------------------
    # Process keyboard input
    # --------------------------------------------------------------------------

    while true; do

        key=""

        if ! IFS= read -r -s -n 1 key; then
            printf '\n'
            msg "Menu selection cancelled (EOF)."
            return 1
        fi

        case "$key" in

            '')

                if (( selected_index == 0 )); then
                    warn "Select a device before confirming."
                    continue
                fi

                device="${storage_devices[$((selected_index - 1))]}"

                selected_storage="$device"

                printf '\n'
                success "Selected storage: $selected_storage"

                return 0
                ;;

            q|Q)

                printf '\n'
                msg "Menu selection cancelled."

                return 1
                ;;

            r|R)

                printf '\n'
                msg "Storage refresh requested."

                return 2
                ;;

            [0-9])

                if (( key < 1 || key > count )); then
                    warn "Invalid device selection: $key"
                    continue
                fi

                selected_index="$key"

                device="${storage_devices[$((selected_index - 1))]}"

                printf '\r\033[KSelected: %s' "$device"
                ;;

            *)
                ;;

        esac

    done
}
