# Project notes for Claude Code

## Goal

Maintain a fast-to-rebuild Terraform configuration for a GKE Standard cluster in the KodeKloud GCP playground, which expires after about one hour.
> KK requirements/limits for gke  
CPU Series: E2, N2  
Region: All regions within US location  
Supported OS:  
Container-Optimized OS  
Debian  
Fedora  
CentOS  
Ubuntu  
Limits >  Resource Limits:  
Max vCPU Cores: 7  
Max Total Storage: 250G  
Max Disk Size: 50G  
Max VMs: 5  
Disk Type: Standard/Balanced/SSD  

## Hard infrastructure limits

- Default location: one zonal cluster in `us-west1-a`; provider and subnet region `us-west1`. These remain input variables and can be set in the local auto tfvars file.
- Exactly 3 nodes in the inline default node pool: `e2-medium`, 16 GB `pd-standard` boot disks.
- Keep the default pool configured inline. Never introduce a temporary pool followed by replacement; that can exceed playground quota.
- No autoscaling and no additional node-pool resource.
- VPC-native IPv4 networking only; IPv6 is disabled for now. Workload Identity enabled, `deletion_protection = false`.
- `create_network` defaults to true. When false, use the existing VPC/subnet and their named Pods and Services secondary ranges.
- Use local state. Never commit state, local tfvars, or key/credential files.

## Current progress

- Initial root module and user-facing documentation have been added: provider/configuration, variables, cluster/network resources, outputs, `.gitignore`, example tfvars, Makefile, README, and this file.
- No GCP resources have been created. No Terraform initialization, plan, or apply has been run.
- Verification was attempted as requested, but both `terraform fmt -recursive` and `terraform validate` exited 127 because the `terraform` executable is not installed in this environment.

## Continue from here

1. Check the latest user instructions and this file before changing infrastructure settings.
2. Fill in a local `terraform.auto.tfvars` from `terraform.tfvars.example` with the active playground project ID and names; verify existing subnet secondary-range names if `create_network = false`.
3. Observe the user's current verification/deployment boundary. In this task, run only `terraform fmt` and `terraform validate`; do not initialize, plan, or apply unless explicitly authorized later.
4. Because the playground expires, retain local state through cleanup and rebuild from the reviewed configuration after expiry.
