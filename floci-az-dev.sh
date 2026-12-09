#!/usr/bin/env bash
# Start/reconnect to the local Floci Azure emulator in the CURRENT Bash shell.
# Usage: source ~/scripts/floci-az-dev.sh
# Do not execute with bash or ./...: shell environment changes require sourcing.



#====================================
# STEPS TO CRAEATE A PERMANENT COMMAND
#echo "alias azlocal='source ~/A_APPS_DOCKER/Flocci-AZ/floci-az-dev.sh'" >> ~/.bashrc
#source ~/.bashrc


_floci_az_dev() {
    local tool state env_exports active_cloud

    for tool in floci docker az; do
        if ! command -v "$tool" >/dev/null 2>&1; then
            printf 'Error: %s is not installed or not in PATH.\n' "$tool" >&2
            return 1
        fi
    done

    if ! docker info >/dev/null 2>&1; then
        printf 'Error: Cannot access Docker. Start Docker and check your permissions.\n' >&2
        return 1
    fi

    # Do not restart a running container or replace one containing local data.
    state="$(docker inspect --format '{{.State.Status}}' floci-az 2>/dev/null || true)"
    case "$state" in
        running)
            printf 'Floci Azure container already running.\n'
            ;;
        created|exited)
            printf 'Starting existing Floci Azure container...\n'
            docker start floci-az >/dev/null || return 1
            ;;
        '')
            # New installations persist emulator data across container recreation.
            local data_dir="$HOME/.local/share/floci-az"
            mkdir -p "$data_dir" || return 1
            printf 'Creating Floci Azure emulator (persistent data: %s)...\n' "$data_dir"
            floci az start --persist "$data_dir" || return 1
            ;;
        *)
            printf 'Error: Unexpected container state: %s\n' "$state" >&2
            return 1
            ;;
    esac

    floci az wait --timeout 45s || {
        printf 'Error: Floci Azure is not ready. Check: floci az logs\n' >&2
        return 1
    }

    # Idempotent; refreshes the emulator certificate, isolated cloud, and login.
    floci az setup || return 1

    # Capture output before evaluating it, so errors cannot silently fall through.
    env_exports="$(floci az env)" || return 1
    eval "$env_exports" || return 1

    active_cloud="$(az cloud show --query name -o tsv 2>/dev/null)" || return 1
    if [[ "$active_cloud" != 'floci-az' ]]; then
        printf 'Error: Expected floci-az; active cloud is %s.\n' "$active_cloud" >&2
        return 1
    fi

    printf '\nConnected to Floci Azure (local emulator).\n'
    printf 'Azure config: %s\n' "${AZURE_CONFIG_DIR:-<unset>}"
    printf 'Cloud: %s\n' "$active_cloud"
    printf 'Try: az group list -o table\n'
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    printf 'Please source this script instead: source %q\n' "$0" >&2
    exit 1
fi

_floci_az_dev
_floci_az_result=$?
unset -f _floci_az_dev
return "$_floci_az_result"
