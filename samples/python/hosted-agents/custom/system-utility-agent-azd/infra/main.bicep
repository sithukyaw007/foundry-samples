targetScope = 'subscription'

@minLength(1)
@maxLength(64)
@description('Name of the environment that can be used as part of naming resource convention')
param environmentName string

@minLength(1)
@description('Primary location for all resources')
param location string

@description('The Azure AI Foundry Project endpoint')
param azureAiProjectEndpoint string = ''

@description('The model deployment name')
param modelDeploymentName string = 'gpt-4o'

@description('Max turns for the agent')
param agentMaxTurns string = '10'

@description('Chat history length for the agent')
param agentChatHistoryLength string = '20'

var abbrs = loadJsonContent('./abbreviations.json')
var resourceToken = toLower(uniqueString(subscription().id, environmentName, location))
var tags = { 'azd-env-name': environmentName }

// Resource Group
resource rg 'Microsoft.Resources/resourceGroups@2022-09-01' = {
  name: 'rg-${environmentName}'
  location: location
  tags: tags
}

// Container Apps Environment
module containerAppsEnv './modules/container-apps-environment.bicep' = {
  name: 'container-apps-env'
  scope: rg
  params: {
    name: '${abbrs.appManagedEnvironments}${resourceToken}'
    location: location
    tags: tags
    logAnalyticsWorkspaceName: logAnalytics.outputs.name
  }
}

// Log Analytics Workspace
module logAnalytics './modules/log-analytics.bicep' = {
  name: 'log-analytics'
  scope: rg
  params: {
    name: '${abbrs.operationalInsightsWorkspaces}${resourceToken}'
    location: location
    tags: tags
  }
}

// Container Registry
module containerRegistry './modules/container-registry.bicep' = {
  name: 'container-registry'
  scope: rg
  params: {
    name: '${abbrs.containerRegistryRegistries}${resourceToken}'
    location: location
    tags: tags
  }
}

// Container App for the Agent
module agentApp './modules/container-app.bicep' = {
  name: 'system-utility-agent'
  scope: rg
  params: {
    name: 'system-utility-agent'
    location: location
    tags: union(tags, { 'azd-service-name': 'system-utility-agent' })
    containerAppsEnvironmentName: containerAppsEnv.outputs.name
    containerRegistryName: containerRegistry.outputs.name
    env: [
      {
        name: 'AZURE_AI_PROJECT_ENDPOINT'
        value: azureAiProjectEndpoint
      }
      {
        name: 'AZURE_AI_MODEL_DEPLOYMENT_NAME'
        value: modelDeploymentName
      }
      {
        name: 'AGENT_MAX_TURNS'
        value: agentMaxTurns
      }
      {
        name: 'AGENT_CHAT_HISTORY_LENGTH'
        value: agentChatHistoryLength
      }
    ]
    targetPort: 8088
  }
}

// Role assignment for Container App to pull from ACR
module acrPullRole './modules/acr-pull-role.bicep' = {
  name: 'acr-pull-role'
  scope: rg
  params: {
    principalId: agentApp.outputs.identityPrincipalId
    containerRegistryName: containerRegistry.outputs.name
  }
}

// Outputs
output AZURE_CONTAINER_REGISTRY_ENDPOINT string = containerRegistry.outputs.loginServer
output AZURE_CONTAINER_REGISTRY_NAME string = containerRegistry.outputs.name
output SERVICE_SYSTEM_UTILITY_AGENT_ENDPOINT string = agentApp.outputs.uri
output AZURE_RESOURCE_GROUP string = rg.name
