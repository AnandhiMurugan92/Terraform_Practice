# GitHub OIDC + IAM role

# GitHub identity provider:

resource "aws_iam_openid_connect_provider" "github" {

  url = "https://token.actions.githubusercontent.com"

  client_id_list = [
    "sts.amazonaws.com"
  ]
}

# Trust policy -- it limits which GitHub repository/branch can assume AWS role

data "aws_iam_policy_document" "github_actions_assume_role" {

  statement {

    effect = "Allow"

    actions = [
      "sts:AssumeRoleWithWebIdentity"
    ]

    principals {
      type = "Federated"

      identifiers = [
        aws_iam_openid_connect_provider.github.arn
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"

      values = [
        "sts.amazonaws.com"
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"

      values = [
        "repo:${var.github_owner}/${var.github_repository}:ref:refs/heads/main"
      ]
    }
  }
}

# IAM role

resource "aws_iam_role" "github_actions" {

  name = "github-actions-ecr-role"

  assume_role_policy = data.aws_iam_policy_document.github_actions_assume_role.json

  tags = {
    Name = "github-actions-ecr-role"
  }
}

# Give the role permission to push to ECR -- these layer-upload and image-push permissions 
# for pushing to a private ECR repository

data "aws_iam_policy_document" "ecr_push" {

  statement {

    effect = "Allow"

    actions = [
      "ecr:GetAuthorizationToken"
    ]

    resources = ["*"]
  }

  statement {

    effect = "Allow"

    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:GetDownloadUrlForLayer",
      "ecr:BatchGetImage",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:PutImage"
    ]

    resources = [
      aws_ecr_repository.python_app.arn
    ]
  }
}

# IAM policy

resource "aws_iam_policy" "ecr_push" {

  name = "github-actions-ecr-push"

  description = "Allow GitHub Actions to push Docker images to ECR"

  policy = data.aws_iam_policy_document.ecr_push.json
}

# Attach the policy to the GitHub role

resource "aws_iam_role_policy_attachment" "ecr_push" {

  role = aws_iam_role.github_actions.name

  policy_arn = aws_iam_policy.ecr_push.arn
}