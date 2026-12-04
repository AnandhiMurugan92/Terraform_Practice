resource "aws_ecr_repository" "python_app" {

  name                 = "python-flask-app"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name        = "python-flask-app"
    Environment = "dev"
  }
}