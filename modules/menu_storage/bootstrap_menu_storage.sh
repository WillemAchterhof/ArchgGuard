#!/usr/bin/env bash

# ==============================================================================
# Menu Module Bootstrap
# ==============================================================================
# modules/menu_storage/bootstrap_menu_storage.sh
#
# Prepares the menu module.
#
# Responsibilities:
#   - Establish module paths
#   - Load module components
#
# Constraints:
#   - Definitions only at top level; all work happens in bootstrap_menu_storage.
#   - Components are loaded, never executed.
#   - Inherits PROJECT_DIR, shell options and traps from the orchestrator.
# ==============================================================================

# ==============================================================================
# Module Environment
# ==============================================================================

menu_initialization() {

    readonly MENU_DIR="$MODULES_DIR/menu_storage"
}

# ==============================================================================
# Load Module Components
# ==============================================================================

load_menu_components() {
    load_components "$MENU_DIR" "menu_storage_initialization.sh"
    load_components "$MENU_DIR" "menu_storage_display.sh"
    load_components "$MENU_DIR" "menu_storage_input.sh"
    
}

# ==============================================================================
# Bootstrap
# ==============================================================================

bootstrap_menu_storage() {

    menu_initialization
    load_menu_components
    
    success "Completed: Menu bootstrap"
}