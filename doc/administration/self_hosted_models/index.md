---
stage: AI-Powered
group: Custom Models
description: Get started with Self-Hosted AI Models.
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
---

# Get started with Self-Hosted Models

DETAILS:
**Tier:** For a limited time, Ultimate. On October 17, 2024, Ultimate with [GitLab Duo Enterprise](https://about.gitlab.com/gitlab-duo/#pricing).
**Offering:** Self-managed
**Status:** Beta

> - [Introduced](https://gitlab.com/groups/gitlab-org/-/epics/12972) in GitLab 17.1 [with a flag](../../administration/feature_flags.md) named `ai_custom_model`. Disabled by default.
> - [Enabled on self-managed](https://gitlab.com/groups/gitlab-org/-/epics/15176) in GitLab 17.6.

Self-hosted models allow organizations to maintain full control over data privacy, security, and the deployment of language models (LLMs) within their own infrastructure. By deploying self-hosted models, you can manage the entire lifecycle of requests made to LLM backends for GitLab Duo features, ensuring that all requests stay within your enterprise network and avoid external dependencies.

## Key Benefits

- Complete privacy and security, with no external API calls.
- Isolation of the GitLab instance, AI Gateway, and models within your own environment.

## Why Use Self-Hosted Models

With self-hosted models, you can:

- Choose any GitLab-approved LLM.
- Retain full control over data, keeping all request/response logs within your domain.
- Select specific GitLab Duo features tailored to your users.
- Eliminate reliance on the shared GitLab AI Gateway.

This setup ensures enterprise-level privacy and flexibility, allowing seamless integration of your LLMs with GitLab Duo features.

### Prerequisites

The following are required:

- A supported model (either cloud-based or on-premises)
- A supported serving platform (either cloud-based or on-premises)
- A locally hosted AI Gateway (AIG)
- An Ultimate or Duo Enterprise license

## Licensing Information

To deploy self-hosted models, **GitLab Enterprise Edition** is required. For more information on licensing, [click here](../../administration/license.md).

## Self-Managed Customer Types

There are two configurations options for self-managed customers:

- **.com AI Gateway Customers**: Use GitLab’s hosted AI Gateway with external LLM providers (e.g., Google Vertex, Anthropic).
- **Self-Hosted AI Gateway Customers**: Deploy their own AI Gateway, LLMs within their infrastructure, without relying on external public services.

### Fully Self-Hosted Architecture

In this configuration, the entire system is isolated within the enterprise, ensuring a fully self-hosted environment that safeguards data privacy.

```mermaid
%%{init: { "theme": "default", "fontFamily": "GitLab Sans", "sequence": { "actorFontSize": 12, "participantFontSize": 12, "messageFontSize": 12 } }}%%
sequenceDiagram
    actor User as User
    participant SelfHostedGitLab as Self-hosted GitLab
    participant SelfHostedAIGateway as Self-hosted AI Gateway
    participant SelfHostedModel as Self-Hosted Model

    User ->> SelfHostedGitLab: Send request
    SelfHostedGitLab ->> SelfHostedGitLab: Check if self-hosted model is configured
    SelfHostedAIGateway ->> SelfHostedModel: Create prompt and perform request to AI model server
    SelfHostedModel -->> SelfHostedAIGateway: Respond to the prompt
    SelfHostedAIGateway -->> SelfHostedGitLab: Forward AI response
    SelfHostedGitLab -->> User: Forward AI response
```

### GitLab AI Vendor Architecture

In this configuration, your GitLab instance depends on and sends requests to the external GitLab AI Gateway, which communicates with external AI vendors such as Google Vertex or Anthropic. The response is then forwarded back to your GitLab instance.

```mermaid
%%{init: { "theme": "default", "fontFamily": "GitLab Sans", "sequence": { "actorFontSize": 12, "participantFontSize": 12, "messageFontSize": 12 } }}%%
sequenceDiagram
    actor User as User
    participant SelfHostedGitLab as Self-hosted GitLab (Your Instance)
    participant GitLabAIGateway as GitLab AI Gateway (External)
    participant GitLabAIVendor as GitLab AI Vendor (External)

    User ->> SelfHostedGitLab: Send request
    SelfHostedGitLab ->> SelfHostedGitLab: Check if self-hosted model is configured
    SelfHostedGitLab ->> GitLabAIGateway: Forward request for AI processing
    GitLabAIGateway ->> GitLabAIVendor: Create prompt and send request to AI model server
    GitLabAIVendor -->> GitLabAIGateway: Respond to the prompt
    GitLabAIGateway -->> SelfHostedGitLab: Forward AI response
    SelfHostedGitLab -->> User: Forward AI response
```

For more details, see the [Blueprint](https://handbook.gitlab.com/handbook/engineering/architecture/design-documents/custom_models/).

## Authentication for Self-Hosted Models

The authentication process for self-hosted models is designed to be secure and efficient, comprising the following key components:

1. **Self-Issued Tokens**: In this architecture, access credentials are not synchronized with `cloud.gitlab.com`. Instead, tokens are self-issued dynamically, similar to the functionality on GitLab.com. This method provides users with immediate access while maintaining a high level of security.

1. **Air-Gapped Environments**: In air-gapped setups, there are no connections to `cloud.gitlab.com`. All requests are routed exclusively to the self-hosted AI Gateway (AIGW).

1. **Token Minting and Verification**: The GitLab self-managed mints the token, which is then verified by the AIGW against the GitLab instance.

1. **Model Configuration and Security**: When an administrator configures a model, they can incorporate an API key to authenticate requests. Additionally, customers can enhance security by specifying connection IPs within their network, ensuring that only trusted IPs can interact with the model.

### Sequence Diagram

   ```mermaid
   %%{ init : { "theme" : "default", "themeVariables": { "actorBackground": "#ffffff", "actorBorder": "#34495e", "actorTextColor": "#34495e", "participantBackground": "#e0f7fa", "participantBorder": "#00796b", "participantTextColor": "#00796b", "sequenceNumberColor": "#00796b", "noteTextColor": "#34495e" } } }%%
   sequenceDiagram
      participant User as User
      participant GitLab as GitLab Instance
      participant AIGW as AI Gateway
      participant AIModel as AI Model

      User->>GitLab: Configure Model
      User->>GitLab: Request Access
      GitLab->>GitLab: Mint Token
      GitLab->>User: Send Token
      User->>GitLab: Forward Minted Token
      GitLab->>AIGW: Verify Token
      AIGW->>GitLab: Token Validated
      GitLab->>AIGW: Send Request to Model
      AIGW->>AIModel: Send Request to Model
      AIModel->>AIModel: Authenticate using API Key
      AIModel->>AIGW: Process Request
      AIGW->>GitLab: Send Result to GitLab
      GitLab->>User: Send Response

   ```

   As illustrated in the diagram, the authentication flow begins when the user configures the model through the GitLab instance and submits a request to access the GitLab Duo feature. The GitLab instance mints an access token, which the user forwards to GitLab and then to the AI Gateway (AIGW) for verification. Upon confirming the token's validity, the AIGW sends a request to the AI model, which authenticates the request using the API key and processes it. The results are then relayed back to the GitLab instance, completing the flow by sending the response to the user, which is designed to be secure and efficient.

## Setup

To establish a fully isolated self-hosted infrastructure, follow these steps:

1. **Install the Large Language Model (LLM) Serving Infrastructure**

   - We support various platforms for serving and hosting your LLMs, such as vLLM, AWS Bedrock, and Azure OpenAI. See [here](supported_llm_serving_platforms.md) for detailed information on each platform's features, helping you choose the most suitable option for effectively deploying your models.

   - We provide a comprehensive matrix of supported models along with their specific features and hardware requirements. See [here](supported_models_and_hardware_requirements.md) for guidance in selecting models that best align with your infrastructure needs for optimal performance.

1. **Install the GitLab AI Gateway**
   Follow our step-by-step instructions for installing the AI Gateway (AIG). See [here](../../install/install_ai_gateway.md) for guidance designed to facilitate a quick and efficient setup of your AI infrastructure, ensuring a smooth installation process.

1. **Configure Duo Features**
   We offer detailed configuration information for enabling Duo features and managing logging information. See [here](configure_duo_features.md) for instructions on customizing your environment to effectively meet your operational needs.

1. **Enable Logging**
   You can find configuration details for enabling logging within your environment. See [here](logging.md) for assistance in tracking and managing your system's performance effectively.

## Related topics

Explore a variety of information and best practices to enhance your experience with self-hosted models. See [here](related_topics.md) for more details.

## Troubleshooting

To begin troubleshooting, run the debugging scripts to verify your self-hosted model setup. For further guidance on other actions you can take, see the [troubleshooting documentation](troubleshooting.md).
