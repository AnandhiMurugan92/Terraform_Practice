aws_region = "us-east-1"

project_name = "terraform-demo"
environment  = "dev"

# Existing AWS resources provided by your sandbox/account
vpc_id    = "vpc-00e1cab22ed2b95f7"
subnet_id = "subnet-065502d6c8c9e2fa1"

# Allowed AMI in your environment
ami_id = "ami-02fffd5f990bcc920"

# EC2
# instance_count = 2
# instance_type  = "t3.micro"

instances = {

  application = {
    instance_type    = "t3.micro"
    root_volume_size = 20
  }

  sonarqube = {
    instance_type    = "t3.medium"
    root_volume_size = 30
  }
}

# Keep null if you don't have a key pair
key_name = "demo-key"

ssh_allowed_cidr = "0.0.0.0/0"

root_volume_size = 10

# S3 bucket names must be globally unique
s3_bucket_name = "anandhi-terraform-demo-123456"

s3_force_destroy = false

# DynamoDB
dynamodb_table_name = "application-data"

# Github authentication

github_owner      = "anandhimurugan"
github_repository = "python-flask-app"

# EKS Cluster

eks_cluster_name       = "dev-eks-cluster"
eks_node_group_name    = "dev-application-nodes"
eks_node_instance_type = "t3.medium"
eks_capacity_type      = "ON_DEMAND"
eks_node_disk_size     = 20

eks_desired_size = 2
eks_min_size     = 1
eks_max_size     = 3

# eks_public_access_cidrs = ["YOUR_PUBLIC_IP/32"]