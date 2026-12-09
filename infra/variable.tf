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

############################################
# EKS VARIABLES
############################################

variable "eks_cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
  default     = "dev-eks-cluster"
}

variable "eks_node_group_name" {
  description = "Name of the EKS managed node group"
  type        = string
  default     = "dev-application-nodes"
}

variable "eks_node_instance_type" {
  description = "EC2 instance type used by EKS worker nodes"
  type        = string
  default     = "t3.medium"
}

variable "eks_capacity_type" {
  description = "Capacity type for EKS nodes: ON_DEMAND or SPOT"
  type        = string
  default     = "ON_DEMAND"

  validation {
    condition = contains(
      ["ON_DEMAND", "SPOT"],
      var.eks_capacity_type
    )

    error_message = "eks_capacity_type must be ON_DEMAND or SPOT."
  }
}

variable "eks_node_disk_size" {
  description = "Worker-node disk size in GiB"
  type        = number
  default     = 20
}

variable "eks_desired_size" {
  description = "Desired number of EKS worker nodes"
  type        = number
  default     = 2
}

variable "eks_min_size" {
  description = "Minimum number of EKS worker nodes"
  type        = number
  default     = 1
}

variable "eks_max_size" {
  description = "Maximum number of EKS worker nodes"
  type        = number
  default     = 3
}

# variable "eks_public_access_cidrs" {
#   description = "Allowed CIDR ranges for the EKS public API endpoint"
#   type        = list(string)
# }