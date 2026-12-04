
output "ec2_instance_ids" {
  description = "IDs of the created EC2 instances"
  value       = aws_instance.web[*].id
}

output "ec2_instance_names" {
  description = "Names of the created EC2 instances"
  value       = aws_instance.web[*].tags["Name"]
}

output "ec2_instance_states" {
  description = "Current states of the EC2 instances"
  value       = aws_instance.web[*].instance_state
}

output "ec2_public_ips" {
  description = "Public IP addresses of the EC2 instances"
  value       = aws_instance.web[*].public_ip
}

output "ec2_private_ips" {
  description = "Private IP addresses of the EC2 instances"
  value       = aws_instance.web[*].private_ip
}

output "ec2_public_dns" {
  description = "Public DNS names of the EC2 instances"
  value       = aws_instance.web[*].public_dns
}

output "application_urls" {
  description = "HTTP URLs for the EC2 applications"

  value = [
    for instance in aws_instance.web :
    "http://${instance.public_ip}"
  ]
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

output "dynamodb_table_name" {
  description = "Name of the DynamoDB table"
  value       = aws_dynamodb_table.application.name
}

output "dynamodb_table_arn" {
  description = "ARN of the DynamoDB table"
  value       = aws_dynamodb_table.application.arn
}

output "ecr_repository_url" {
  description = "ECR repository URL"
  value = aws_ecr_repository.python_app.repository_url
}

output "github_actions_role_arn" {
  description = "IAM role ARN used by GitHub Actions"
  value = aws_iam_role.github_actions.arn
}