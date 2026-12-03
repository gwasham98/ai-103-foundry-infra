@description('Azure region for all resources')
param location string = 'eastus2'

@description('Name of the Foundry project (child of hub)')
param projectName string

// uniqueSuffix ensures globally unique names for resources with global namespaces
var uniqueSuffix = toLower(uniqueString(resourceGroup().id))

// hubName must be globally unique — derive it from uniqueSuffix like storage and search
var hubName = 'ai103hub${uniqueSuffix}'

// Exercise 1 - Step 3 Start
resource la 'Microsoft.OperationalInsights/workspaces@2023-09-01' = {
  name: 'ai103-la-${uniqueSuffix}'
  location: location
  properties: {
    sku: { name: 'PerGB2018' }
    retentionInDays: 30
  }
}

resource appInsights 'Microsoft.Insights/components@2020-02-02' = {
  name: 'ai103-ai-${uniqueSuffix}'
  location: location
  kind: 'web'
  properties: {
    Application_Type: 'web'
    WorkspaceResourceId: la.id
  }
}
// Exercise 1 - Step 3 End

// Exercise 1 - Step 4 Start
resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: 'ai103sa${uniqueSuffix}'
  location: location
  kind: 'StorageV2'
  sku: { name: 'Standard_LRS' }
  properties: {
    allowBlobPublicAccess: false
    minimumTlsVersion: 'TLS1_2'
    isHnsEnabled: false
  }
}
// Exercise 1 - Step 4 End

// Exercise 1 - Step 5 Start
@description('Azure region for the Azure AI Search service')
param searchLocation string = 'westus3'

resource search 'Microsoft.Search/searchServices@2024-06-01-preview' = {
  name: 'ai103search${uniqueSuffix}'
  location: searchLocation
  sku: { name: 'basic' }
  properties: {
    replicaCount: 1
    partitionCount: 1
    hostingMode: 'default'
    publicNetworkAccess: 'enabled'
    authOptions: { aadOrApiKey: { aadAuthFailureMode: 'http403' } }
  }
}
// Exercise 1 - Step 5 End

// Exercise 1 - Step 6 Start
resource hub 'Microsoft.CognitiveServices/accounts@2025-04-01-preview' = {
  name: hubName
  location: location
  identity: { type: 'SystemAssigned' }
  kind: 'AIServices'
  sku: { name: 'S0' }
  properties: {
    customSubDomainName: hubName
    publicNetworkAccess: 'Enabled'
    disableLocalAuth: false
    allowProjectManagement: true
  }
}
// Exercise 1 - Step 6 End

// Exercise 1 - Step 7 Start
resource project 'Microsoft.CognitiveServices/accounts/projects@2025-04-01-preview' = {
  parent: hub
  name: projectName
  location: location
  identity: { type: 'SystemAssigned' }
  properties: {}
}
// Exercise 1 - Step 7 End

// Exercise 1 - Step 8 Start
@description('Foundry project endpoint used by AIProjectClient')
output foundryEndpoint string = 'https://${hubName}.services.ai.azure.com/api/projects/${projectName}'

@description('Azure AI Search endpoint')
output searchEndpoint string = 'https://${search.name}.search.windows.net'

@description('Storage account name for blob uploads')
output storageAccountName string = storage.name

@description('Application Insights connection string for tracing')
output applicationInsightsConnectionString string = appInsights.properties.ConnectionString
// Exercise 1 - Step 8 End
