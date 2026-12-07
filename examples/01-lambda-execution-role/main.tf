terraform {
  required_version = ">= 1.9"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.100.0"
    }
  }
}

# Minimal example: a Lambda execution role. The trust policy is built via the
# `aws_iam_policy_document` data source (canonical wanted-cloud pattern) and
# allows the Lambda service principal to AssumeRole. A single AWS-managed
# policy (`AWSLambdaBasicExecutionRole`) is attached to grant the role the
# minimum CloudWatch Logs permissions every Lambda function needs.
data "aws_iam_policy_document" "lambda_trust" {
  statement {
    sid     = "AllowLambdaServiceAssumeRole"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

module "role" {
  source = "../.."

  name        = "LambdaBasicExecutionExample"
  description = "Execution role for example Lambda functions — grants CloudWatch Logs only."

  assume_role_policy = data.aws_iam_policy_document.lambda_trust.json

  managed_policy_arns = toset([
    "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole",
  ])

  tags = {
    Environment = "shared"
    Owner       = "platform-team"
    Service     = "lambda"
  }
}
