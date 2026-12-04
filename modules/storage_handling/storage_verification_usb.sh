
#!/usr/bin/env bash

# ==============================================================================
# USB Storage Verification
# ==============================================================================
# modules/storage_handling/storage_verification_usb.sh
#
# Verifies that the selected USB matches its previously captured fingerprint.
#
# Provides:
#   - storage_verification_usb()
#
# Usage:
#   storage_verification_usb "/dev/sda"
#
# Return values:
#   0 - Device identity verified
#   1 - Verification failed
#
# Dependencies:
#   - lsblk
#   - warn()
#   - msg()
#   - trap_err()
#
# Requires:
#   - SELECTED_STORAGE_USB_SERIAL
#   - SELECTED_STORAGE_USB_WWN
#   - SELECTED_STORAGE_USB_MODEL
#   - SELECTED_STORAGE_USB_SIZE
#
# Constraints:
#   - Verifies USB devices only.
#   - Does not discover or classify devices.
#   - Does not select storage devices.
#   - Does not modify storage devices.
#   - Does not execute destructive commands.
#   - Fails closed when identity cannot be established.
# ==============================================================================

# ==============================================================================
# Centralized Unexpected Command Failure
# ==============================================================================

_storage_verification_usb_command_failure() {

    local exit_code="$1"
    local failing_command="$2"
    local line="$3"
    local caller_line="${BASH_LINENO[0]:-unknown}"

    trap_err "$exit_code" "$failing_command" "$line" "$caller_line"
}

# ==============================================================================
# USB Storage Verification
# ==============================================================================

storage_verification_usb() {

    if (( $# != 1 )); then
        warn "storage_verification_usb requires a device"
        return 1
    fi

    local storage_device="$1"

    local actual_transport
    local actual_serial
    local actual_wwn
    local actual_model
    local actual_size

    local expected_serial="${SELECTED_STORAGE_USB_SERIAL:-}"
    local expected_wwn="${SELECTED_STORAGE_USB_WWN:-}"
    local expected_model="${SELECTED_STORAGE_USB_MODEL:-}"
    local expected_size="${SELECTED_STORAGE_USB_SIZE:-}"

    local command_line
    local command_status

    # --------------------------------------------------------------------------
    # Validate device argument
    # --------------------------------------------------------------------------

    if [[ -z "$storage_device" ]]; then
        warn "No USB storage device supplied for verification"
        return 1
    fi

    # --------------------------------------------------------------------------
    # Validate device
    # --------------------------------------------------------------------------

    if [[ ! -b "$storage_device" ]]; then
        warn "USB storage device is not a block device: $storage_device"
        return 1
    fi

    # --------------------------------------------------------------------------
    # Verify whole disk
    # --------------------------------------------------------------------------

    command_line=$LINENO

    if [[ "$(lsblk -dnro TYPE "$storage_device" 2>/dev/null)" == "disk" ]]; then
        :
    else
        command_status=$?

        _storage_verification_usb_command_failure \
            "$command_status" \
            "lsblk -dnro TYPE $storage_device" \
            "$command_line"

        return 1
    fi

    # --------------------------------------------------------------------------
    # Verify USB transport
    # --------------------------------------------------------------------------

    command_line=$LINENO

    if actual_transport=$(lsblk -dnro TRAN "$storage_device" 2>/dev/null); then
        :
    else
        command_status=$?

        _storage_verification_usb_command_failure \
            "$command_status" \
            "lsblk -dnro TRAN $storage_device" \
            "$command_line"

        return 1
    fi

    if [[ "$actual_transport" != "usb" ]]; then
        warn "Verification target is not a USB device: $storage_device"
        return 1
    fi

    # --------------------------------------------------------------------------
    # Validate expected identity
    # --------------------------------------------------------------------------

    if [[ -z "$expected_serial" && -z "$expected_wwn" ]]; then
        warn "Stored USB fingerprint has no reliable device identifier"
        return 1
    fi

    # --------------------------------------------------------------------------
    # Capture actual device identity
    # --------------------------------------------------------------------------

    command_line=$LINENO

    if actual_serial=$(lsblk -dnro SERIAL "$storage_device" 2>/dev/null); then
        :
    else
        command_status=$?

        _storage_verification_usb_command_failure \
            "$command_status" \
            "lsblk -dnro SERIAL $storage_device" \
            "$command_line"

        return 1
    fi

    command_line=$LINENO

    if actual_wwn=$(lsblk -dnro WWN "$storage_device" 2>/dev/null); then
        :
    else
        command_status=$?

        _storage_verification_usb_command_failure \
            "$command_status" \
            "lsblk -dnro WWN $storage_device" \
            "$command_line"

        return 1
    fi

    command_line=$LINENO

    if actual_model=$(lsblk -dnro MODEL "$storage_device" 2>/dev/null); then
        :
    else
        command_status=$?

        _storage_verification_usb_command_failure \
            "$command_status" \
            "lsblk -dnro MODEL $storage_device" \
            "$command_line"

        return 1
    fi

    command_line=$LINENO

    if actual_size=$(lsblk -b -dnro SIZE "$storage_device" 2>/dev/null); then
        :
    else
        command_status=$?

        _storage_verification_usb_command_failure \
            "$command_status" \
            "lsblk -b -dnro SIZE $storage_device" \
            "$command_line"

        return 1
    fi

    # --------------------------------------------------------------------------
    # Compare strong identifiers
    # --------------------------------------------------------------------------

    if [[ -n "$expected_serial" ]]; then

        if [[ -z "$actual_serial" || "$actual_serial" != "$expected_serial" ]]; then
            warn "USB verification failed: serial number mismatch"
            warn "Expected device identity does not match: $storage_device"
            return 1
        fi

    fi

    if [[ -n "$expected_wwn" ]]; then

        if [[ -z "$actual_wwn" || "$actual_wwn" != "$expected_wwn" ]]; then
            warn "USB verification failed: WWN mismatch"
            warn "Expected device identity does not match: $storage_device"
            return 1
        fi

    fi

    # --------------------------------------------------------------------------
    # Compare consistency fields
    # --------------------------------------------------------------------------

    if [[ -n "$expected_model" && "$actual_model" != "$expected_model" ]]; then
        warn "USB verification failed: model mismatch"
        return 1
    fi

    if [[ -n "$expected_size" && "$actual_size" != "$expected_size" ]]; then
        warn "USB verification failed: size mismatch"
        return 1
    fi

    # --------------------------------------------------------------------------
    # Report success
    # --------------------------------------------------------------------------

    msg "USB storage device identity verified: $storage_device"

    return 0
}
