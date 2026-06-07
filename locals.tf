locals {
  // Here you can define module metadata
  definitions = {
    tags = {
      ManagedBy             = "Terraform"
      "wanted-cloud:module" = "terraform-aws-iam-role"
      "wanted-cloud:tier"   = "T2.02"
    }
    validator_expressions = {
      // AWS IAM Role resource
      // IAM role names: 1-64 chars (NOT 128 like policies!), charset per AWS
      // docs is [\w+=,.@-] (alphanumerics, underscore, plus, equals, comma,
      // period, at, hyphen). Easy to overrun with composite names like
      // ${env}-${app}-${component}-role.
      aws_iam_role_name = "^[\\w+=,.@-]{1,64}$"
      // IAM role name_prefix: same charset, capped at 32 chars (AWS reserves
      // 32 chars for the random suffix to keep the final name <= 64).
      aws_iam_role_name_prefix = "^[\\w+=,.@-]{1,32}$"
      // IAM path must start AND end with `/` and contain only IAM-safe chars
      // between segments. Default root path is "/".
      aws_iam_role_path = "^/([\\w+=,.@-]+/)*$"
      // IAM role description length limit (chars).
      aws_iam_role_description = "1000"
      // AWS hard limit on trust (assume-role) policy size (chars, whitespace-
      // removed). Note: DIFFERENT from the 6144-char identity-policy limit.
      aws_iam_role_assume_role_policy_size = "2048"
      // IAM permissions boundary ARN must be a customer- or AWS-managed
      // policy ARN under the iam:: service.
      aws_iam_role_permissions_boundary_arn = "^arn:aws[a-zA-Z-]*:iam::[0-9]{12}:policy/.+$"
      // max_session_duration bounds: AWS hard min 3600s (1h), hard max
      // 43200s (12h). Default is 3600s.
      aws_iam_role_max_session_duration_min = "3600"
      aws_iam_role_max_session_duration_max = "43200"
      // Per-element ARN format for the managed_policy_arns set. Accepts BOTH
      // AWS-managed policies (`arn:aws:iam::aws:policy/...`) and customer-
      // managed policies (`arn:aws:iam::<12-digit-account>:policy/...`).
      aws_iam_role_managed_policy_arns_element = "^arn:aws[a-zA-Z-]*:iam::(aws|[0-9]{12}):policy/.+$"
      // Marker-only entry: the XOR(name, name_prefix) check is computed in
      // the variable validator condition directly; this key exists so the
      // error_message can be sourced from metadata like every other validator.
      aws_iam_role_name_xor = "xor"
      // Marker-only entry: JSON validity is checked via can(jsondecode(...)).
      aws_iam_role_assume_role_policy_json = "can-jsondecode"
    }
    validator_error_messages = {
      // AWS IAM Role resource
      aws_iam_role_name                        = "name must be 1-64 characters and contain only the IAM-allowed character set (alphanumerics + `_+=,.@-`). Note: IAM role names are capped at 64 chars (NOT 128 like IAM policies); composite names like '$${env}-$${app}-$${component}-role' hit this limit quickly."
      aws_iam_role_name_prefix                 = "name_prefix must be 1-32 characters and contain only the IAM-allowed character set (alphanumerics + `_+=,.@-`). AWS appends a 32-character random suffix to keep the final name within the 64-char ceiling."
      aws_iam_role_path                        = "path must start AND end with '/' and contain only the IAM-allowed character set (alphanumerics + `_+=,.@-`) between segments. Example: '/', '/service-role/', '/team/platform/'."
      aws_iam_role_description                 = "description must be 1000 characters or fewer."
      aws_iam_role_assume_role_policy_size     = "assume_role_policy (trust policy) must be 2048 characters or fewer after whitespace removal (AWS hard limit on trust policies — note this is DIFFERENT from the 6144-char limit on identity policies). Use jsonencode(...) or the aws_iam_policy_document data source to keep documents compact."
      aws_iam_role_assume_role_policy_json     = "assume_role_policy must be a valid JSON string. Use jsonencode(...) or the aws_iam_policy_document data source to build it."
      aws_iam_role_permissions_boundary        = "permissions_boundary must be a valid IAM policy ARN of the form 'arn:aws:iam::<12-digit-account-id>:policy/<path><name>'."
      aws_iam_role_max_session_duration        = "max_session_duration must be between 3600 (1 hour) and 43200 (12 hours) seconds inclusive. Default is 3600. Federation flows commonly need 4-12h."
      aws_iam_role_managed_policy_arns_element = "every entry in managed_policy_arns must be a valid IAM policy ARN of the form 'arn:aws:iam::aws:policy/<name>' (AWS-managed) or 'arn:aws:iam::<12-digit-account-id>:policy/<path><name>' (customer-managed)."
      aws_iam_role_name_xor                    = "Exactly one of var.name or var.name_prefix must be set (they are mutually exclusive)."
    }
  }
}
