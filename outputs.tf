output "id" {
  description = "IAM role id. For IAM roles this is the same value as `name` (AWS uses the role name as its primary identifier). Use `arn` for cross-service references."
  value       = aws_iam_role.this.id
}

output "arn" {
  description = "ARN of the IAM role (format: `arn:aws:iam::<account-id>:role[/<path>]<name>`). The canonical reference for AssumeRole calls, trust policy `Principal` blocks, and cross-account/cross-service wiring."
  value       = aws_iam_role.this.arn
}

output "name" {
  description = "Resolved IAM role name. When var.name_prefix is used, AWS appends a 32-character random suffix and the final name is only known after apply — read it from this output."
  value       = aws_iam_role.this.name
}

output "unique_id" {
  description = "IAM-internal stable identifier (format: `AROA...`). Distinct from `name` and `arn` — survives renames in some IAM tooling and is the value that appears in CloudTrail records when the role is assumed. Surfaced for audit/log correlation; most consumers should use `arn` or `name` for wiring."
  value       = aws_iam_role.this.unique_id
}

output "path" {
  description = "IAM path of the role. Pass-through of var.path, useful when downstream resources need to reconstruct the role's full name (path + name)."
  value       = aws_iam_role.this.path
}

output "assume_role_policy" {
  description = "Trust policy document as stored by AWS. Pass-through of var.assume_role_policy, normalized by the provider (whitespace stripped, key order canonicalized)."
  value       = aws_iam_role.this.assume_role_policy
}

output "tags_all" {
  description = "Full tag set on the role, including any provider-level default tags inherited from the AWS provider's `default_tags` block. Use this output (not var.tags) when asserting the effective tag state, e.g. in org-level tag-policy compliance checks."
  value       = aws_iam_role.this.tags_all
}

output "attached_policy_arns" {
  description = "Flat list of managed-policy ARNs currently attached to the role via this module's `aws_iam_role_policy_attachment` resources. Useful for downstream assertions and for piping into audit tooling. Does NOT include policies attached out-of-band (e.g. via the console or a sibling stack)."
  value       = [for a in aws_iam_role_policy_attachment.this : a.policy_arn]
}
