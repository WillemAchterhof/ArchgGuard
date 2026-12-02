#!/usr/bin/env bash

# ==============================================================================
# Disk Cleaning Warning
# ==============================================================================
# modules/disk_partitioning/disk_cleaning_warning.sh
#
# Handles user confirmation before destructive disk operations.
#
# Responsibilities:
#   - Display the selected USB device
#   - Collect the AGKEYS LUKS passphrase
#   - Verify both passphrase entries match
#   - Request final confirmation before disk cleaning
#
# Provides:
#   - disk_cleaning_warning()
#
# Requires:
#   - SELECTED_STORAGE_USB
#
# Constraints:
#   - Definitions only; no source-time side effects.
#   - Never logs or displays the passphrase.
#   - Does not perform disk operations.
# ==============================================================================

# ==============================================================================
# Disk Cleaning Warning
# ==============================================================================

disk_cleaning_warning() {

    local luks_passphrase=""
    local luks_passphrase_confirmation=""
    local confirmation=""

    if [[ -z "${SELECTED_STORAGE_USB:-}" ]]; then
        fatal "No USB storage device has been selected."
    fi

    clear

    printf '\n'
    printf '%s\n' "=============================================="
    printf '%s\n' "          ARCHGUARD USB PREPARATION"
    printf '%s\n' "=============================================="
    printf '\n'

    printf 'Selected device: %s\n' "$SELECTED_STORAGE_USB"
    printf '\n'

    warn "All existing data on this device will be destroyed."
    printf '\n'

    printf '%s' "Enter AGKEYS LUKS passphrase: "
    IFS= read -r -s luks_passphrase || {
        printf '\n'
        fatal "Failed to read LUKS passphrase."
    }
    printf '\n'

    if [[ -z "$luks_passphrase" ]]; then
        fatal "LUKS passphrase cannot be empty."
    fi

    printf '%s' "Confirm AGKEYS LUKS passphrase: "
    IFS= read -r -s luks_passphrase_confirmation || {
        printf '\n'
        fatal "Failed to confirm LUKS passphrase."
    }
    printf '\n'

    if [[ "$luks_passphrase" != "$luks_passphrase_confirmation" ]]; then
        unset luks_passphrase luks_passphrase_confirmation
        fatal "LUKS passphrases do not match."
    fi

    unset luks_passphrase_confirmation

    printf '\n'
    warn "LAST WARNING:"
    printf '\n'
    printf '%s WILL BE WIPED AND REPARTITIONED.\n' "$SELECTED_STORAGE_USB"
    printf '\n'
    printf '%s' "Type ERASE to continue: "

    IFS= read -r confirmation || {
        unset luks_passphrase
        fatal "Failed to read final confirmation."
    }

    if [[ "$confirmation" != "ERASE" ]]; then
        unset luks_passphrase
        fatal "Disk preparation cancelled by user."
    fi

    # Keep the passphrase available for the later LUKS creation step.
    AGKEYS_LUKS_PASSPHRASE="$luks_passphrase"
    unset luks_passphrase

    return 0
}
