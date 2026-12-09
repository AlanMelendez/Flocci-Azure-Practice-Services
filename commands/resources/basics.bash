#!/usr/bin/env bash
set -euo pipefail

# Configure this script to use Floci
eval "$(floci az env)"

# Verify the active cloud
CLOUD=$(az cloud show --query name -o tsv)

if [[ "$CLOUD" != "floci-az" ]]; then
    echo "ERROR: Expected Floci, but connected to $CLOUD"
    exit 1
fi

echo "Connected to Floci Azure."
echo "Azure config: $AZURE_CONFIG_DIR"


# 1. Create Resource Group
az group create \
  --name azure-book-lab \
  --location eastus

# 2. Create App Service Plan
az appservice plan create \
  --name book-plan \
  --resource-group azure-book-lab \
  --sku F1 \
  --location eastus

# 3. Create Azure Web App
az webapp create \
  --name book-test-api \
  --resource-group azure-book-lab \
  --plan book-plan