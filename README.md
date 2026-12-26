# Azure SOC infrastructure with Terraform

**[GitHub Actions verification](https://github.com/Amir-Fadelelsaid/Cloud-Security-Terraform-Lab/actions/runs/51882010923)** · Formatting and validation passed. All three mock plan tests passed. No Azure resources were deployed.

[Configuration](main.tf) · [State inspection](Terraform) · [Sentinel onboarding](sentinel-enabled.png)

This lab provisions the core of an Azure monitoring environment in East US. The workspace holds logs for 30 days. Microsoft Sentinel uses that workspace. A separate locally redundant storage account has a randomized name.

## What the code manages

| Resource | Purpose |
| --- | --- |
| `rg-cloud-soc-lab` | Groups the lab resources |
| `law-cloud-soc` | Log Analytics workspace on the PerGB2018 plan |
| Sentinel onboarding | Connects Sentinel to the workspace |
| Random integer and storage account | Generate a name for a separate storage destination |

## Storage controls and optional telemetry

[Storage configuration](main.tf) requires HTTPS and TLS 1.2, disables public access to nested items and enables 14 days of blob soft delete by default. This still permits authenticated access through the public endpoint.

[Monitoring](monitoring.tf) targets the blob service. Set `enable_blob_logs=true` to send read, write and delete operations to Log Analytics in dedicated tables. Logging is off by default because ingestion can incur charges. The `recovery_days` input accepts integers from 1 to 365. No remote backend, role assignments or Sentinel automation rules are provisioned.

[Plan tests](tests/storage.tftest.hcl) use mocked providers to check the defaults, an opt-in configuration and rejection of fractional days. These checks require Terraform 1.7 or newer and provider initialization. They do not deploy resources or demonstrate live ingestion.

## Review the configuration

From the repository root with Terraform installed, run these local checks.

```sh
terraform fmt -recursive -check
terraform init -backend=false
terraform validate
terraform test
```

For a deployment preview, authenticate to a dedicated Azure sandbox, confirm the subscription with `az account show`, then run `terraform plan`. Review the target resources and costs before applying. Keep local state and plan files private. For cleanup, review `terraform plan -destroy` against the same sandbox and state before removing lab resources.

## Portal walkthrough

- **Workspace and identity** · [Overview](Law-Cloud-Soc-Overview.png) · [Entra ID](Microsoft%20Entra%20ID.png)
- **Monitoring** · [Data connectors](Microsoft%20Sentinel%20%E2%80%93%20Data%20Connectors%20Configured.png) · [Analytics](Sentinel%20Analytics%20rules%20engine%20verification.png) · [Automation](Sentinel%20Automation%20And%20SOAR%20Readiness%20Verification.png) · [Workbooks](Sentinel%20Workbooks%20Visualization%20layer.png)
- **State** · [State commands](Terraform%20State%20Inspection%20For%20Sentinel%20And%20Storage%20Resources.png)

The screenshots record portal and CLI views from the lab. A visible analytics page alone does not establish that an alert fired.
