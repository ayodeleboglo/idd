variable "project_id" {
  type        = string
  description = "Google Cloud project for staging. Separate from production."
}

variable "region" {
  type        = string
  default     = "us-east1"
  description = "Pick one region and keep it. Changing region is a migration, not a variable edit."
}

variable "subnet_cidr" {
  type    = string
  default = "10.20.0.0/24"
}

variable "tier" {
  type        = string
  default     = "db-g1-small"
  description = "Shared-core by intent: staging holds synthetic data only."
}

variable "kms_key_name" {
  type        = string
  default     = null
  description = "Optional CMEK key. Null means Google-managed encryption."
}
