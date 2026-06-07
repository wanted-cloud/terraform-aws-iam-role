/*
 * # wanted-cloud/terraform-aws-iam-role
 *
 * Terraform building block managing an AWS IAM role with trust policy and managed-policy attachments.
 */

resource "aws_iam_role" "this" {
  name                  = var.name
  name_prefix           = var.name_prefix
  path                  = var.path
  description           = var.description
  assume_role_policy    = var.assume_role_policy
  permissions_boundary  = var.permissions_boundary
  max_session_duration  = var.max_session_duration
  force_detach_policies = var.force_detach_policies

  tags = merge(local.metadata.tags, var.tags)

  # NOTE: Do NOT set `inline_policy` or `managed_policy_arns` on this resource
  # block. Both are deprecated arguments on `aws_iam_role` (v5.x provider) and
  # both CONFLICT with the standalone `aws_iam_role_policy_attachment`
  # resources declared below — mixing the two patterns produces perpetual
  # diffs. For inline policies, author a customer-managed policy via
  # `terraform-aws-iam-policy` and attach via var.managed_policy_arns.

  # NOTE: `aws_iam_role` does not expose a `timeouts {}` block in the AWS
  # provider schema (v5.x) — verified via `terraform providers schema -json`.
  # Resource-type-keyed timeout overrides remain surfaced through
  # var.metadata.resource_timeouts for cross-module consistency but cannot be
  # wired on this resource.
}

resource "aws_iam_role_policy_attachment" "this" {
  for_each = var.managed_policy_arns

  role       = aws_iam_role.this.name
  policy_arn = each.value

  # NOTE: `aws_iam_role_policy_attachment` exposes neither `tags` nor a
  # `timeouts {}` block in the AWS provider schema (v5.x) — verified via
  # `terraform providers schema -json`. The for_each key is the ARN itself,
  # so the state address (e.g. `module.role.aws_iam_role_policy_attachment.this["arn:aws:iam::aws:policy/AWSLambdaBasicExecutionRole"]`)
  # is human-readable and stable across plans.
}
