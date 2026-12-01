#!/usr/bin/env bash

# ==============================================================================
# Menu Module Bootstrap
# ==============================================================================
# modules/menu/bootstrap_menu.sh
#
# Prepares the menu module.
#
# Responsibilities:
#   - Establish module paths
#   - Load module components
#
# Constraints:
#   - Definitions only at top level; all work happens in bootstrap_menu.
#   - Components are loaded, never executed.
#   - Inherits PROJECT_DIR, shell options and traps from the orchestrator.
# ==============================================================================

# ==============================================================================
# Module Environment
# ==============================================================================

menu_initialization() {

    readonly MENU_DIR="$MODULES_DIR/menu"
}

# ==============================================================================
# Load Module Components
# ==============================================================================

load_menu_components() {
    load_components "$MENU_DIR" "menu_initialization.sh"
    load_components "$MENU_DIR" "menu_display_internal.sh"
    load_components "$MENU_DIR" "menu_display_storage.sh"
    load_components "$MENU_DIR" "menu_display_base.sh"
    load_components "$MENU_DIR" "menu_handle_input.sh"
    
}

# ==============================================================================
# Bootstrap
# ==============================================================================

bootstrap_menu() {

    menu_initialization
    load_menu_components
    
    success "Completed: Menu bootstrap"
}
