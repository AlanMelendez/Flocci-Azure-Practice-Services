# First -> Create Azure Key Vault (only if it doesn't already exist)
az keyvault create \
  --name azure-book-kv \
  --resource-group azure-book-lab \
  --location eastus \

{
  "id": "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/azure-book-lab/providers/Microsoft.KeyVault/vaults/azure-book-kv", # <keyvault-resource-id>
  "location": "eastus",
  "name": "azure-book-kv",
  "properties": {
    "accessPolicies": [],
    "createMode": null,
    "enablePurgeProtection": null,
    "enableRbacAuthorization": true,
    "enableSoftDelete": true,
    "enabledForDeployment": null,
    "enabledForDiskEncryption": null,
    "enabledForTemplateDeployment": null,
    "hsmPoolResourceId": null,
    "networkAcls": {
      "bypass": "AzureServices",
      "defaultAction": "Allow",
      "ipRules": null,
      "virtualNetworkRules": null
    },
    "privateEndpointConnections": null,
    "provisioningState": "Succeeded",
    "publicNetworkAccess": null,
    "sku": {
      "family": "A",
      "name": "standard"
    },
    "softDeleteRetentionInDays": 90,
    "tenantId": "00000000-0000-0000-0000-000000000002",
    "vaultUri": "https://azure-book-kv.vault.azure.net/"
  },
  "resourceGroup": "azure-book-lab",
  "systemData": null,
  "tags": null,
  "type": "Microsoft.KeyVault/vaults"
}