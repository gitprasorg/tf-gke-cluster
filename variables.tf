variable "project_id" {
  description = "GCP project ID for the playground project."
  type        = string
}

variable "region" {
  description = "Default region for the subnet and Google provider."
  type        = string
  default     = "us-west1"
}

variable "zone" {
  description = "Default single zone in which to create the GKE cluster."
  type        = string
  default     = "us-west1-a"
}

variable "cluster_name" {
  description = "Name of the GKE Standard cluster."
  type        = string
}

variable "network_name" {
  description = "Name of the VPC to create or use."
  type        = string
}

variable "subnet_name" {
  description = "Name of the subnet to create or use."
  type        = string
}

variable "subnet_cidr" {
  description = "Primary IPv4 range for a newly created subnet; unused when create_network is false."
  type        = string
  default     = "10.10.0.0/20"

  validation {
    condition     = can(cidrnetmask(var.subnet_cidr))
    error_message = "subnet_cidr must be a valid IPv4 CIDR range."
  }
}

variable "pods_cidr" {
  description = "Secondary IPv4 range for GKE Pods when creating a subnet; unused when create_network is false."
  type        = string
  default     = "10.20.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.pods_cidr))
    error_message = "pods_cidr must be a valid IPv4 CIDR range."
  }
}

variable "services_cidr" {
  description = "Secondary IPv4 range for GKE Services when creating a subnet; unused when create_network is false."
  type        = string
  default     = "10.30.0.0/20"

  validation {
    condition     = can(cidrnetmask(var.services_cidr))
    error_message = "services_cidr must be a valid IPv4 CIDR range."
  }
}

variable "pods_secondary_range_name" {
  description = "Name for the Pods secondary range, or the existing range name when create_network is false."
  type        = string
  default     = "pods"
}

variable "services_secondary_range_name" {
  description = "Name for the Services secondary range, or the existing range name when create_network is false."
  type        = string
  default     = "services"
}

variable "create_network" {
  description = "Create a custom VPC and subnet; false looks up the existing VPC and subnet by name."
  type        = bool
  default     = true
}
