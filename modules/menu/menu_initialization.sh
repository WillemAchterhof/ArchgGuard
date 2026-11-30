#!/usr/bin/env bash

# ==============================================================================
# Menu Initialization
# ==============================================================================
# modules/menu/menu_initialization.sh
#
# Initializes and coordinates interactive menu workflows.
#
# Responsibilities:
#   - Initialize the required information for a menu
#   - Coordinate menu display functions
#   - Coordinate user input handling
#
# Provides:
#   - menu_usb()
#   - menu_internal()
#
# Requires:
#   - storage_disks_initialize()
#   - menu_display_usb()
#   - menu_display_base()
#   - menu_handle_input()
#
# Constraints:
#   - Definitions only; no source-time side effects.
#   - Does not discover or classify storage devices.
#   - Does not implement menu rendering.
#   - Does not process user input directly.
#   - Does not select or modify storage devices.
# ==============================================================================

# ==============================================================================
# USB Storage Menu
# ==============================================================================

menu_usb() {

    storage_disks_initialize

    clear
    
    menu_display_usb
    menu_display_base
    menu_handle_usb
    storage_fingerprinting_usb

    return 0
}

#menu_internal() {

    #storage_disks_initialize
    #menu_display_internal
    #menu_display_base
    #menu_handle_input "internal"
    #storage_fingerprinting "$SELECTED_STORAGE_internal" "internal"

    #return 0
#}