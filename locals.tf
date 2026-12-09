locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    Managed_by  = "Terraform"
  }
  nagios_name = "${var.project_name}-${var.environment}"
  nagios_private_ip = "10.20.1.10"
  target_private_ip = "10.20.1.20"
}