terraform {
  required_providers {
    google = {
      source = "hashicorp/google"
    }
  }
}

provider "google" {
  alias   = "google_global"
  project = "learngcp-xxxxx" # GCP Top Level Container (Similar to an AWS Account ID)
  region  = "northamerica-northeast2"
  # zone    = "northamerica-northeast2-a"

  # Default labels applied to all resources that support labels.
  # This is the GCP equivalent of AWS 'default_tags'.
  default_labels = {
    "data-classification" : "internal"
  }
}
