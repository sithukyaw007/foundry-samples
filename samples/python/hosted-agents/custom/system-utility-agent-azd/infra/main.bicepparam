using './main.bicep'

// Required parameters - must be set via environment variables
param environmentName = readEnvironmentVariable('AZURE_ENV_NAME', 'dev')
param location = readEnvironmentVariable('AZURE_LOCATION', 'eastus2')
param azureAiProjectEndpoint = readEnvironmentVariable('AZURE_AI_PROJECT_ENDPOINT', '')
param modelDeploymentName = readEnvironmentVariable('AZURE_AI_MODEL_DEPLOYMENT_NAME', 'gpt-4o')
param agentMaxTurns = readEnvironmentVariable('AGENT_MAX_TURNS', '10')
param agentChatHistoryLength = readEnvironmentVariable('AGENT_CHAT_HISTORY_LENGTH', '20')
