
#!/usr/bin/env bash

# ==============================================================================
# Disk Partitioning Module Bootstrap
# ==============================================================================
# modules/disk_partitioning/bootstrap_disk_partitioning.sh
#
# Prepares the disk partitioning module.
#
# Responsibilities:
#   - Establish module paths
#   - Load module components
#
# Constraints:
#   - Definitions only at top level; all work happens in bootstrap_disk_partitioning.
#   - Components are loaded, never executed.
#   - Inherits PROJECT_DIR, shell options and traps from the orchestrator.
# ==============================================================================

# ==============================================================================
# Module Environment
# ==============================================================================

disk_partitioning_initialization() {

    readonly DISK_PARTITIONING_DIR="$MODULES_DIR/disk_partitioning"
}

# ==============================================================================
# Load Module Components
# ==============================================================================

load_disk_partitioning_components() {

    load_components "$DISK_PARTITIONING_DIR" "disk_partitioning_initialization.sh"
    load_components "$DISK_PARTITIONING_DIR" "disk_cleaning_warning.sh"
    #oad_components "$DISK_PARTITIONING_DIR" "disk_cleaning.sh"
    #load_components "$DISK_PARTITIONING_DIR" "partition_agboot.sh"
    #load_components "$DISK_PARTITIONING_DIR" "partition_agiso.sh"
    #load_components "$DISK_PARTITIONING_DIR" "partition_agkeys.sh"
    #load_components "$DISK_PARTITIONING_DIR" "partition_aginstall.sh"
}

# ==============================================================================
# Bootstrap
# ==============================================================================

bootstrap_disk_partitioning() {

    disk_partitioning_initialization
    load_disk_partitioning_components

    success "Completed: Disk partitioning bootstrap"
}
