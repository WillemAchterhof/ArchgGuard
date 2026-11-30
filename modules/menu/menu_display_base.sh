#!/usr/bin/env bash

# ==============================================================================
# Menu Base Display
# ==============================================================================
# modules/menu/menu_display_base.sh
#
# Displays shared elements used by interactive menus.
#
# Responsibilities:
#   - Display menu instructions
#   - Display user input guidance
#   - Separate menu content from the terminal output
#
# Provides:
#   - menu_display_base()
#
# Dependencies:
#   - msg()
#
# Constraints:
#   - Definitions only; no source-time side effects.
#   - Does not display storage devices.
#   - Does not process user input.
#   - Does not select storage devices.
#   - Does not modify storage devices.
# ==============================================================================


# ==============================================================================
# Display Menu Base
# ==============================================================================

menu_display_base() {

    printf '\n'
    printf '%s\n' "--------------------------------------------------"
    printf '%s\n' " Enter the number of your preferred device."
    printf '%s\n' "--------------------------------------------------"
    printf '\n'

    return 0
}