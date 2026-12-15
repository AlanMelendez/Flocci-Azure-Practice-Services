# First verify Azure Functions Core tools 
func --version


# Create a new Azure HTTP Trigger Functions project in the current directory

#You can see the next options:
# Actions: 
# new     Create a new Function from a template. Aliases: new, create
# Options:
#     --language [-l]  Template programming language, such as C#, F#, JavaScript, etc.
#     --template [-t]  Template name
#     --name [-n]      Function name
#     --file [-f]      File Name
#     --authlevel [-a] Authorization level is applicable to templates that use Http trigger, Allowed values: [function, anonymous
#                      , admin]. Authorization level is not enforced when running functions from core tools
#     --csx            use old style csx dotnet functions

func function new --name HTTPTriggerFunction

# Select a number for worker runtime:
# 1. dotnet (isolated worker model)
# 2. dotnet (in-process model)
# 3. Node
# 4. Python
# 5. Go
# 6. Powershell
# 7. Custom
# Choose option:  3 

# Running 'npm install'...Select a number for template:
# 1. Azure Blob Storage trigger
# 2. Azure Cosmos DB trigger
# 3. Durable Functions entity
# 4. Durable Functions orchestrator
# 5. Azure Blob Storage trigger (using Event Grid)
# 6. Azure Event Grid trigger
# 7. Azure Event Hub trigger
# 8. HTTP trigger
# 9. Azure Queue Storage trigger
# 10. Azure Service Bus Queue trigger
# 11. Azure Service Bus Topic trigger
# 12. Timer trigger


# Run the next commands to start the function app and test it locally:
npm i && npm run build

# run the function app locally
func host start

#Go to the browser and test the function app:
# http://localhost:7071/api/HTTPTriggerFunction



#------------------------------------------------------------------------------------------------------------
#-------------------------------------------CREATE TIMER TRIGGER --------------------------------------------
#------------------------------------------------------------------------------------------------------------


#Create the Timer Trigger
#func new --template "Timer trigger" --name TimerTriggerFunction
mkdir functions/TimerTriggerFunction
func  function new --name TimerTriggerFunction --template "Timer trigger"
# Run the next commands to start the function app and test it locally:
npm i && npm run build







#------------------------------------------------------------------------------------------------------------
#-------------------------------------------CREATE TIMER TRIGGER .NET --------------------------------------------
#------------------------------------------------------------------------------------------------------------
mkdir timer-trigger-isolated
cd timer-trigger-isolated
func init --worker-runtime dotnet-isolated --target-framework net10.0

func new --template TimerTrigger --name TimerTriggerDotnet