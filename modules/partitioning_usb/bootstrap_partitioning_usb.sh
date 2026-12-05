#!/usr/bin/env bash

# ==============================================================================
# USB Partitioning Module Bootstrap
# ==============================================================================
# modules/partitioning_usb/bootstrap_partitioning_usb.sh
#
# Prepares the USB partitioning module.
#
# Responsibilities:
#   - Establish module paths
#   - Load module components
#
# Constraints:
#   - Definitions only at top level; all work happens in bootstrap_partitioning_usb.
#   - Components are loaded, never executed.
#   - Inherits PROJECT_DIR, shell options and traps from the orchestrator.
# ==============================================================================

# ==============================================================================
# Module Environment
# ==============================================================================

partitioning_usb_initialize() {

    readonly PARTITIONING_USB_DIR="$MODULES_DIR/partitioning_usb"
}

# ==============================================================================
# Load Module Components
# ==============================================================================

load_partitioning_usb_components() {

    load_components "$PARTITIONING_USB_DIR" "partitioning_usb_initialization.sh"
    load_components "$PARTITIONING_USB_DIR" "partitioning_usb_warning.sh"
    load_components "$PARTITIONING_USB_DIR" "partitioning_usb_cleaning.sh"

    #load_components "$PARTITIONING_USB_DIR" "partition_agboot.sh"
    #load_components "$PARTITIONING_USB_DIR" "partition_agiso.sh"
    #load_components "$PARTITIONING_USB_DIR" "partition_agkeys.sh"
    #load_components "$PARTITIONING_USB_DIR" "partition_aginstall.sh"
}

# ==============================================================================
# Bootstrap
# ==============================================================================

bootstrap_partitioning_usb() {

    partitioning_usb_initialize
    load_partitioning_usb_components

    success "Completed: USB partitioning bootstrap"
}
