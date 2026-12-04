variable "project_id" {
  type        = string
  description = "Project that owns the instance."
}

variable "region" {
  type        = string
  description = "Region for the instance. Must match the private network's region for private IP."
}

variable "env" {
  type        = string
  description = "Environment name used in labels and the instance name (staging, production)."
}

variable "name_prefix" {
  type        = string
  description = "Short prefix, e.g. idd."
}

variable "database_version" {
  type        = string
  default     = "POSTGRES_16"
  description = "Pin the major version. Never use POSTGRES_LATEST: an unplanned major upgrade is an outage with a migration attached."
}

variable "tier" {
  type        = string
  description = "Machine tier. Shared-core (db-f1-micro, db-g1-small) is outside the SLA and must never be used for real PHI."
}

variable "edition" {
  type        = string
  default     = "ENTERPRISE"
  description = "ENTERPRISE keeps the predictable billing model for a startup; ENTERPRISE_PLUS adds cost."
}

variable "availability_type" {
  type        = string
  default     = "ZONAL"
  description = "REGIONAL for HA. Doubles instance cost; the pilot starts ZONAL with a documented restore objective."
}

variable "disk_size_gb" {
  type    = number
  default = 20
}

variable "disk_autoresize_limit_gb" {
  type        = number
  default     = 100
  description = "Hard cap. Autoresize without a cap turns a runaway log table into a budget incident."
}

variable "backup_retention_days" {
  type    = number
  default = 7
}

variable "pitr_enabled" {
  type        = bool
  default     = true
  description = "Point-in-time recovery. Non-negotiable for anything holding real records."
}

variable "deletion_protection" {
  type        = bool
  default     = true
  description = "Keep true even in staging. A dropped staging database costs a day; a dropped production database costs the company."
}

variable "network_id" {
  type        = string
  description = "Self link of the VPC. Private IP only: no public IP, no authorised networks."
}

variable "kms_key_name" {
  type        = string
  default     = null
  description = "CMEK key for the instance. Null keeps Google-managed encryption, which is acceptable but weaker in an agency review."
}

variable "database_name" {
  type    = string
  default = "idd"
}

variable "labels" {
  type    = map(string)
  default = {}
}
