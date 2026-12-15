az appservice plan show \
  --name book-plan \
  --resource-group azure-book-lab \
  --query id \
  -o tsv
/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/azure-book-lab/providers/Microsoft.Web/serverFarms/book-plan


nano webapp.json

{
  "location": "eastus",
  "kind": "app,linux",
  "properties": {
    "serverFarmId": "book-plan",
    "siteConfig": {
      "linuxFxVersion": "DOTNETCORE|8.0"
    }
  }
}

az rest   --method PUT   --url "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/azure-book-lab/providers/Microsoft.Web/sites/book-test-api?api-version=2024-11-01"   --headers "Content-Type=application/json"   --body @webapp.json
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
