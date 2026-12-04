variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "ami_id" {
  description = "Allowed AMI ID for EC2"
  type        = string
}

variable "vpc_id" {
  description = "Existing VPC ID"
  type        = string
}

variable "subnet_id" {
  description = "Existing subnet ID"
  type        = string
}

# variable "instance_count" {
#   description = "Number of EC2 instances"
#   type        = number
#   default     = 2
# }

variable "instances" {

  description = "Configuration for EC2 instances"

  type = map(object({
    instance_type    = string
    root_volume_size = number
  }))

  default = {
    application = {
      instance_type    = "t3.micro"
      root_volume_size = 20
    }

    sonarqube = {
      instance_type    = "t3.medium"
      root_volume_size = 30
    }
  }
}

variable "key_name" {
  description = "Existing EC2 key pair name"
  type        = string
  default     = null
  nullable    = true
}

variable "ssh_allowed_cidr" {
  description = "CIDR allowed for SSH"
  type        = string
  default     = "0.0.0.0/0"
}

variable "s3_bucket_name" {
  description = "Globally unique S3 bucket name"
  type        = string
}

variable "s3_force_destroy" {
  description = "Allow deletion of non-empty S3 bucket"
  type        = bool
  default     = false
}

variable "dynamodb_table_name" {
  description = "DynamoDB table name"
  type        = string
}

variable "github_owner" {
  description = "GitHub username or organization"
  type        = string
}

variable "github_repository" {
  description = "GitHub repository name"
  type        = string
}