export RG="azure-book-lab"
export REGION="eastus"
export STORAGE="alanbookstorage"
export APP="alan-book-function"
export IDENTITY="github-identity"
export BUDGET="book-budget"
export SUB_ID=$(az account show --query id -o tsv)


#Create the resource group
az group create \
    --name "$RG" \
    --location "$REGION"

# Check if the storage account already exists
az storage account check-name \
    --name "$STORAGE" \
    --output table

# If we have a error, verify if the provider are alread registered
az provider show \
  --namespace Microsoft.Storage \
  --query registrationState \
  --output tsv
NotRegistered

# Run the following command if the output of the previous command is NotRegistered
az provider register \
  --namespace Microsoft.Storage \
  --wait

#Check again if the name is available.


#If returns true, create the storage account.
az group show \
  --name "$RG" \
  --output table




## Create the budget
export EMAIL="your-email@example.com"
export AMOUNT=1
export START_DATE=$(date -u +%Y-%m-01)

# Define the budget endpoint.
export SCOPE="/subscriptions/$SUB_ID/resourceGroups/$RG"

export BUDGET_URL="https://management.azure.com$SCOPE/providers/Microsoft.Consumption/budgets/$BUDGET?api-version=2024-08-01"

#Create the budget:
az rest \
  --method PUT \
  --url "$BUDGET_URL" \
  --body "{
    \"properties\": {
      \"category\": \"Cost\",
      \"amount\": $AMOUNT,
      \"timeGrain\": \"Monthly\",
      \"timePeriod\": {
        \"startDate\": \"${START_DATE}T00:00:00Z\"
      },
      \"notifications\": {
        \"CostAlert\": {
          \"enabled\": true,
          \"operator\": \"GreaterThan\",
          \"threshold\": 50,
          \"thresholdType\": \"Actual\",
          \"contactEmails\": [\"$EMAIL\"]
        }
      }
    }
  }" \
  --output none



#Verify the budget was created successfully:
az rest \
  --method GET \
  --url "$BUDGET_URL" \
  --query "properties.{Amount:amount,Period:timeGrain,Alert:notifications.CostAlert.enabled}" \
  --output table

#Expected results:
Amount    Period
--------  --------
1.0       Monthly



#Now, let's create the storage account.

az storage account create \
  --name "$STORAGE" \
  --resource-group "$RG" \
  --location "$REGION" \
  --subscription "$SUB_ID" \
  --sku Standard_LRS \
  --kind StorageV2 \
  --https-only true \
  --min-tls-version TLS1_2 \
  --allow-blob-public-access false \
  --output table


#Verify the deployment:
az storage account show \
  --name "$STORAGE" \
  --resource-group "$RG" \
  --subscription "$SUB_ID" \
  --query "{
    Name:name,
    Status:provisioningState,
    SKU:sku.name,
    Region:location
  }" \
  --output table

  #Output
  Name             Status     SKU           Region
---------------  ---------  ------------  --------
alanbookstorage  Succeeded  Standard_LRS  eastus




#Set .NET VERSION variable
export DOTNET_VERSION="8.0"

#Verify azure runtime availability for .NET 8.0
az functionapp list-flexconsumption-runtimes \
  --location "$REGION" \
  --runtime dotnet-isolated \
  --output table


# Create the function app with the consumption plan and .NET 8.0 runtime
az functionapp create \
    --name "$APP" \
    --resource-group "$RG" \
    --subscription "$SUB_ID" \
    --storage-account "$STORAGE" \
  --flexconsumption-location "$REGION" \
    --runtime dotnet-isolated \
    --runtime-version "$DOTNET_VERSION" \
    --instance-memory 512 \
    --disable-app-insights true \
    --functions-version 4 \
    --output table



## Create a MANAGED IDENTITY for the function app
az identity create \
    --name "$IDENTITY" \
    --resource-group "$RG" \
    --location "$REGION" \
    --subscription "$SUB_ID" \
    --output table

# Save its identifiers:
export CLIENT_ID=$(az identity show \
  -g "$RG" -n "$IDENTITY" \
  --query clientId -o tsv)

export PRINCIPAL_ID=$(az identity show \
  -g "$RG" -n "$IDENTITY" \
  --query principalId -o tsv)

export TENANT_ID=$(az account show \
  --query tenantId -o tsv)


#Verify the identity
az identity show \
    --name "$IDENTITY" \
    --resource-group "$RG" \
    --query "{Name:name, Location:location}" \
    --output table

    #output
    Name             Location
---------------  ----------
github-identity  eastus

# Next, we'll configure Azure RBAC using the principle of least privilege, granting GitHub permission to deploy exclusively to your Function App.
# Role Based Access Control 
Component	Description	                    Our configuration
Principal	Who receives permissions	    github-identity
Role	    What permissions are granted	Website Contributor
Scope	    Where permissions apply	        alan-book-function


#Get the function APP Resource ID
export APP_ID=$(az functionapp show \
  --name "$APP" \
  --resource-group "$RG" \
  --subscription "$SUB_ID" \
  --query id \
  --output tsv)


