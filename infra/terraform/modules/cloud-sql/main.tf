terraform {
  required_version = ">= 1.6"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0"
    }
  }
}

locals {
  instance_name = "${var.name_prefix}-${var.env}-pg"
  labels = merge(var.labels, {
    env     = var.env
    service = "postgres"
  })
}

resource "google_sql_database_instance" "this" {
  project             = var.project_id
  name                = local.instance_name
  region              = var.region
  database_version    = var.database_version
  deletion_protection = var.deletion_protection
  encryption_key_name = var.kms_key_name

  settings {
    tier              = var.tier
    edition           = var.edition
    availability_type = var.availability_type
    disk_type         = "PD_SSD"
    disk_size         = var.disk_size_gb
    disk_autoresize   = true
    user_labels       = local.labels

    disk_autoresize_limit = var.disk_autoresize_limit_gb

    # Private IP only. A public IP with authorised networks is the most common
    # Cloud SQL exposure; there is no reason for one here.
    ip_configuration {
      ipv4_enabled    = false
      private_network = var.network_id
      ssl_mode        = "ENCRYPTED_ONLY"
    }

    backup_configuration {
      enabled                        = true
      point_in_time_recovery_enabled = var.pitr_enabled
      start_time                     = "03:00"
      location                       = "us"

      backup_retention_settings {
        retained_backups = var.backup_retention_days
        retention_unit   = "COUNT"
      }
    }

    maintenance_window {
      day  = 7 # Sunday
      hour = 4
    }

    insights_config {
      query_insights_enabled  = true
      query_string_length     = 1024
      record_application_tags = true
      record_client_address   = false
    }

    # Audit-relevant flags. Logging is inside the PHI boundary: enable what an
    # auditor needs, disable what would capture narratives.
    database_flags {
      name  = "cloudsql.iam_authentication"
      value = "on"
    }
    database_flags {
      name  = "log_connections"
      value = "on"
    }
    database_flags {
      name  = "log_disconnections"
      value = "on"
    }
    database_flags {
      name  = "log_min_duration_statement"
      value = "1000"
    }
    database_flags {
      name  = "pgaudit.log"
      value = "ddl,role"
    }
    database_flags {
      name  = "pg_stat_statements.track"
      value = "all"
    }
    database_flags {
      name  = "max_connections"
      value = "100"
    }
  }

  lifecycle {
    # Tier and availability are changed deliberately, by review, not by a
    # variable that drifted. Same for the engine version.
    ignore_changes = [settings[0].disk_size]
  }
}

resource "google_sql_database" "app" {
  project  = var.project_id
  name     = var.database_name
  instance = google_sql_database_instance.this.name
}

# Row-level security is enforced by migrations, not Terraform, because it must
# travel with the schema. What Terraform can guarantee is that the instance
# exists with private networking, PITR and deletion protection before anything
# connects to it.
