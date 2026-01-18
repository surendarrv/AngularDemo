variable "aws_region" {
  type        = string
  description = "AWS region for AppStream resources."
  default     = "us-east-1"
}

variable "project_name" {
  type        = string
  description = "Prefix for resource names."
  default     = "powerbuilder-appstream"
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to all supported resources."
  default     = {}
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the AppStream VPC."
  default     = "10.20.0.0/16"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for public subnets."
  default     = ["10.20.1.0/24", "10.20.2.0/24"]
}

variable "availability_zones" {
  type        = list(string)
  description = "Availability zones for subnets. Leave empty to auto-select."
  default     = []

  validation {
    condition     = length(var.availability_zones) == 0 || length(var.availability_zones) >= length(var.public_subnet_cidrs)
    error_message = "availability_zones must be empty or match the number of public_subnet_cidrs."
  }
}

variable "base_image_name" {
  type        = string
  description = "AppStream base image name for the image builder."
  default     = ""

  validation {
    condition     = !var.create_image_builder || var.base_image_name != ""
    error_message = "base_image_name is required when create_image_builder is true."
  }
}

variable "create_image_builder" {
  type        = bool
  description = "Whether to create the AppStream image builder."
  default     = true
}

variable "image_builder_instance_type" {
  type        = string
  description = "Instance type for the AppStream image builder."
  default     = "stream.standard.medium"
}

variable "appstream_image_name" {
  type        = string
  description = "Custom image name created after installing PowerBuilder."
  default     = ""
}

variable "fleet_instance_type" {
  type        = string
  description = "Instance type for the AppStream fleet."
  default     = "stream.standard.medium"
}

variable "fleet_type" {
  type        = string
  description = "Fleet type: ON_DEMAND or ALWAYS_ON."
  default     = "ON_DEMAND"

  validation {
    condition     = contains(["ON_DEMAND", "ALWAYS_ON"], var.fleet_type)
    error_message = "fleet_type must be ON_DEMAND or ALWAYS_ON."
  }
}

variable "fleet_desired_instances" {
  type        = number
  description = "Number of desired instances for the fleet."
  default     = 1
}

variable "enable_default_internet_access" {
  type        = bool
  description = "Enable outbound internet access for AppStream resources."
  default     = true
}

variable "installers_bucket_name" {
  type        = string
  description = "Optional S3 bucket name for PowerBuilder installers."
  default     = ""
}

variable "installers_bucket_force_destroy" {
  type        = bool
  description = "Allow Terraform to delete installers bucket with objects."
  default     = false
}

variable "stack_display_name" {
  type        = string
  description = "Display name for the AppStream stack."
  default     = "PowerBuilder Stack"
}

variable "stack_description" {
  type        = string
  description = "Description for the AppStream stack."
  default     = "AppStream stack for PowerBuilder sessions."
}

variable "image_builder_description" {
  type        = string
  description = "Description for the AppStream image builder."
  default     = "Image builder for PowerBuilder installation."
}

variable "fleet_description" {
  type        = string
  description = "Description for the AppStream fleet."
  default     = "Fleet streaming PowerBuilder applications."
}
