#!/usr/bin/env bash

# Start and configure Floci Azure using Docker Compose.
# Usage: azlocal

_floci_az_dev() {
    local tool env_exports active_cloud version
    local project_dir="$HOME/A_APPS_DOCKER/Flocci-AZ"

    export FLOCI_AZ_CONTAINER="azure-local"

    # Check dependencies
    for tool in floci docker az curl jq; do
        if ! command -v "$tool" >/dev/null 2>&1; then
            printf 'Error: %s is not installed.\n' "$tool" >&2
            return 1
        fi
    done

    # Check Docker
    if ! docker info >/dev/null 2>&1; then
        echo "Error: Docker is unavailable."
        return 1
    fi

    # Start Docker Compose
    echo "Starting Floci Azure through Docker Compose..."

    docker compose \
        --project-directory "$project_dir" \
        -f "$project_dir/docker-compose.yml" \
        up -d floci-az || return 1

    # Wait for emulator
    echo "Waiting for Floci Azure..."

    floci az wait --timeout 45s || {
        echo "Error: Floci Azure is not ready."
        docker logs azure-local --tail 20
        return 1
    }

    # Retrieve emulator version
    version="$(curl -fsS http://localhost:4577/_floci/health \
        | jq -er '.version')" || return 1

    echo "Floci Azure version: $version"

    # Configure certificate and Azure CLI
    floci az setup || return 1

    # Load environment variables
    env_exports="$(floci az env)" || return 1
    eval "$env_exports" || return 1

    # Validate active cloud
    active_cloud="$(az cloud show \
        --query name -o tsv)" || return 1

    if [[ "$active_cloud" != "$FLOCI_AZ_CONTAINER" ]]; then
        echo "Error: Unexpected Azure cloud: $active_cloud"
        return 1
    fi

    # Verify local ARM endpoint
    local endpoint

    endpoint="$(az cloud show \
        --query endpoints.resourceManager -o tsv)" || return 1

    case "$endpoint" in
        https://localhost:4577|https://localhost:4577/|\
        http://localhost:4577|http://localhost:4577/|\
        https://127.0.0.1:4577|https://127.0.0.1:4577/|\
        http://127.0.0.1:4577|http://127.0.0.1:4577/)
            ;;
        *)
            echo "Error: Unexpected ARM endpoint: $endpoint"
            return 1
            ;;
    esac

    echo
    echo "Connected to Floci Azure."
    echo "Container: $FLOCI_AZ_CONTAINER"
    echo "Version: $version"
    echo "Cloud: $active_cloud"
    echo "Endpoint: $endpoint"
    echo "Azure config: ${AZURE_CONFIG_DIR:-<unset>}"
    echo
    echo "Try: az group list -o table"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    echo "Please source this script using azlocal."
    exit 1
fi

_floci_az_dev
_floci_az_result=$?
unset -f _floci_az_dev
return "$_floci_az_result"