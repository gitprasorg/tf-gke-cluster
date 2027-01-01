terraform {
  required_version = ">= 1.13.0, < 2.0.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.0"
    }
  }

  cloud {
    hostname     = "app.terraform.io"
    organization = "run"

    workspaces {
      name = "tf-gke-cluster"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}
