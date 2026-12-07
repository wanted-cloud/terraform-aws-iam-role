terraform {
  required_version = ">= 1.9"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.100.0"
    }
  }
}

# Realistic example: an EC2 instance role that needs to read from a specific
# S3 bucket plus the CloudWatch Agent and SSM AWS-managed policies, all
# scoped down by a permissions boundary. This demonstrates the canonical
# T2.01 + T2.02 composition story:
#
#   terraform-aws-iam-policy (T2.01) → customer-managed S3 policy
#                ↓ arn output
#   terraform-aws-iam-role (T2.02)  → role with managed-policy attachments
#
# The S3 policy artifact is created via the sibling module pulled from git;
# its ARN is passed straight into this module's managed_policy_arns set
# alongside two AWS-managed policies.

# --- Trust policy: EC2 service principal -----------------------------------
data "aws_iam_policy_document" "ec2_trust" {
  statement {
    sid     = "AllowEC2ServiceAssumeRole"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

# --- Identity policy: scoped S3 read --------------------------------------
data "aws_iam_policy_document" "app_s3_read" {
  statement {
    sid    = "ReadAppBucket"
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:ListBucket",
    ]

    resources = [
      "arn:aws:s3:::example-app-config-bucket",
      "arn:aws:s3:::example-app-config-bucket/*",
    ]
  }
}

module "s3_policy" {
  source = "git::https://github.com/wanted-cloud/terraform-aws-iam-policy.git?ref=main"

  name        = "ExampleAppS3Read"
  path        = "/service-role/"
  description = "Read-only access to the example-app-config-bucket S3 bucket."

  policy = data.aws_iam_policy_document.app_s3_read.json

  tags = {
    Environment = "shared"
    Owner       = "platform-team"
    Service     = "ec2-app"
  }
}

# --- Role with composed attachments + permissions boundary ----------------
module "role" {
  source = "../.."

  name        = "ExampleAppInstanceRole"
  path        = "/service-role/"
  description = "Instance role for the example application — S3 config read + observability stack."

  assume_role_policy = data.aws_iam_policy_document.ec2_trust.json

  # Permissions boundary is a SECOND restriction layer (intersection with
  # identity policies), not an additive grant. Replace this placeholder ARN
  # with your org's actual boundary policy.
  permissions_boundary = "arn:aws:iam::123456789012:policy/OrgWideDeveloperBoundary"

  # 2-hour sessions — long enough for batch jobs, short enough to keep
  # credential exposure bounded.
  max_session_duration = 7200

  managed_policy_arns = toset([
    module.s3_policy.arn,
    "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy",
    "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore",
  ])

  tags = {
    Environment = "shared"
    Owner       = "platform-team"
    Service     = "ec2-app"
  }
}
