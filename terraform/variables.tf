variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name used for resource naming and tagging"
  type        = string
  default     = "mattermost"
}

variable "environment" {
  description = "Environment name (e.g. production, staging)"
  type        = string
  default     = "production"
}

# --- Networking ---

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

# --- EC2 ---

variable "instance_type" {
  description = "EC2 instance type for Mattermost server"
  type        = string
  default     = "t3.medium"
}

variable "mattermost_docker_image" {
  description = "Mattermost Docker image to run"
  type        = string
  default     = "mattermost/mattermost-enterprise-edition:release-10.4"
}

# --- RDS ---

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.small"
}

variable "db_name" {
  description = "Name of the PostgreSQL database"
  type        = string
  default     = "mattermost"
}

variable "db_username" {
  description = "Master username for the RDS instance"
  type        = string
  default     = "mmuser"
}

variable "db_password" {
  description = "Master password for the RDS instance (min 8 characters)"
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.db_password) >= 8
    error_message = "Database password must be at least 8 characters."
  }
}

variable "db_allocated_storage" {
  description = "Allocated storage for RDS in GB"
  type        = number
  default     = 20
}

variable "db_max_allocated_storage" {
  description = "Maximum storage for RDS autoscaling in GB"
  type        = number
  default     = 100
}

variable "db_backup_retention_period" {
  description = "Number of days to retain automated RDS backups"
  type        = number
  default     = 7
}

# --- Domain / TLS (optional) ---

variable "domain_name" {
  description = "Custom domain name for Mattermost (e.g. chat.example.com). Leave empty to use ALB DNS with HTTP only."
  type        = string
  default     = ""
}

variable "route53_zone_id" {
  description = "Route 53 hosted zone ID for the domain. Required if domain_name is set."
  type        = string
  default     = ""
}
