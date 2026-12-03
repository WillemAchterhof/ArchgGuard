#!/usr/bin/env bash

# ==============================================================================
# Project Pipeline
# ==============================================================================
# orchestrator/project_pipeline.sh
#
# Defines the load order of the project modules.
#
# Dependencies:
#   - load_module()    (lib/integrity/integrity_module_loader.sh)
#
# Constraints:
#   - Loads and bootstraps modules only.
#   - Never executes module run functions.
#   - All modules load before any module executes.
#   - Execution order lives in project_orchestrator.sh.
#   - Call only in errexit-active context (not inside if, ||, or !).
# ==============================================================================

# ==============================================================================
# Pipeline
# ==============================================================================

pipeline_modules_initialization() {
    
    readonly -a PIPELINE_MODULES=(
        "storage_handling"
        "menu_storage"
        "disk_partitioning"
        # ... module load order grows here
    )
}

# ==============================================================================
# Load Pipeline Modules
# ==============================================================================

load_pipeline_modules() {

    pipeline_modules_initialization

    local module_name

    for module_name in "${PIPELINE_MODULES[@]}"; do
        AG_CURRENT_MODULE="$module_name"
        load_module "$module_name"
    done

    unset AG_CURRENT_MODULE
}