az role assignment create \
    --assignee-object-id "$PRINCIPAL_ID" \
    --assignee-principal-type ServicePrincipal \
    --role "Website Contributor" \
    --scope "$APP_ID" \
    --subscription "$SUB_ID" \
    --output table

#Verify the assignment
az role assignment list \
  --scope "$APP_ID" \
  --subscription "$SUB_ID" \
  --query "[?principalId=='$PRINCIPAL_ID'].{
    Role:roleDefinitionName,
    Type:principalType
  }" \
  --output table


  # Configure OIDC Federation (OpenID Connect)
  #Navigate to your local GitHub repository.

  gh auth status

  alandev@alandev:~/A_APPS_DOCKER/Flocci-AZ/commands/resources/5-GoingToServerlessWithAzFunctions/DeployingInfrastructure$ gh auth status
github.com
  ✓ Logged in to github.com as AlanMelendez (/home/alandev/.config/gh/hosts.yml)
  ✓ Git operations for github.com configured to use https protocol.
  ✓ Token: *******************


#If GitHub CLI is installed and authenticated, execute:
  gh api 'repos/{owner}/{repo}' \
  --jq '{
    Owner: .owner.login,
    OwnerID: .owner.id,
    Repository: .name,
    RepositoryID: .id,
    Branch: .default_branch,
    Created: .created_at
  }'

  {"Branch":"main","Created":"2026-12-19T01:18:59Z","Owner":"AlanMelendez","OwnerID": *****,"Repository":"afd-ch-05","RepositoryID":*******}


#Define the variables:
export OWNER=$(gh api 'repos/{owner}/{repo}' --jq '.owner.login')

export OWNER_ID=$(gh api 'repos/{owner}/{repo}' --jq '.owner.id')

export REPO=$(gh api 'repos/{owner}/{repo}' --jq '.name')

export REPO_ID=$(gh api 'repos/{owner}/{repo}' --jq '.id')

export BRANCH=$(gh api 'repos/{owner}/{repo}' --jq '.default_branch')


#Configure de OIDC parameters:
export ISSUER="https://token.actions.githubusercontent.com"

export AUDIENCE="api://AzureADTokenExchange"

export CREDENTIAL="github-federation"


#Assuming your repository was recently created and uses GitHub's default immutable subject format:

export SUBJECT="repo:${OWNER}@${OWNER_ID}/${REPO}@${REPO_ID}:ref:refs/heads/${BRANCH}"

# Next, we'll create the federated credential
alandev@alandev:~/A_APPS_DOCKER/Flocci-AZ/commands/resources/5-GoingToServerlessWithAzFunctions/DeployingInfrastructure$ 
```bash
az identity federated-credential create \
  --name "$CREDENTIAL" \
  --identity-name "$IDENTITY" \
  --resource-group "$RG" \
  --subscription "$SUB_ID" \
  --issuer "$ISSUER" \
  --subject "$SUBJECT" \
  --audiences "$AUDIENCE" \
  --output table
```
```text
Issuer                                       Name               ResourceGroup    Subject
-------------------------------------------  -----------------  ---------------  -------------------------------------------------------------------
https://token.actions.githubusercontent.com  github-federation  azure-book-lab   repo:AlanMelendez@73464077/afd-ch-05@1502733689:ref:refs/heads/main
```

#Verify the configuration:
```bash
az identity federated-credential list \
  --identity-name "$IDENTITY" \
  --resource-group "$RG" \
  --subscription "$SUB_ID" \
  --query "[].{
    Name:name,
    Issuer:issuer,
    Subject:subject
  }" \
  --output table

```

## Configure GitHub Actions variables

It put the following variables into your GitHub repository that will be used in the workflow to deploy your Azure Function App.

```bash

gh variable set AZURE_CLIENT_ID --body "$CLIENT_ID"

gh variable set AZURE_TENANT_ID --body "$TENANT_ID"

gh variable set AZURE_SUBSCRIPTION_ID --body "$SUB_ID"

gh variable set AZURE_FUNCTIONAPP_NAME --body "$APP"

gh variable set DOTNET_VERSION --body "${DOTNET_VERSION}.x"

```



# Now create the workflow directory (You need to be placed into the repository root)
mkdir -p .github/workflows
nano .github/workflows/deploy.yml

