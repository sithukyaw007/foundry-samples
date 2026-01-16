**IMPORTANT!** All samples and other resources made available in this GitHub repository ("samples") are designed to assist in accelerating development of agents, solutions, and agent workflows for various scenarios. Review all provided resources and carefully test output behavior in the context of your use case. AI responses may be inaccurate and AI actions should be monitored with human oversight. Learn more in the transparency documents for [Agent Service](https://learn.microsoft.com/en-us/azure/ai-foundry/responsible-ai/agents/transparency-note) and [Agent Framework](https://github.com/microsoft/agent-framework/blob/main/TRANSPARENCY_FAQ.md).

Agents, solutions, or other output you create may be subject to legal and regulatory requirements, may require licenses, or may not be suitable for all industries, scenarios, or use cases. By using any sample, you are acknowledging that any output created using those samples are solely your responsibility, and that you will comply with all applicable laws, regulations, and relevant safety standards, terms of service, and codes of conduct.

Third-party samples contained in this folder are subject to their own designated terms, and they have not been tested or verified by Microsoft or its affiliates.

Microsoft has no responsibility to you or others with respect to any of these samples or any resulting output.

# System Utility Agent - Azure Developer CLI (azd) Deployment

This sample demonstrates how to deploy a **System Utility Agent** to Azure using the Azure Developer CLI (azd) with Infrastructure as Code (Bicep). The agent inspects its runtime environment using tool calls (processes, ports, resources, DNS, and environment variables).

## Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         Azure Resource Group                            │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────────┐  │
│  │  Log Analytics   │  │ Container        │  │ Container Apps       │  │
│  │  Workspace       │◄─┤ Apps Environment │◄─┤ (System Utility      │  │
│  │                  │  │                  │  │  Agent)              │  │
│  └──────────────────┘  └──────────────────┘  └──────────┬───────────┘  │
│                                                          │              │
│  ┌──────────────────┐                                    │              │
│  │ Azure Container  │◄───────────────────────────────────┘              │
│  │ Registry (ACR)   │  (Managed Identity - AcrPull Role)               │
│  └──────────────────┘                                                   │
└─────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
                    ┌───────────────────────────────┐
                    │   Microsoft Foundry           │
                    │   (Agent Service Integration) │
                    └───────────────────────────────┘
```

## What This Sample Demonstrates

- **Infrastructure as Code**: Complete Azure infrastructure defined in Bicep
- **Secure Container Registry**: Uses managed identity (no admin credentials)
- **Container Apps Deployment**: Serverless container hosting with auto-scaling
- **Azure Developer CLI Integration**: One-command deployment with `azd up`

## Tools Included in the Agent

| Tool | Description |
|------|-------------|
| `capability_report` | Report what the agent can observe (host vs container scope) |
| `system_info` | OS / Python / CPU metadata |
| `resource_snapshot` | CPU / memory / disk snapshot |
| `list_processes` | List running processes (container-scoped) |
| `process_details` | Get details for a specific process |
| `check_port` | Check whether a TCP port is listening / reachable |
| `dns_lookup` | Resolve a hostname |
| `list_environment_variables` | List environment variables (supports redaction) |

## Prerequisites

Before deploying this sample, ensure you have:

1. **Azure CLI** installed and authenticated (`az login`)
2. **Azure Developer CLI (azd)** installed ([Install azd](https://learn.microsoft.com/azure/developer/azure-developer-cli/install-azd))
3. **Docker** installed (for local container builds, optional if using cloud build)
4. **Azure subscription** with permissions to create resources
5. **Microsoft Foundry project** with a model deployment (e.g., `gpt-4o`)

## Project Structure

```
system-utility-agent-azd/
├── azure.yaml                 # azd service configuration
├── infra/
│   ├── main.bicep             # Main infrastructure template
│   ├── main.bicepparam        # Parameters file
│   ├── abbreviations.json     # Resource naming abbreviations
│   └── modules/
│       ├── container-app.bicep              # Container App resource
│       ├── container-apps-environment.bicep # Container Apps Environment
│       ├── container-registry.bicep         # Azure Container Registry
│       ├── acr-pull-role.bicep              # RBAC role assignment
│       └── log-analytics.bicep              # Log Analytics Workspace
└── src/
    └── SystemUtilityAgent/
        ├── Dockerfile         # Container build specification
        ├── agent.yaml         # Agent metadata for Foundry
        ├── main.py            # Agent entry point
        ├── local_tools.py     # Tool implementations
        └── requirements.txt   # Python dependencies
```

## Quick Start

### 1. Clone and Navigate

```bash
cd samples/python/hosted-agents/custom/system-utility-agent-azd
```

### 2. Configure Environment

Set the required environment variables:

```bash
# Required: Your Foundry project endpoint
export AZURE_AI_PROJECT_ENDPOINT="https://your-project.ai.azure.com"

# Optional: Model deployment name (defaults to gpt-4o)
export AZURE_AI_MODEL_DEPLOYMENT_NAME="gpt-4o"

# Optional: Agent configuration
export AGENT_MAX_TURNS="10"
export AGENT_CHAT_HISTORY_LENGTH="20"
```

### 3. Initialize azd Environment

```bash
azd init
```

When prompted:
- Enter an environment name (e.g., `dev`, `prod`)
- Select your Azure subscription
- Select a location (e.g., `eastus2`)

### 4. Deploy to Azure

```bash
azd up
```

This single command will:
1. ✅ Provision all Azure infrastructure (Resource Group, ACR, Container Apps Environment, Log Analytics)
2. ✅ Build the container image (using cloud build)
3. ✅ Push the image to Azure Container Registry
4. ✅ Deploy the Container App
5. ✅ Configure managed identity and RBAC

### 5. Get the Endpoint

After deployment, the service endpoint will be displayed:

```
SERVICE_SYSTEM_UTILITY_AGENT_ENDPOINT: https://system-utility-agent.<unique>.eastus2.azurecontainerapps.io
```

## Environment Variables

| Variable | Required | Default | Description |
|----------|----------|---------|-------------|
| `AZURE_AI_PROJECT_ENDPOINT` | Yes | - | Your Microsoft Foundry project endpoint |
| `AZURE_AI_MODEL_DEPLOYMENT_NAME` | No | `gpt-4o` | Model deployment name |
| `AGENT_MAX_TURNS` | No | `10` | Maximum tool-calling iterations |
| `AGENT_CHAT_HISTORY_LENGTH` | No | `20` | Number of messages to retain in context |

## Testing the Deployed Agent

### Using curl

```bash
# Replace with your actual endpoint
ENDPOINT="https://system-utility-agent.<unique>.eastus2.azurecontainerapps.io"

curl -sS -H "Content-Type: application/json" \
  -X POST "${ENDPOINT}/responses" \
  -d '{"input": "What environment are you running in? Summarize what you can observe", "stream": false}'
```

### Expected Response

The agent will report container environment details, including:
- Container detection status
- CPU/memory resources
- Running processes (container namespace)
- Environment variables

## Common azd Commands

| Command | Description |
|---------|-------------|
| `azd up` | Provision infrastructure and deploy application |
| `azd provision` | Provision infrastructure only |
| `azd deploy` | Deploy application only (after provision) |
| `azd down` | Delete all Azure resources |
| `azd env list` | List all environments |
| `azd env select <name>` | Switch to a different environment |
| `azd monitor` | Open Application Insights dashboard |

## Integrating with Microsoft Foundry

After deploying with `azd up`, register the agent with Foundry Agent Service:

```bash
# Install the AI agent extension (if not already installed)
azd extension add ai

# Register the agent with Foundry
azd ai agent create --endpoint "${SERVICE_SYSTEM_UTILITY_AGENT_ENDPOINT}"
```

For detailed instructions, see the [azd ai agent documentation](https://aka.ms/azdaiagent/docs).

## Infrastructure Details

### Security Features

- **No admin credentials**: Container Registry uses managed identity instead of admin user/password
- **RBAC**: Container App has `AcrPull` role assigned via managed identity
- **HTTPS only**: Ingress configured with `allowInsecure: false`
- **System-assigned identity**: Container App uses system-assigned managed identity

### Scaling Configuration

The Container App is configured with:
- **Min replicas**: 0 (scales to zero when idle)
- **Max replicas**: 10
- **Resources**: 0.5 vCPU, 1 GiB memory per instance

To modify scaling, update the parameters in `infra/modules/container-app.bicep`.

## Troubleshooting

### Deployment fails with authentication error

Ensure you're logged in to Azure:
```bash
az login
azd auth login
```

### Container App shows "ImagePullBackOff"

This usually indicates a role assignment timing issue. Wait a few minutes and redeploy:
```bash
azd deploy
```

### Agent returns errors about missing model

Verify your `AZURE_AI_PROJECT_ENDPOINT` is correct and the model deployment exists:
```bash
azd env get-values | grep AZURE_AI
```

### Images built on Apple Silicon don't work

Use cloud build (default with azd) or build with the correct platform:
```bash
docker build --platform=linux/amd64 -t image .
```

## Cleanup

To delete all Azure resources created by this sample:

```bash
azd down
```

This will prompt for confirmation before deleting the resource group and all resources.

## Related Resources

- [Azure Developer CLI Documentation](https://learn.microsoft.com/azure/developer/azure-developer-cli/)
- [Azure Container Apps Documentation](https://learn.microsoft.com/azure/container-apps/)
- [Microsoft Foundry Agent Service](https://learn.microsoft.com/azure/ai-foundry/)
- [azd ai agent Extension](https://aka.ms/azdaiagent/docs)
