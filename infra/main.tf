# Security group #

resource "aws_security_group" "ec2" {
  name_prefix = "${local.resource_prefix}-ec2-sg-"
  description = "Security group for Terraform EC2 instances"
  # vpc_id      = data.aws_vpc.default.id
  vpc_id = var.vpc_id

  ingress {
    description = "Allow SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_allowed_cidr]
  }

  ingress {
    description = "Allow HTTP access"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound connections"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = "${local.resource_prefix}-ec2-sg"
  }
}

# aws key-pair #

resource "aws_key_pair" "demo_key" {
  key_name   = var.key_name
  public_key = file("${path.module}/key/demo-key.pub")

  tags = {
    Name        = var.key_name
    Environment = var.environment
  }
}

# EC2 Instance

resource "aws_instance" "web" {
  count = var.instance_count

  ami= var.ami_id  
  instance_type = var.instance_type
  # key_name      = var.key_name

  key_name = aws_key_pair.demo_key.key_name

  subnet_id = var.subnet_id

  vpc_security_group_ids = [
    aws_security_group.ec2.id
  ]

  associate_public_ip_address = true

  user_data = file("${path.module}/user-data.sh")

  user_data_replace_on_change = true

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = var.root_volume_size

    encrypted = true

    delete_on_termination = true
  }

  tags = {
    Name = "${local.resource_prefix}-ec2-${count.index + 1}"
  }
}

# S3 bucket....#

resource "aws_s3_bucket" "application" {
  bucket        = var.s3_bucket_name
  force_destroy = false

  tags = {
    Name        = var.s3_bucket_name
    Environment = var.environment
  }
}

# dynamo db table #

resource "aws_dynamodb_table" "application" {
  name         = var.dynamodb_table_name
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }

  tags = {
    Name        = var.dynamodb_table_name
    Environment = var.environment
  }
}