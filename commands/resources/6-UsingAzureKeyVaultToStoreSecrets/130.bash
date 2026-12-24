alandev@alandev:~$ azlocal
Starting existing Floci Azure container...
Floci Azure is ready (http://localhost:4577)
Trusted the Floci Azure certificate (/home/alandev/.floci/az/floci-az/floci-az-ca.pem)
Updated cloud floci-az at https://localhost:4577
Logged in as 00000000-0000-0000-0000-000000000003 in tenant 00000000-0000-0000-0000-000000000002 (/home/alandev/.floci/az/floci-az/azure-config)

Connect with:
  eval $(floci az env)
  az group list

Connected to Floci Azure (local emulator).
Azure config: /home/alandev/.floci/az/floci-az/azure-config
Cloud: floci-az
Try: az group list -o table
alandev@alandev:~$ eval $(floci az env)
  az group list
[]
alandev@alandev:~$ az group create -n test-group -l eastus
{
  "id": "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/test-group",
  "location": "eastus",
  "managedBy": null,
  "name": "test-group",
  "properties": {
    "provisioningState": "Succeeded"
  },
  "tags": null,
  "type": "Microsoft.Resources/resourceGroups"
}
alandev@alandev:~$ az appservice plan create -n test-appservice-plan -g test-group --is-linux --sku Free
Creating App Service Plan 'test-appservice-plan' (Linux, SKU: FREE).
{
  "id": "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/test-group/providers/Microsoft.Web/serverFarms/test-appservice-plan",
  "kind": "linux",
  "location": "eastus",
  "maximumElasticWorkerCount": 1,
  "name": "test-appservice-plan",
  "numberOfSites": 0,
  "perSiteScaling": false,
  "provisioningState": "Succeeded",
  "reserved": true,
  "resourceGroup": "test-group",
  "sku": {
    "capacity": 1,
    "name": "F1",
    "tier": "FREE"
  },
  "status": "Ready",
  "type": "Microsoft.Web/serverFarms",
  "zoneRedundant": false
}


#Create the bypass to use the azure webapp:
alandev@alandev:~$ az rest \
  --method PUT \
  --url "https://localhost:4577/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/test-group/providers/Microsoft.Web/sites/test-webapp?api-version=2025-05-01" \
  --headers "Content-Type=application/json" \
  --body '{
    "location": "eastus",
    "kind": "app,linux",
    "properties": {
      "serverFarmId": "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/test-group/providers/Microsoft.Web/serverfarms/test-appservice-plan",
      "siteConfig": {
        "linuxFxVersion": "DOTNET|8.0"
      }
    }
  }'
{
  "id": "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/test-group/providers/Microsoft.Web/sites/test-webapp",
  "kind": "app,linux",
  "location": "eastus",
  "name": "test-webapp",
  "properties": {
    "defaultHostName": "test-webapp.azurewebsites.net",
    "enabled": true,
    "serverFarmId": "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/test-group/providers/Microsoft.Web/serverfarms/test-appservice-plan",
    "siteConfig": {
      "linuxFxVersion": "DOTNET|8.0"
    },
    "state": "Running"
  },
  "type": "Microsoft.Web/sites"
}


#Verify the creation 
az webapp list -g test-group -o table
Name         Location    State    DefaultHostName                AppServicePlan
-----------  ----------  -------  -----------------------------  --------------------
test-webapp  eastus      Running  test-webapp.azurewebsites.net  test-appservice-plan



az resource list -g test-group -o table
az webapp config show -g test-group -n test-webapp \
  --query linuxFxVersion -o tsv


  curl -i -H 'Host: test-webapp.azurewebsites.net' http://localhost:4577/