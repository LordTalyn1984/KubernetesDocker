variable "namespace" {
  description = "The K8s namespace for the environment"
  default     = "ops-core-lab"
}

variable "root_password" {
  description = "Root password for MySQL"
  sensitive   = true # Terraform won't print this in logs
}

variable "db_user" {
  default = "app_user"
}

variable "db_password" {
  sensitive = true
}