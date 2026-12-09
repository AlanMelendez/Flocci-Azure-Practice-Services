az identity create -n azure-book-identity -g azure-book-lab
{
  "clientId": "0c5b4dda-0dcf-402a-91cc-da83842a3e3c",
  "id": "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/azure-book-lab/providers/Microsoft.ManagedIdentity/userAssignedIdentities/azure-book-identity", #Resource ID of the identity
  "location": "eastus",
  "name": "azure-book-identity",
  "principalId": "61d31245-f091-4fb5-b571-a9db12c48768",
  "resourceGroup": "azure-book-lab",
  "tags": {},
  "tenantId": "00000000-0000-0000-0000-000000000002",
  "type": "Microsoft.ManagedIdentity/userAssignedIdentities"
}
# Azure web app information:
{
  "id": "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/azure-book-lab/providers/Microsoft.Web/sites/book-test-api",
  "kind": "app,linux",
  "location": "eastus",
  "name": "book-test-api",
  "properties": {
    "defaultHostName": "book-test-api.azurewebsites.net",
    "enabled": true,
    "serverFarmId": "book-plan",
    "siteConfig": {
      "linuxFxVersion": "DOTNET|8.0"
    },
    "state": "Running"
  },
  "type": "Microsoft.Web/sites"
}

# Asign the identity to the web app
az webapp identity assign -n book-test-api -g azure-book-lab --identities [system]  /subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/azure-book-lab/providers/Microsoft.ManagedIdentity/userAssignedIdentities/azure-book-identity

{
  "principalId": "d0e8676d-5cac-4707-bc0c-491e69e62245",
  "tenantId": "00000000-0000-0000-0000-000000000002",
  "type": "SystemAssigned, UserAssigned",
  "userAssignedIdentities": {
    "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/azure-book-lab/providers/Microsoft.ManagedIdentity/userAssignedIdentities/azure-book-identity": {
      "clientId": null,
      "principalId": null
    }
  }
}

# Verify the identity assignment
az webapp identity show \
  -n book-test-api \
  -g azure-book-lab
{
  "principalId": "d0e8676d-5cac-4707-bc0c-491e69e62245",
  "tenantId": "00000000-0000-0000-0000-000000000002",
  "type": "SystemAssigned, UserAssigned",
  "userAssignedIdentities": {
    "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/azure-book-lab/providers/Microsoft.ManagedIdentity/userAssignedIdentities/azure-book-identity": {
      "clientId": null,
      "principalId": null
    }
  }
}

# Verify the identity details

az identity show \
  -n azure-book-identity \
  -g azure-book-lab \
  --query "{clientId:clientId,principalId:principalId}" \
  -o json
{
  "clientId": "0c5b4dda-0dcf-402a-91cc-da83842a3e3c",
  "principalId": "61d31245-f091-4fb5-b571-a9db12c48768"
}


