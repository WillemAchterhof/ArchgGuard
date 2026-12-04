
#!/usr/bin/env bash

# ==============================================================================
# Disk Cleaning Warning
# ==============================================================================
# modules/disk_partitioning/disk_cleaning_warning.sh
#
# Handles user confirmation before destructive disk operations.
#
# Provides:
#   - disk_cleaning_warning()
#
# Private functions:
#   - _disk_cleaning_display_warning()
#   - _disk_cleaning_collect_passphrase()
#   - _disk_cleaning_confirm()
#
# Requires:
#   - SELECTED_STORAGE_USB
#   - AGKEYS_LUKS_PASSPHRASE
#   - msg()
#   - warn()
#   - fatal()
#
# Constraints:
#   - Definitions only; no source-time side effects.
#   - Never logs or displays the passphrase.
#   - Does not perform disk operations.
# ==============================================================================

# ==============================================================================
# Display Warning
# ==============================================================================

_disk_cleaning_display_warning() {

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

    return 0
}

# ==============================================================================
# Collect AGKEYS LUKS Passphrase
# ==============================================================================

_disk_cleaning_collect_passphrase() {

    local luks_passphrase=""
    local luks_passphrase_confirmation=""

    printf '%s' "Enter AGKEYS LUKS passphrase: "

    IFS= read -r -s luks_passphrase || {
        printf '\n'
        fatal "Failed to read LUKS passphrase."
    }

    printf '\n'

    [[ -n "$luks_passphrase" ]] ||
        fatal "LUKS passphrase cannot be empty."

    printf '%s' "Confirm AGKEYS LUKS passphrase: "

    IFS= read -r -s luks_passphrase_confirmation || {
        printf '\n'
        unset luks_passphrase
        fatal "Failed to confirm LUKS passphrase."
    }

    printf '\n'

    if [[ "$luks_passphrase" != "$luks_passphrase_confirmation" ]]; then
        unset luks_passphrase luks_passphrase_confirmation
        fatal "LUKS passphrases do not match."
    fi

    unset luks_passphrase_confirmation

    AGKEYS_LUKS_PASSPHRASE="$luks_passphrase"

    unset luks_passphrase

    return 0
}

# ==============================================================================
# Final Confirmation
# ==============================================================================

_disk_cleaning_confirm() {

    local confirmation=""

    printf '\n'
    warn "LAST WARNING:"

    printf '\n'
    printf '%s WILL BE WIPED AND REPARTITIONED.\n' "$SELECTED_STORAGE_USB"
    printf '\n'
    printf '%s' "Type ERASE to continue: "

    IFS= read -r confirmation || {
        fatal "Failed to read final confirmation."
    }

    [[ "$confirmation" == "ERASE" ]] ||
        fatal "Disk preparation cancelled by user."

    return 0
}

# ==============================================================================
# Disk Cleaning Warning
# ==============================================================================

disk_cleaning_warning() {

    [[ -n "${SELECTED_STORAGE_USB:-}" ]] ||
        fatal "No USB storage device has been selected."

    _disk_cleaning_display_warning

    _disk_cleaning_collect_passphrase

    _disk_cleaning_confirm

    return 0
}
