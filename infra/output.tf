output "ec2_instance_ids" {
  description = "IDs of the created EC2 instances"

  value = {
    for name, instance in aws_instance.web :
    name => instance.id
  }
}

output "ec2_instance_names" {
  description = "Names of the created EC2 instances"

  value = {
    for name, instance in aws_instance.web :
    name => instance.tags["Name"]
  }
}

output "ec2_instance_states" {
  description = "Current states of the EC2 instances"

  value = {
    for name, instance in aws_instance.web :
    name => instance.instance_state
  }
}

output "ec2_public_ips" {
  description = "Public IP addresses of the EC2 instances"

  value = {
    for name, instance in aws_instance.web :
    name => instance.public_ip
  }
}

output "application_public_ip" {
  description = "Public IP address of the application server"

  value = aws_instance.web["application"].public_ip
}

output "sonarqube_public_ip" {
  description = "Public IP address of the SonarQube server"

  value = aws_instance.web["sonarqube"].public_ip
}

output "sonarqube_url" {
  description = "URL of the SonarQube server"

  value = "http://${aws_instance.web["sonarqube"].public_ip}:9000"
}

output "ec2_private_ips" {
  description = "Private IP addresses of the EC2 instances"

  value = {
    for name, instance in aws_instance.web :
    name => instance.private_ip
  }
}

output "ec2_public_dns" {
  description = "Public DNS names of the EC2 instances"

  value = {
    for name, instance in aws_instance.web :
    name => instance.public_dns
  }
}

output "application_urls" {
  description = "HTTP URLs for the EC2 instances"

  value = {
    for name, instance in aws_instance.web :
    name => "http://${instance.public_ip}"
  }
}

output "ami_id_used" {
  description = "AMI ID used to create the EC2 instances"
  value       = var.ami_id
}

output "vpc_id_used" {
  description = "VPC ID used by the security group"
  value       = var.vpc_id
}

output "subnet_id_used" {
  description = "Subnet ID used by the EC2 instances"
  value       = var.subnet_id
}

output "security_group_id" {
  description = "ID of the EC2 security group"
  value       = aws_security_group.ec2.id
}

output "s3_bucket_name" {
  description = "Name of the S3 bucket"
  value       = aws_s3_bucket.application.bucket
}

output "s3_bucket_arn" {
  description = "ARN of the S3 bucket"
  value       = aws_s3_bucket.application.arn
}

# output "dynamodb_table_name" {
#   description = "Name of the DynamoDB table"
#   value       = aws_dynamodb_table.application.name
# }

# output "dynamodb_table_arn" {
#   description = "ARN of the DynamoDB table"
#   value       = aws_dynamodb_table.application.arn
# }

output "ecr_repository_url" {
  description = "ECR repository URL"
  value       = aws_ecr_repository.python_app.repository_url
}

output "github_actions_role_arn" {
  description = "IAM role ARN used by GitHub Actions"
  value       = aws_iam_role.github_actions.arn
}

############################################
# EKS OUTPUTS
############################################

output "eks_cluster_name" {
  description = "Name of the EKS cluster"
  value       = aws_eks_cluster.demo_cluster.name
}

output "eks_cluster_endpoint" {
  description = "EKS Kubernetes API endpoint"
  value       = aws_eks_cluster.demo_cluster.endpoint
}

output "eks_cluster_arn" {
  description = "ARN of the EKS cluster"
  value       = aws_eks_cluster.demo_cluster.arn
}

output "eks_cluster_status" {
  description = "Status of the EKS cluster"
  value       = aws_eks_cluster.demo_cluster.status
}

output "eks_node_group_name" {
  description = "Name of the EKS managed node group"
  value       = aws_eks_node_group.application_nodes.node_group_name
}

output "eks_node_group_status" {
  description = "Status of the EKS managed node group"
  value       = aws_eks_node_group.application_nodes.status
}

output "update_kubeconfig_command" {
  description = "Command used to configure kubectl"
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${aws_eks_cluster.demo_cluster.name}"
}