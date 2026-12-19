# Deploy a .NET Azure Function with GitHub Actions


This lab deploys an HTTP trigger to Azure Functions on the Flex Consumption plan. GitHub Actions signs in through OpenID Connect (OIDC) using a user-assigned managed identity.

| Lab setting | Value |
| --- | --- |
| Repository | [AlanMelendez/afd-ch-05](https://github.com/AlanMelendez/afd-ch-05) |
| Branch | `main` |
| Project | `DeployingInfrastructure.csproj` |
| Runtime | .NET 8 isolated · Azure Functions v4 |
| Region | `eastus` |

[Infrastructure](#1-configure-the-lab) · [Identity and access](#5-create-the-deployment-identity) · [Workflow](#8-configure-github-actions) · [HTTP tests](#10-test-the-http-trigger) · [Cleanup](#11-clean-up-azure-resources)

## 1. Configure the lab

Use the same Bash session throughout the lab. Sign in to Azure CLI and GitHub CLI, then open the repository root. Confirm that Azure CLI is using the intended subscription. Replace the example app and storage names if they are already taken.

```bash
export RG="azure-book-lab"
export REGION="eastus"
export STORAGE="alanbookstorage"
export APP="alan-book-function"
export IDENTITY="github-identity"
export BUDGET="book-budget"
export SUB_ID=$(az account show --query id -o tsv)
```

## 2. Create the resource group

Create the group and verify its location.

```bash
az group create \
  --name "$RG" \
  --location "$REGION"
```

```bash
az group show \
  --name "$RG" \
  --output table
```

### Check storage account name availability

Look for `NameAvailable` set to `True`. If the name is taken, change `STORAGE` and repeat the check.

```bash
az storage account check-name \
  --name "$STORAGE" \
  --output table
```

### Troubleshoot provider registration

If the check fails, inspect the storage provider’s registration status.

```bash
az provider show \
  --namespace Microsoft.Storage \
  --query registrationState \
  --output tsv
```

If the result is `NotRegistered`, register the provider and repeat the name check.

```bash
az provider register \
  --namespace Microsoft.Storage \
  --wait
```

## 3. Set a monthly budget

Replace the email placeholder. The budget covers this resource group and sends an alert when actual costs exceed 50% of one billing currency unit.

> **Cost reminder** — A budget alert does not stop spending. Delete the lab resources when you finish.

```bash
export EMAIL="your-email@example.com"
export AMOUNT=1
export START_DATE=$(date -u +%Y-%m-01)
```

```bash
export SCOPE="/subscriptions/$SUB_ID/resourceGroups/$RG"

export BUDGET_URL="https://management.azure.com$SCOPE/providers/Microsoft.Consumption/budgets/$BUDGET?api-version=2024-08-01"
```

### Create the budget

```bash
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
```

### Verify the alert

```bash
az rest \
  --method GET \
  --url "$BUDGET_URL" \
  --query "properties.{Amount:amount,Period:timeGrain,Alert:notifications.CostAlert.enabled}" \
  --output table
```

Check for a monthly amount of `1` and an enabled alert.

## 4. Provision storage and the Function App

### Create a storage account

```bash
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
```

Verify the provisioning status.

```bash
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
```

| Name | Status | SKU | Region |
| --- | --- | --- | --- |
| alanbookstorage | Succeeded | Standard_LRS | eastus |

### Check runtime availability

Match the runtime version to the target framework in the project file. Verify that the region supports it before continuing.

```bash
export DOTNET_VERSION="8.0"
```

```bash
az functionapp list-flexconsumption-runtimes \
  --location "$REGION" \
  --runtime dotnet-isolated \
  --output table
```

### Create the Function App

This configuration uses 512 MB instances and disables automatic creation of Application Insights.

```bash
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
```

## 5. Create the deployment identity

GitHub Actions will use this identity to sign in to Azure.

```bash
az identity create \
  --name "$IDENTITY" \
  --resource-group "$RG" \
  --location "$REGION" \
  --subscription "$SUB_ID" \
  --output table
```

Save the client, principal, and tenant IDs for the following steps.

```bash
export CLIENT_ID=$(az identity show \
  -g "$RG" -n "$IDENTITY" \
  --query clientId -o tsv)

export PRINCIPAL_ID=$(az identity show \
  -g "$RG" -n "$IDENTITY" \
  --query principalId -o tsv)

export TENANT_ID=$(az account show \
  --query tenantId -o tsv)
```

Verify that `github-identity` appears in `eastus`.

```bash
az identity show \
  --name "$IDENTITY" \
  --resource-group "$RG" \
  --query "{Name:name, Location:location}" \
  --output table
```

## 6. Assign the Azure role

Scope the role assignment to the Function App.

| RBAC component | Purpose | Lab value |
| --- | --- | --- |
| Principal | Receives the permissions | `github-identity` |
| Role | Defines allowed actions | Website Contributor |
| Scope | Limits where the role applies | `alan-book-function` |

Get the app’s resource ID and assign the role.

```bash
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
```

Verify the assignment for the managed identity.

```bash
az role assignment list \
  --scope "$APP_ID" \
  --subscription "$SUB_ID" \
  --query "[?principalId=='$PRINCIPAL_ID'].{
    Role:roleDefinitionName,
    Type:principalType
  }" \
  --output table
```

## 7. Configure OIDC federation

### Check the GitHub repository

Run these commands from the repository root. Confirm the owner, repository, and default branch before creating the credential.

```bash
gh auth status
```

```bash
gh api 'repos/{owner}/{repo}' \
  --jq '{
    Owner: .owner.login,
    OwnerID: .owner.id,
    Repository: .name,
    RepositoryID: .id,
    Branch: .default_branch,
    Created: .created_at
  }'
```

Save the repository details.

```bash
export OWNER=$(gh api 'repos/{owner}/{repo}' --jq '.owner.login')
export OWNER_ID=$(gh api 'repos/{owner}/{repo}' --jq '.owner.id')
export REPO=$(gh api 'repos/{owner}/{repo}' --jq '.name')
export REPO_ID=$(gh api 'repos/{owner}/{repo}' --jq '.id')
export BRANCH=$(gh api 'repos/{owner}/{repo}' --jq '.default_branch')
```

### Define the trust relationship

This lab uses GitHub’s immutable subject format with owner and repository IDs. The subject must match the branch used by the deployment job. This example assumes `main` and no GitHub environment.

```bash
export ISSUER="https://token.actions.githubusercontent.com"
export AUDIENCE="api://AzureADTokenExchange"
export CREDENTIAL="github-federation"
```

```bash
export SUBJECT="repo:${OWNER}@${OWNER_ID}/${REPO}@${REPO_ID}:ref:refs/heads/${BRANCH}"
```

### Create and verify the federated credential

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

Example credential for this lab

```text
Issuer                                       Name               ResourceGroup    Subject
-------------------------------------------  -----------------  ---------------  -------------------------------------------------------------------
https://token.actions.githubusercontent.com  github-federation  azure-book-lab   repo:AlanMelendez@73464077/afd-ch-05@1502733689:ref:refs/heads/main
```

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

## 8. Configure GitHub Actions

### Set repository variables

The workflow reads these five values from the repository’s Actions variables.

```bash
gh variable set AZURE_CLIENT_ID --body "$CLIENT_ID"
gh variable set AZURE_TENANT_ID --body "$TENANT_ID"
gh variable set AZURE_SUBSCRIPTION_ID --body "$SUB_ID"
gh variable set AZURE_FUNCTIONAPP_NAME --body "$APP"
gh variable set DOTNET_VERSION --body "${DOTNET_VERSION}.x"
```

### Create the workflow file

From the repository root, open `.github/workflows/deploy.yml`.

```bash
mkdir -p .github/workflows
nano .github/workflows/deploy.yml
```

Paste the following YAML and save the file. A push to `main` starts the workflow. You can also run it manually from `main`.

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

### Check for tracked configuration files

Review any matches for sensitive values before committing the workflow and pushing it to `main`.

```bash
git ls-files | grep -E 'local.settings.json|\.env$'
```

## 9. Monitor the deployment

After pushing, select the deployment run for your commit.

```bash
gh run list --limit 3

gh run watch
```

### Recorded run

[Run 50435558779](https://github.com/AlanMelendez/afd-ch-05/actions/runs/50435558779) completed successfully. The build and deployment job took **1 minute 31 seconds**.

<details>
<summary>View the completed job and compiler warnings</summary>

```text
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
```

The compiler reported the same nullable warning twice at each of lines 25, 31, and 32 in `HttpTriggerFunction.cs`.

```text
! Converting null literal or possible null value to non-nullable type.
```

</details>

## 10. Test the HTTP trigger

### Confirm the deployment

List the functions, check the app status, and review the implementation.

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

### GET request

Use the URL returned by the function list command if it differs from this example.

```bash
export URL="https://alan-book-function.azurewebsites.net/api/httptriggerfunction"

curl -i "$URL?name=Alan"
```

Recorded response

```text
HTTP/1.1 200 OK
Content-Type: text/plain; charset=utf-8
Date: Sat, 19 Dec 2026 03:12:23 GMT
Server: Kestrel
Transfer-Encoding: chunked

Hello, Alan. This HTTP triggered function executed successfully.
```

### POST request

Send the same name in a JSON body and compare the greeting with the GET response.

```bash
curl -i -X POST "$URL" \
  -H "Content-Type: application/json" \
  -d '{"name":"Alan"}'
```

## 11. Clean up Azure resources

Review the group’s contents before deleting anything.

```bash
az resource list \
  --resource-group "$RG" \
  --subscription "$SUB_ID" \
  --output table
```

> **Warning** — Deleting the resource group removes every resource inside it. Confirm that the group contains only this lab’s resources.

```bash
az group delete \
  --name "$RG" \
  --subscription "$SUB_ID"
```

Verify that the group no longer exists. The expected result is `false`.

```bash
az group exists \
  --name "$RG" \
  --subscription "$SUB_ID"
```

Check the subscription for any remaining lab resources.

```bash
az resource list \
  --subscription "$SUB_ID" \
  --output table
```
