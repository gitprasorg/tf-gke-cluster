=======
# KodeKloud GKE Standard cluster

This Terraform configuration builds a small, zonal GKE Standard cluster for the KodeKloud GCP playground. The playground expires after about one hour, so keep the configuration and local state available for a quick rebuild. The default node pool is configured inline to avoid quota spikes from creating a temporary pool and replacing it.

## Resources and constraints

- Location defaults: one zonal GKE Standard cluster in `us-west1-a`, with provider/subnet region `us-west1`. Both are configurable with variables.
- Default node pool: exactly 3 `e2-medium` nodes, each with a 16 GB `pd-standard` boot disk. No autoscaling or extra node-pool resource is configured.
- VPC-native IPv4 networking only, with named Pods and Services secondary IP ranges; IPv6 is disabled.
- Workload Identity enabled; cluster deletion protection disabled.
- Local Terraform state only. No remote backend is configured.

## Prerequisites

- Terraform 1.3 or newer.
- `gcloud` authenticated to the playground project and Google Application Default Credentials available to the Terraform Google provider.
- The Compute Engine and Kubernetes Engine APIs enabled in the project (`compute.googleapis.com` and `container.googleapis.com`).

In environments that permit it, ADC can be set up with `gcloud auth application-default login`. Use the project ID shown by the playground, not a project name.

## Configure

Copy the example to Terraform's automatically loaded `terraform.auto.tfvars` file, then replace its project ID and resource names as appropriate:

```sh
cp terraform.auto.tfvars.example terraform.auto.tfvars
```

The local `terraform.auto.tfvars` file is gitignored; keep all playground-specific variable values there.

The included defaults are non-overlapping ranges for a newly created subnet: primary subnet `10.10.0.0/20`, Pods `10.20.0.0/16`, and Services `10.30.0.0/20`. A GCP VPC itself does not have a CIDR; the primary CIDR belongs to the subnet.

### Create a VPC and subnet (default)

Keep `create_network = true`. Terraform creates a custom-mode VPC and one subnet in `region`, including the configured Pods and Services secondary ranges. CIDR inputs are used only in this mode.

### Use an existing VPC and subnet

Set `create_network = false`, and set `network_name` and `subnet_name` to existing resources. The subnet must be in the configured region, belong to that VPC, and already have both GKE-compatible secondary ranges. Set `pods_secondary_range_name` and `services_secondary_range_name` to the exact existing range names; the configuration checks that both names are present. CIDR inputs are ignored in this mode.

# Auth to google
```
gcloud config set project <projectid>
gcloud auth application-default login --no-launch-browser  
gcloud services enable compute.googleapis.com container.googleapis.com  
```
## Run Terraform

Terraform initialization downloads the Google provider but does not create cloud resources. Then format and validate:

```sh
tf init
tf fmt --recursive
tf validate
tf plan
```

Review the inputs and the proposed changes before creating resources. To provision interactively, run `terraform apply` yourself. To remove resources before the playground expires, run `terraform destroy`. Do not remove the local state file while resources still exist; Terraform needs it to track them for cleanup.

The cluster takes several minutes to create. Save `terraform.tfstate` securely and keep it with the working directory during the playground session. State, local `*.tfvars`, and common credential/key files are excluded by `.gitignore`; the example tfvars file is tracked.

After creation, use the `get_credentials_command` output to configure `kubectl`.

## Verification boundary

This repository's requested verification is `terraform fmt` and `terraform validate` only. No `terraform plan` or `terraform apply` is run as part of that verification. `terraform validate` requires an initialized working directory; if initialization has not been performed, run `terraform init` before validation when permitted.
