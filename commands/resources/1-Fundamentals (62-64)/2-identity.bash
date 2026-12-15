
# Azure web app information:
{
  "id": "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/azure-book-lab/providers/Microsoft.Web/sites/book-test-api", # <managed-identity-resource-id>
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

# Create a user-assigned managed identity for the web app
az identity create -n azure-book-identity -g azure-book-lab
{
  "clientId": "0c5b4dda-0dcf-402a-91cc-da83842a3e3c",
  "id": "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/azure-book-lab/providers/Microsoft.ManagedIdentity/userAssignedIdentities/azure-book-identity", # <managed-identity-resource-id>
  "location": "eastus",
  "name": "azure-book-identity",
  "principalId": "61d31245-f091-4fb5-b571-a9db12c48768",
  "resourceGroup": "azure-book-lab",
  "tags": {},
  "tenantId": "00000000-0000-0000-0000-000000000002",
  "type": "Microsoft.ManagedIdentity/userAssignedIdentities"
}

# Create a system-assigned managed identity for the web app and assign the user-assigned identity to it
az webapp identity assign -n book-test-api -g azure-book-lab --identities [system]  /subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/azure-book-lab/providers/Microsoft.ManagedIdentity/userAssignedIdentities/azure-book-identity
{
  "principalId": "d0e8676d-5cac-4707-bc0c-491e69e62245", #<system-assigned-principal-id> or <managed-identity-object-id>
  "tenantId": "00000000-0000-0000-0000-000000000002", #<tenant-id>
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

# Verify the user-assigned identity
az identity show \
  -n azure-book-identity \
  -g azure-book-lab \
  --query "{clientId:clientId,principalId:principalId}" \
  -o json
{
  "clientId": "0c5b4dda-0dcf-402a-91cc-da83842a3e3c",
  "principalId": "61d31245-f091-4fb5-b571-a9db12c48768"
}


# User-assigned identity (azure-book-identity) has principalId 61d31245-f091-4fb5-b571-a9db12c48768
az role assignment create \
  --assignee-object-id 61d31245-f091-4fb5-b571-a9db12c48768 \
  --assignee-principal-type ServicePrincipal \
  --role "Reader" \
  --scope /subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/azure-book-lab
{
  "condition": null,
  "conditionVersion": null,
  "createdBy": "ba584060-c8f2-3b59-8ce3-f17766ba76d3",
  "createdOn": "2026-12-09T08:13:49.934767+00:00",
  "delegatedManagedIdentityResourceId": null,
  "description": null,
  "id": "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/azure-book-lab/providers/Microsoft.Authorization/roleAssignments/37312699-0a0f-4fd7-a42d-03089f91fcfb",
  "name": "37312699-0a0f-4fd7-a42d-03089f91fcfb",
  "principalId": "61d31245-f091-4fb5-b571-a9db12c48768",
  "principalType": "ServicePrincipal",
  "resourceGroup": "azure-book-lab",
  "roleDefinitionId": "/subscriptions/00000000-0000-0000-0000-000000000001/providers/Microsoft.Authorization/roleDefinitions/acdd72a7-3385-48ef-bd42-f606fba81ae7",
  "scope": "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/azure-book-lab",
  "systemData": null,
  "type": "Microsoft.Authorization/roleAssignments",
  "updatedBy": "ba584060-c8f2-3b59-8ce3-f17766ba76d3",
  "updatedOn": "2026-12-09T08:13:49.934767+00:00"
}


# System-assigned identity (book-test-api) has principalId d0e8676d-5cac-4707-bc0c-491e69e62245
az role assignment create \
  --assignee-object-id d0e8676d-5cac-4707-bc0c-491e69e62245 \
  --assignee-principal-type ServicePrincipal \
  --role "Reader" \
  --scope /subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/azure-book-lab
{
  "condition": null,
  "conditionVersion": null,
  "createdBy": "ba584060-c8f2-3b59-8ce3-f17766ba76d3",
  "createdOn": "2026-12-09T08:13:50.335580+00:00",
  "delegatedManagedIdentityResourceId": null,
  "description": null,
  "id": "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/azure-book-lab/providers/Microsoft.Authorization/roleAssignments/e4cc537d-e3fe-44cc-bbcf-16637dc247b8",
  "name": "e4cc537d-e3fe-44cc-bbcf-16637dc247b8",
  "principalId": "d0e8676d-5cac-4707-bc0c-491e69e62245",
  "principalType": "ServicePrincipal",
  "resourceGroup": "azure-book-lab",
  "roleDefinitionId": "/subscriptions/00000000-0000-0000-0000-000000000001/providers/Microsoft.Authorization/roleDefinitions/acdd72a7-3385-48ef-bd42-f606fba81ae7",
  "scope": "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/azure-book-lab",
  "systemData": null,
  "type": "Microsoft.Authorization/roleAssignments",
  "updatedBy": "ba584060-c8f2-3b59-8ce3-f17766ba76d3",
  "updatedOn": "2026-12-09T08:13:50.335580+00:00"
}


az role assignment list \
  --scope /subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/azure-book-lab \
  --query "[].{principalId:principalId,role:roleDefinitionName,name:name}" \
  -o table

  PrincipalId                           Role    Name
------------------------------------  ------  ------------------------------------
00000000-0000-0000-0000-000000000010  Reader  e328e900-8e66-4af6-9e7f-e4224c9f06b1
61d31245-f091-4fb5-b571-a9db12c48768  Reader  37312699-0a0f-4fd7-a42d-03089f91fcfb
d0e8676d-5cac-4707-bc0c-491e69e62245  Reader  e4cc537d-e3fe-44cc-bbcf-16637dc247b8
