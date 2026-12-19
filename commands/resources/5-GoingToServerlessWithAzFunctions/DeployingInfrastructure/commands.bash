# 1. Create Resource Group
az group create \
  --name azure-book-lab \
  --location eastus

az storage account create \
  --name booktestfuncstorage \
  --location eastus \
  --resource-group azure-book-lab 

# az functionapp create \
#   --consumption-plan-location eastus \
#   --name book-test-func \
#   --os-type Linux \
#   --resource-group azure-book-lab \
#   --runtime dotnet-isolated \
#   --storage-account booktestfuncstorage \
#   --functions-version 4

# Error: 
# az functionapp create --consumption-plan-location eastus --name book-test-func --os-type Linux -g azure-book-lab --runtime dotnet-isolated --storage-account booktestfuncstorage --functions-version 4
# (ResourceNotFound) Resource not found: subscriptions/00000000-0000-0000-0000-000000000001/providers/Microsoft.Web/geoRegions
# Code: ResourceNotFound
# Message: Resource not found: subscriptions/00000000-0000-0000-0000-000000000001/providers/Microsoft.Web/geoRegions

# Alternative:
curl -X PUT \
  http://localhost:4577/devstoreaccount1-functions/admin/apps/book-test-func \
  -H "Content-Type: application/json" \
  -d '{
    "runtime": "dotnet",
    "linuxFxVersion": "DOTNET-ISOLATED|8.0"
  }'

  #Output: {"name":"book-test-func","runtime":"dotnet","linuxFxVersion":"DOTNET-ISOLATED|8.0","status":"Running","createdAt":"2026-12-19T00:00:44.596165092Z"}

#Verify the function app (infrastructure) was created successfully: 
curl http://localhost:4577/devstoreaccount1-functions/admin/appsctions/admin/apps {"value":[{"name":"book-test-func","runtime":"dotnet","linuxFxVersion":"DOTNET-ISOLATED|8.0","status":"Running","createdAt":"2026-12-19T00:00:44.596165092Z"}]}


#Continue craeting functions locally
# To create a function locally, we need to use the Azure Functions Core Tools. The following command will create a new function app in the current directory

# Initialize a new Azure Functions project with the .NET isolated worker runtime and target framework .NET 8.0
func init --worker-runtime dotnet-isolated --target-framework net8.0

# Create a new HTTP trigger function named "HttpTriggerFunction" with anonymous authentication level
func new --name HttpTriggerFunction --template "HTTP trigger" --authlevel "anonymous"

