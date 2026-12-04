# Staging environment for the first agency pilot.
#
# Data class: SYNTHETIC ONLY. Staging mirrors production's shape so that
# verification means something, but it holds no real person's record
# (ADR-0006). That is why the tier is small: fidelity of configuration, not
# of cost.

terraform {
  required_version = ">= 1.6"

  # Partial configuration. Bucket and prefix are supplied at init time:
  #   terraform init -backend-config="bucket=<state-bucket>" \
  #                  -backend-config="prefix=idd/staging"
  # Never commit a state bucket name that identifies a customer.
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
  env         = "staging"
  name_prefix = "idd"
  labels = {
    env   = local.env
    data  = "synthetic"
    owner = "idd-platform"
    adr   = "0006-0007"
  }
}

# --- Network: private IP only ------------------------------------------------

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
}

# Private services access: the peering that lets Cloud SQL have a private IP.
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

# --- Cloud SQL ----------------------------------------------------------------

module "db" {
  source = "../../modules/cloud-sql"

  project_id  = var.project_id
  region      = var.region
  env         = local.env
  name_prefix = local.name_prefix
  labels      = local.labels

  # Deliberate staging choices, each a documented difference from production:
  # - shared-core tier: synthetic data only; not SLA-covered (fine here, never
  #   in production)
  # - ZONAL: no HA; a staging outage is an inconvenience, not an incident
  # - 7-day backups: enough to rehearse a restore
  tier                  = var.tier
  availability_type     = "ZONAL"
  disk_size_gb          = 20
  backup_retention_days = 7
  pitr_enabled          = true

  # Kept true even here: the cost of a mistaken destroy is a rebuild, and the
  # habit is the point.
  deletion_protection = true

  network_id   = google_compute_network.vpc.id
  kms_key_name = var.kms_key_name

  depends_on = [google_service_networking_connection.private_services]
}
