# EC2 SECURITY GROUP

resource "aws_security_group" "ec2" {

  name_prefix = "${local.resource_prefix}-ec2-sg-"

  description = "Security group for Terraform EC2 instances"

  vpc_id = var.vpc_id

  # SSH access
  ingress {
    description = "Allow SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"

    cidr_blocks = [var.ssh_allowed_cidr]
  }

  # HTTP access
  ingress {
    description = "Allow HTTP access"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"

    cidr_blocks = ["0.0.0.0/0"]
  }

  # SonarQube access
  ingress {
    description = "SonarQube"
    from_port   = 9000
    to_port     = 9000
    protocol    = "tcp"

    cidr_blocks = [var.ssh_allowed_cidr]
  }

  # Application NodePort
  ingress {
    description = "Application NodePort"
    from_port   = 30080
    to_port     = 30080
    protocol    = "tcp"

    cidr_blocks = [var.ssh_allowed_cidr]
  }

  # Outbound access
  egress {
    description = "Allow outbound connections"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"

    cidr_blocks = ["0.0.0.0/0"]
  }

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name        = "${local.resource_prefix}-ec2-sg"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
# aws key-pair #

resource "aws_key_pair" "demo_key" {
  key_name   = var.key_name
  public_key = file("${path.module}/key/demo-key.pub")

  tags = {
    Name        = var.key_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# EC2 Instance

# ==========================================================
# EC2 INSTANCES
# APPLICATION + SONARQUBE
# ==========================================================

resource "aws_instance" "web" {

  for_each = var.instances

  ami           = var.ami_id
  instance_type = each.value.instance_type

  key_name = aws_key_pair.demo_key.key_name

  subnet_id = var.subnet_id

  vpc_security_group_ids = [
    aws_security_group.ec2.id
  ]

  associate_public_ip_address = true

  # Different user data for each server
  user_data = file(
    each.key == "application"
    ? "${path.module}/app-user-data.sh"
    : "${path.module}/sonarqube-user-data.sh"
  )

  user_data_replace_on_change = true

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_type = "gp3"

    volume_size = each.value.root_volume_size

    encrypted = true

    delete_on_termination = true
  }

  tags = {
    Name        = "${local.resource_prefix}-${each.key}-server"
    Role        = each.key
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}


# resource "aws_instance" "web" {
#   count = var.instance_count

#   ami= var.ami_id  
#   instance_type = var.instance_type
#   # key_name      = var.key_name

#   key_name = aws_key_pair.demo_key.key_name

#   subnet_id = var.subnet_id

#   vpc_security_group_ids = [
#     aws_security_group.ec2.id
#   ]

#   associate_public_ip_address = true

#   user_data = file("${path.module}/user-data.sh")

#   user_data_replace_on_change = true

#   metadata_options {
#     http_endpoint = "enabled"
#     http_tokens   = "required"
#   }

#   root_block_device {
#     volume_type = "gp3"
#     volume_size = var.root_volume_size

#     encrypted = true

#     delete_on_termination = true
#   }

#   tags = {
#     Name = "${local.resource_prefix}-ec2-${count.index + 1}"
#   }
# }

# S3 bucket....#

resource "aws_s3_bucket" "application" {
  bucket        = var.s3_bucket_name
  force_destroy = false

  tags = {
    Name        = var.s3_bucket_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# S3 bucket versioning

resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = aws_s3_bucket.application.id

  versioning_configuration {
    status = "Enabled"
  }
}

# ECR Repository #

resource "aws_ecr_repository" "python_app" {

  name                 = "python-flask-app"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name        = "python-flask-app"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}

############################################
# EKS CLUSTER
############################################

resource "aws_eks_cluster" "demo_cluster" {
  name     = var.eks_cluster_name
  role_arn = aws_iam_role.eks_cluster_role.arn

  access_config {
    authentication_mode                         = "API_AND_CONFIG_MAP"
    bootstrap_cluster_creator_admin_permissions = true
  }

  vpc_config {
    subnet_ids = data.aws_subnets.default.ids

    endpoint_private_access = true
    endpoint_public_access  = true

    # Hands-on setup only.
    # Restrict this CIDR later for production.
    public_access_cidrs = ["0.0.0.0/0"]
  }

  tags = {
    Name        = var.eks_cluster_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster_policy
  ]
}

############################################
# EKS MANAGED NODE GROUP
############################################

resource "aws_eks_node_group" "application_nodes" {
  cluster_name    = aws_eks_cluster.demo_cluster.name
  node_group_name = var.eks_node_group_name
  node_role_arn   = aws_iam_role.eks_node_role.arn

  subnet_ids = data.aws_subnets.default.ids

  instance_types = [var.eks_node_instance_type]
  capacity_type  = var.eks_capacity_type
  disk_size      = var.eks_node_disk_size

  scaling_config {
    desired_size = var.eks_desired_size
    min_size     = var.eks_min_size
    max_size     = var.eks_max_size
  }

  update_config {
    max_unavailable = 1
  }

  labels = {
    role        = "application"
    environment = var.environment
  }

  tags = {
    Name        = "${var.eks_cluster_name}-application-node"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_worker_node_policy,
    aws_iam_role_policy_attachment.eks_ecr_pull_policy,
    aws_iam_role_policy_attachment.eks_cni_policy
  ]
}