variable "project_id" {
  type        = string
  description = "Production project. Never shared with staging or development."
}

variable "region" {
  type        = string
  default     = "us-east1"
  description = "One region, chosen deliberately. Residency is a compliance answer, not a preference."
}

variable "subnet_cidr" {
  type    = string
  default = "10.10.0.0/24"
}

variable "kms_key_name" {
  type        = string
  default     = null
  description = "CMEK key. Recommended for production; null falls back to Google-managed encryption."
}
