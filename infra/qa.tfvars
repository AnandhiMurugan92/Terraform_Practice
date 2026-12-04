aws_region = "us-east-1"

project_name = "terraform-demo"
environment  = "dev"

# Existing AWS resources provided by your sandbox/account
vpc_id    = "vpc-05a8d76cfeecbdf3b"
subnet_id = "subnet-0035e36d0026b9b7f"

# Allowed AMI in your environment
 ami_id = "ami-02fffd5f990bcc920"

# EC2
instance_count = 2
instance_type  = "t3.micro"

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