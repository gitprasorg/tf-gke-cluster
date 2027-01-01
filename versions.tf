terraform {
  required_version = "1.17.3"
  required_providers {
    google = {
      source = "hashicorp/google"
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