```yaml

name: Deploy Azure Function

on:
  push:
    branches:
      - main

  workflow_dispatch:

permissions:
  contents: read
  id-token: write

env:
  PROJECT: DeployingInfrastructure.csproj
  DOTNET_VERSION: ${{ vars.DOTNET_VERSION }}
  APP_NAME: ${{ vars.AZURE_FUNCTIONAPP_NAME }}

jobs:
  build-and-deploy:
    runs-on: ubuntu-latest
    timeout-minutes: 10

    steps:
      - name: Checkout repository
        uses: actions/checkout@v6

      - name: Setup .NET SDK
        uses: actions/setup-dotnet@v5
        with:
          dotnet-version: ${{ env.DOTNET_VERSION }}

      - name: Restore dependencies
        run: dotnet restore "$PROJECT"

      - name: Build application
        run: |
          dotnet build "$PROJECT" \
            --configuration Release \
            --no-restore

      - name: Publish application
        run: |
          dotnet publish "$PROJECT" \
            --configuration Release \
            --no-build \
            --output "$RUNNER_TEMP/publish"

      - name: Authenticate with Azure
        uses: azure/login@v3
        with:
          client-id: ${{ vars.AZURE_CLIENT_ID }}
          tenant-id: ${{ vars.AZURE_TENANT_ID }}
          subscription-id: ${{ vars.AZURE_SUBSCRIPTION_ID }}

      - name: Deploy Azure Function
        uses: Azure/functions-action@v1
        with:
          app-name: ${{ env.APP_NAME }}
          package: ${{ runner.temp }}/publish

```

## Verify sensitive files are excluded
git ls-files | grep -E 'local.settings.json|\.env$'

## Monitor the pipeline execution in GitHub Actions. If the workflow completes successfully, your Azure Function App will be deployed and ready to use.
```bash
gh run list --limit 3

gh run watch

```

```bash

efreshing run status every 3 seconds. Press Ctrl+C to quit.

* main Deploy Azure Function · 50435558779
Triggered via push less than a minute ago

JOBS
* build-and-deploy (ID 155619201464)
  ✓ Set up job
  ✓ Checkout repository
  ✓ Setup .NET SDK
  * Restore dependencies
  * Build application
  * Publish application
  * Authenticate with Azure
  * Deploy Azure Function
  * Post Setup .NET SDK
  * Post Checkout repository

```



alandev@alandev:~/A_APPS_DOCKER/Flocci-AZ/commands/resources/5-GoingToServerlessWithAzFunctions/DeployingInfrastructure$ gh run list --limit 3
STATUS  TITLE                                         WORKFLOW               BRANCH  EVENT  ID           ELAPSED  AGE                   
*       ci: configure Azure Functions deployment ...  Deploy Azure Function  main    push   50435558779  23s      less than a minute ago
alandev@alandev:~/A_APPS_DOCKER/Flocci-AZ/commands/resources/5-GoingToServerlessWithAzFunctions/DeployingInfrastructure$ 

```bash
gh run watch
? Select a workflow run * ci: configure Azure Functions deployment with OIDC, Deploy Azure Function [main] 32s ago
✓ main Deploy Azure Function · 50435558779
Triggered via push about 1 minute ago

JOBS
✓ build-and-deploy in 1m31s (ID 155619201464)
  ✓ Set up job
  ✓ Checkout repository
  ✓ Setup .NET SDK
  ✓ Restore dependencies
  ✓ Build application
  ✓ Publish application
  ✓ Authenticate with Azure
  ✓ Deploy Azure Function
  ✓ Post Authenticate with Azure
  ✓ Post Setup .NET SDK
  ✓ Post Checkout repository
  ✓ Complete job

ANNOTATIONS
! Converting null literal or possible null value to non-nullable type.
build-and-deploy: HttpTriggerFunction.cs#32

! Converting null literal or possible null value to non-nullable type.
build-and-deploy: HttpTriggerFunction.cs#31

! Converting null literal or possible null value to non-nullable type.
build-and-deploy: HttpTriggerFunction.cs#25

! Converting null literal or possible null value to non-nullable type.
build-and-deploy: HttpTriggerFunction.cs#32

! Converting null literal or possible null value to non-nullable type.
build-and-deploy: HttpTriggerFunction.cs#31

! Converting null literal or possible null value to non-nullable type.
build-and-deploy: HttpTriggerFunction.cs#25


✓ Run Deploy Azure Function (50435558779) completed with 'success'
```


## Test the deployment function:

1. List deployed functions
2. Check the application status
3. Review yout implementation code

```bash

az functionapp function list \
  --name "$APP" \
  --resource-group "$RG" \
  --query "[].{
    Name:name,
    URL:invokeUrlTemplate
  }" \
  --output table


az functionapp show \
  --name "$APP" \
  --resource-group "$RG" \
  --query "{
    Status:state,
    Host:defaultHostName,
    HTTPS:httpsOnly
  }" \
  --output table


cat -n HttpTriggerFunction.cs

```


## Test the endpoint

```bash
export URL="https://alan-book-function.azurewebsites.net/api/httptriggerfunction"

curl -i "$URL?name=Alan"

```

#### Expected output:

```bash
HTTP/1.1 200 OK
Content-Type: text/plain; charset=utf-8
Date: Sat, 19 Dec 2026 03:12:23 GMT
Server: Kestrel
Transfer-Encoding: chunked

Hello, Alan. This HTTP triggered function executed successfully.
```

### Post request

```bash

curl -i -X POST "$URL" \
  -H "Content-Type: application/json" \
  -d '{"name":"Alan"}'
```