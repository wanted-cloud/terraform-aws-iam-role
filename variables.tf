variable "name" {
  description = "Friendly name of the IAM role. 1-64 characters from the IAM-allowed charset (alphanumerics + `_+=,.@-`). Mutually exclusive with var.name_prefix — exactly one of the two must be set. Changing this value forces replacement (which destroys the role and detaches every attached policy)."
  type        = string
  default     = null

  validation {
    condition     = var.name == null || can(regex(local.metadata.validator_expressions["aws_iam_role_name"], var.name == null ? "" : var.name))
    error_message = local.metadata.validator_error_messages["aws_iam_role_name"]
  }
}

variable "name_prefix" {
  description = "Prefix used by AWS to generate a unique role name. 1-32 characters from the IAM-allowed charset (alphanumerics + `_+=,.@-`); AWS appends a 32-character random suffix to keep the final name within the 64-char IAM role-name ceiling. Mutually exclusive with var.name — exactly one of the two must be set."
  type        = string
  default     = null

  validation {
    condition     = var.name_prefix == null || can(regex(local.metadata.validator_expressions["aws_iam_role_name_prefix"], var.name_prefix == null ? "" : var.name_prefix))
    error_message = local.metadata.validator_error_messages["aws_iam_role_name_prefix"]
  }

  # Cross-variable XOR check: exactly one of name / name_prefix must be set.
  # The condition is computed inline; the human-readable message is sourced
  # from metadata under the marker key `aws_iam_role_name_xor`.
  validation {
    condition     = (var.name == null) != (var.name_prefix == null)
    error_message = local.metadata.validator_error_messages["aws_iam_role_name_xor"]
  }
}

variable "path" {
  description = "IAM path prefix for the role. Must start AND end with `/`. Defaults to the root path `/`. Useful for grouping roles under a logical namespace (e.g. `/service-role/`, `/team/platform/`). Changing this value forces replacement."
  type        = string
  default     = "/"

  validation {
    condition     = can(regex(local.metadata.validator_expressions["aws_iam_role_path"], var.path))
    error_message = local.metadata.validator_error_messages["aws_iam_role_path"]
  }
}

variable "description" {
  description = "Human-readable description of the role. 1000 characters or fewer. Unlike the IAM-policy description, the role description CAN be updated in place — no replacement is required."
  type        = string
  default     = null

  validation {
    condition     = var.description == null || length(var.description == null ? "" : var.description) <= tonumber(local.metadata.validator_expressions["aws_iam_role_description"])
    error_message = local.metadata.validator_error_messages["aws_iam_role_description"]
  }
}

variable "assume_role_policy" {
  description = "Trust policy document (a.k.a. assume-role policy) as a JSON string. Defines which principals are allowed to assume this role and under which conditions. Typically built via `jsonencode({...})` or the `aws_iam_policy_document` data source. Must be valid JSON and must not exceed 2048 characters after whitespace removal (AWS hard limit on TRUST policies — this is DIFFERENT from the 6144-char limit that applies to identity policies in `terraform-aws-iam-policy`)."
  type        = string

  validation {
    condition     = can(jsondecode(var.assume_role_policy))
    error_message = local.metadata.validator_error_messages["aws_iam_role_assume_role_policy_json"]
  }

  validation {
    condition     = length(replace(var.assume_role_policy, "/\\s/", "")) <= tonumber(local.metadata.validator_expressions["aws_iam_role_assume_role_policy_size"])
    error_message = local.metadata.validator_error_messages["aws_iam_role_assume_role_policy_size"]
  }
}

variable "permissions_boundary" {
  description = "ARN of an IAM managed policy used as the permissions boundary for the role. A permissions boundary is a SECOND layer of restriction — the effective permissions of the role are the INTERSECTION of its identity policies and the boundary. It does NOT grant permissions on its own. Common consumer confusion — read https://docs.aws.amazon.com/IAM/latest/UserGuide/access_policies_boundaries.html before setting."
  type        = string
  default     = null

  validation {
    condition     = var.permissions_boundary == null || can(regex(local.metadata.validator_expressions["aws_iam_role_permissions_boundary_arn"], var.permissions_boundary == null ? "" : var.permissions_boundary))
    error_message = local.metadata.validator_error_messages["aws_iam_role_permissions_boundary"]
  }
}

variable "max_session_duration" {
  description = "Maximum session duration (in seconds) for sessions assumed for this role. AWS bounds: 3600 (1 hour, the default) to 43200 (12 hours). Federation flows commonly need 4-12h sessions; standard service roles are fine on the 1h default."
  type        = number
  default     = 3600

  validation {
    condition     = var.max_session_duration >= tonumber(local.metadata.validator_expressions["aws_iam_role_max_session_duration_min"]) && var.max_session_duration <= tonumber(local.metadata.validator_expressions["aws_iam_role_max_session_duration_max"])
    error_message = local.metadata.validator_error_messages["aws_iam_role_max_session_duration"]
  }
}

variable "force_detach_policies" {
  description = "Whether to force-detach any policies attached to the role before destroying it. Default false. Setting true bypasses a safety check that prevents accidental destruction of in-use roles — flip to true consciously, typically only in ephemeral / sandbox environments where you accept the blast radius."
  type        = bool
  default     = false
}

variable "managed_policy_arns" {
  description = "Set of managed-policy ARNs (AWS-managed OR customer-managed) to attach to the role via standalone `aws_iam_role_policy_attachment` resources. Each entry must be a valid IAM policy ARN. Pass the `arn` output of `terraform-aws-iam-policy` here to compose customer-managed policies into this role. The module does NOT set the deprecated `managed_policy_arns` argument on the role resource itself — mixing the two patterns causes perpetual diffs."
  type        = set(string)
  default     = []

  validation {
    condition     = alltrue([for arn in var.managed_policy_arns : can(regex(local.metadata.validator_expressions["aws_iam_role_managed_policy_arns_element"], arn))])
    error_message = local.metadata.validator_error_messages["aws_iam_role_managed_policy_arns_element"]
  }
}

variable "tags" {
  description = "Tags applied to the IAM role. Merged with module-level wanted-cloud:* tags (lower precedence) — caller tags win on key conflict. The `aws_iam_role_policy_attachment` resource is not taggable, so attachments inherit no tags."
  type        = map(string)
  default     = {}
}
