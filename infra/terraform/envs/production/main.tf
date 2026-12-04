# Production environment.
#
# Data class: REAL PHI. This configuration may only be applied under a signed
# BAA with Google, with Cloud SQL, Cloud Run, Cloud Storage, Logging, KMS and
# Identity Platform on the covered list (ADR-0006, verified 2026-12-04).
#
# The differences from staging are the point of keeping both files:
#   staging: shared-core, ZONAL, 7-day retention, synthetic data
#   production: dedicated core, REGIONAL, 14-day retention, real data
# Copying the staging file and changing the project id is how an agency ends up
# with a production database that cannot fail over.

terraform {
  required_version = ">= 1.6"

  backend "gcs" {}

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

locals {
  env         = "production"
  name_prefix = "idd"
  labels = {
    env   = local.env
    data  = "phi"
    owner = "idd-platform"
    adr   = "0006-0007"
  }
}

resource "google_compute_network" "vpc" {
  project                 = var.project_id
  name                    = "${local.name_prefix}-${local.env}-vpc"
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
}

resource "google_compute_subnetwork" "app" {
  project       = var.project_id
  name          = "${local.name_prefix}-${local.env}-app"
  region        = var.region
  network       = google_compute_network.vpc.id
  ip_cidr_range = var.subnet_cidr

  private_ip_google_access = true

  log_config {
    aggregation_interval = "INTERVAL_10_MIN"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }
}

resource "google_compute_global_address" "private_services" {
  project       = var.project_id
  name          = "${local.name_prefix}-${local.env}-svc-range"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 20
  network       = google_compute_network.vpc.id
}

resource "google_service_networking_connection" "private_services" {
  network                 = google_compute_network.vpc.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_services.name]
}

module "db" {
  source = "../../modules/cloud-sql"

  project_id  = var.project_id
  region      = var.region
  env         = local.env
  name_prefix = local.name_prefix
  labels      = local.labels

  # Dedicated core: the smallest instance Google supports with an SLA. Roughly
  # $51/month list (see docs/architecture/cloud-services.md), and worth it
  # because shared-core is explicitly outside the SLA.
  tier              = "db-custom-1-3840"
  availability_type = "REGIONAL"

  disk_size_gb             = 50
  disk_autoresize_limit_gb = 500
  backup_retention_days    = 14
  pitr_enabled             = true

  deletion_protection = true

  network_id   = google_compute_network.vpc.id
  kms_key_name = var.kms_key_name

  depends_on = [google_service_networking_connection.private_services]
}
