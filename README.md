<!-- BEGIN_TF_DOCS -->
# wanted-cloud/terraform-aws-iam-role

Terraform building block managing an AWS IAM role with trust policy and managed-policy attachments.

## Table of contents

- [Requirements](#requirements)
- [Providers](#providers)
- [Variables](#inputs)
- [Outputs](#outputs)
- [Resources](#resources)
- [Usage](#usage)
- [Importing existing resources](#importing-existing-resources)
- [Gotchas](#gotchas)
- [Contributing](#contributing)

## Requirements

The following requirements are needed by this module:

- <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) (>= 1.9)

- <a name="requirement_aws"></a> [aws](#requirement\_aws) (5.100.0)

## Providers

The following providers are used by this module:

- <a name="provider_aws"></a> [aws](#provider\_aws) (5.100.0)

## Required Inputs

The following input variables are required:

### <a name="input_assume_role_policy"></a> [assume\_role\_policy](#input\_assume\_role\_policy)

Description: Trust policy document (a.k.a. assume-role policy) as a JSON string. Defines which principals are allowed to assume this role and under which conditions. Typically built via `jsonencode({...})` or the `aws_iam_policy_document` data source. Must be valid JSON and must not exceed 2048 characters after whitespace removal (AWS hard limit on TRUST policies — this is DIFFERENT from the 6144-char limit that applies to identity policies in `terraform-aws-iam-policy`).

Type: `string`

## Optional Inputs

The following input variables are optional (have default values):

### <a name="input_description"></a> [description](#input\_description)

Description: Human-readable description of the role. 1000 characters or fewer. Unlike the IAM-policy description, the role description CAN be updated in place — no replacement is required.

Type: `string`

Default: `null`

### <a name="input_force_detach_policies"></a> [force\_detach\_policies](#input\_force\_detach\_policies)

Description: Whether to force-detach any policies attached to the role before destroying it. Default false. Setting true bypasses a safety check that prevents accidental destruction of in-use roles — flip to true consciously, typically only in ephemeral / sandbox environments where you accept the blast radius.

Type: `bool`

Default: `false`

### <a name="input_managed_policy_arns"></a> [managed\_policy\_arns](#input\_managed\_policy\_arns)

Description: Set of managed-policy ARNs (AWS-managed OR customer-managed) to attach to the role via standalone `aws_iam_role_policy_attachment` resources. Each entry must be a valid IAM policy ARN. Pass the `arn` output of `terraform-aws-iam-policy` here to compose customer-managed policies into this role. The module does NOT set the deprecated `managed_policy_arns` argument on the role resource itself — mixing the two patterns causes perpetual diffs.

Type: `set(string)`

Default: `[]`

### <a name="input_max_session_duration"></a> [max\_session\_duration](#input\_max\_session\_duration)

Description: Maximum session duration (in seconds) for sessions assumed for this role. AWS bounds: 3600 (1 hour, the default) to 43200 (12 hours). Federation flows commonly need 4-12h sessions; standard service roles are fine on the 1h default.

Type: `number`

Default: `3600`

### <a name="input_metadata"></a> [metadata](#input\_metadata)

Description: Metadata definitions for the module, this is optional construct allowing override of the module defaults defintions of validation expressions, error messages, resource timeouts and default tags.

Type:

```hcl
object({
    resource_timeouts = optional(
      map(
        object({
          create = optional(string, "30m")
          read   = optional(string, "5m")
          update = optional(string, "30m")
          delete = optional(string, "30m")
        })
      ), {}
    )
    tags                     = optional(map(string), {})
    validator_error_messages = optional(map(string), {})
    validator_expressions    = optional(map(string), {})
  })
```

Default: `{}`

### <a name="input_name"></a> [name](#input\_name)

Description: Friendly name of the IAM role. 1-64 characters from the IAM-allowed charset (alphanumerics + `_+=,.@-`). Mutually exclusive with var.name\_prefix — exactly one of the two must be set. Changing this value forces replacement (which destroys the role and detaches every attached policy).

Type: `string`

Default: `null`

### <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix)

Description: Prefix used by AWS to generate a unique role name. 1-32 characters from the IAM-allowed charset (alphanumerics + `_+=,.@-`); AWS appends a 32-character random suffix to keep the final name within the 64-char IAM role-name ceiling. Mutually exclusive with var.name — exactly one of the two must be set.

Type: `string`

Default: `null`

### <a name="input_path"></a> [path](#input\_path)

Description: IAM path prefix for the role. Must start AND end with `/`. Defaults to the root path `/`. Useful for grouping roles under a logical namespace (e.g. `/service-role/`, `/team/platform/`). Changing this value forces replacement.

Type: `string`

Default: `"/"`

### <a name="input_permissions_boundary"></a> [permissions\_boundary](#input\_permissions\_boundary)

Description: ARN of an IAM managed policy used as the permissions boundary for the role. A permissions boundary is a SECOND layer of restriction — the effective permissions of the role are the INTERSECTION of its identity policies and the boundary. It does NOT grant permissions on its own. Common consumer confusion — read https://docs.aws.amazon.com/IAM/latest/UserGuide/access_policies_boundaries.html before setting.

Type: `string`

Default: `null`

### <a name="input_tags"></a> [tags](#input\_tags)

Description: Tags applied to the IAM role. Merged with module-level wanted-cloud:* tags (lower precedence) — caller tags win on key conflict. The `aws_iam_role_policy_attachment` resource is not taggable, so attachments inherit no tags.

Type: `map(string)`

Default: `{}`

## Outputs

The following outputs are exported:

### <a name="output_arn"></a> [arn](#output\_arn)

Description: ARN of the IAM role (format: `arn:aws:iam::<account-id>:role[/<path>]<name>`). The canonical reference for AssumeRole calls, trust policy `Principal` blocks, and cross-account/cross-service wiring.

### <a name="output_assume_role_policy"></a> [assume\_role\_policy](#output\_assume\_role\_policy)

Description: Trust policy document as stored by AWS. Pass-through of var.assume\_role\_policy, normalized by the provider (whitespace stripped, key order canonicalized).

### <a name="output_attached_policy_arns"></a> [attached\_policy\_arns](#output\_attached\_policy\_arns)

Description: Flat list of managed-policy ARNs currently attached to the role via this module's `aws_iam_role_policy_attachment` resources. Useful for downstream assertions and for piping into audit tooling. Does NOT include policies attached out-of-band (e.g. via the console or a sibling stack).

### <a name="output_id"></a> [id](#output\_id)

Description: IAM role id. For IAM roles this is the same value as `name` (AWS uses the role name as its primary identifier). Use `arn` for cross-service references.

### <a name="output_name"></a> [name](#output\_name)

Description: Resolved IAM role name. When var.name\_prefix is used, AWS appends a 32-character random suffix and the final name is only known after apply — read it from this output.

### <a name="output_path"></a> [path](#output\_path)

Description: IAM path of the role. Pass-through of var.path, useful when downstream resources need to reconstruct the role's full name (path + name).

### <a name="output_tags_all"></a> [tags\_all](#output\_tags\_all)

Description: Full tag set on the role, including any provider-level default tags inherited from the AWS provider's `default_tags` block. Use this output (not var.tags) when asserting the effective tag state, e.g. in org-level tag-policy compliance checks.

### <a name="output_unique_id"></a> [unique\_id](#output\_unique\_id)

Description: IAM-internal stable identifier (format: `AROA...`). Distinct from `name` and `arn` — survives renames in some IAM tooling and is the value that appears in CloudTrail records when the role is assumed. Surfaced for audit/log correlation; most consumers should use `arn` or `name` for wiring.

## Resources

The following resources are used by this module:

- [aws_iam_role.this](https://registry.terraform.io/providers/hashicorp/aws/5.100.0/docs/resources/iam_role) (resource)
- [aws_iam_role_policy_attachment.this](https://registry.terraform.io/providers/hashicorp/aws/5.100.0/docs/resources/iam_role_policy_attachment) (resource)

## Usage

> For more detailed examples navigate to `examples` folder of this repository.

Module was also published via Terraform Registry and can be used as a module from the registry.

```hcl
data "aws_iam_policy_document" "trust" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

module "role" {
  source  = "wanted-cloud/iam-role/aws"
  version = "~> 0.1"

  name               = "LambdaExecutionExample"
  assume_role_policy = data.aws_iam_policy_document.trust.json

  managed_policy_arns = toset([
    "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole",
  ])
}
```

This module is intentionally a **single-role building block** — one
`aws_iam_role` per module instance, plus a `for_each`-driven set of
`aws_iam_role_policy_attachment` resources keyed by managed-policy ARN.
The N-to-1 mapping (declaring many roles) lives at the root / composition
layer: callers `for_each` the module or stamp explicit named instances.
The building block stays pure, so dependency inversion is preserved.

This module covers the IAM role + its managed-policy attachments only.
Inline policies are **deliberately out of scope** — the canonical
wanted-cloud pattern is to author every identity policy as a
customer-managed policy via [`terraform-aws-iam-policy`](https://github.com/wanted-cloud/terraform-aws-iam-policy)
(T2.01) and attach it through this module's `var.managed_policy_arns`.
That keeps every policy a first-class, addressable, importable resource
with its own ARN, version history, and reuse story across multiple roles.

### Minimal — a Lambda execution role with one AWS-managed policy

```hcl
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
```

### Composed — EC2 role with customer-managed S3 policy + permissions boundary

```hcl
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
```

## Importing existing resources

When an IAM role already exists in the account (it predates Terraform
management, or was created via the console / a different tool), import
the role AND each of its policy attachments before the first
`terraform apply`. The role and the attachments are separate Terraform
resources and must be imported separately.

Import the role itself — the import key is the role NAME, not the ARN:

```bash
terraform import 'module.role.aws_iam_role.this' role-name-here
```

Import each `aws_iam_role_policy_attachment` — the for_each key in this
module is the policy ARN, and the import id has the form
`<role-name>/<policy-arn>`:

```bash
terraform import \
  'module.role.aws_iam_role_policy_attachment.this["arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"]' \
  'role-name-here/arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole'
```

After import, run `terraform plan` and reconcile any drift on
`assume_role_policy`, `description`, `path`, `permissions_boundary`,
`max_session_duration`, `tags`, and the set of attached policies.

## Gotchas

Read these before applying in any account that matters.

| # | Gotcha | Mitigation |
|---|---|---|
| 1 | **Never set `managed_policy_arns` on the `aws_iam_role` resource directly** — this module uses standalone `aws_iam_role_policy_attachment` resources via `for_each`. The two patterns conflict in the AWS provider (v5.x): the inline argument is deprecated, and mixing it with the standalone resource produces perpetual diffs as each side tries to "own" the attachment set. | This module already enforces the correct pattern — pass managed-policy ARNs through `var.managed_policy_arns`. Do not add inline attachments at the root, and do not attach the same ARN out-of-band via the console or a sibling stack. |
| 2 | **2048-character hard limit on `assume_role_policy` (trust policy)** — AWS measures the size after whitespace removal. This is **DIFFERENT from the 6144-char limit on identity policies** in `terraform-aws-iam-policy` — trust policies have a quarter of the budget. Hand-formatted JSON can falsely report under-limit at plan and then fail at apply. | Build trust policies with `jsonencode({...})` or the `aws_iam_policy_document` data source — both emit whitespace-compact output. The module pre-validates trust-policy size at plan time using the same whitespace-removed measurement AWS uses. |
| 3 | **IAM role names are capped at 64 characters** — half the 128-char ceiling that applies to IAM policies. Composite names like `${env}-${app}-${component}-role` hit this limit quickly, especially in multi-region / multi-account setups where the env prefix is already long. | Pick `name` for stable, human-readable role names and budget the character count carefully. For one-of-many roles in a `for_each` composition, use `name_prefix` (capped at 32 chars — AWS reserves 32 for the random suffix) and read the resolved name from the `name` output. |
| 4 | **`name` and `name_prefix` are mutually exclusive** — exactly one must be set. The module enforces this with a cross-variable validator at plan time so the error surfaces before `terraform apply` instead of as an AWS API rejection. | Pick `name` for stable, human-readable role names; pick `name_prefix` when the role is one of N parallel instances that need a guaranteed-unique name (the `for_each` composition pattern). Never set both. |
| 5 | **`force_detach_policies = true` is a destroy-time SAFETY BYPASS** — it tells AWS to detach every attached policy before deleting the role, instead of refusing the delete with `DeleteConflict`. The default `false` is the safe choice. | Leave `force_detach_policies = false` (the default) in production. Flip to `true` only in ephemeral / sandbox environments where you accept that `terraform destroy` will silently detach policies. The conflict error you get with the default is a feature, not a bug — it forces you to think about what depends on the role. |
| 6 | **`permissions_boundary` is a SECOND restriction layer, not an additive policy** — it is the INTERSECTION of the role's identity policies and the boundary. A role with a boundary that omits `s3:*` cannot use S3 even if its identity policies allow it. This is the most common consumer confusion. | Read https://docs.aws.amazon.com/IAM/latest/UserGuide/access_policies_boundaries.html before setting `permissions_boundary`. Treat the boundary as a hard ceiling on what the role can ever do, set by the platform team; identity policies set what the role currently does, within that ceiling. |
| 7 | **Renaming the role forces replacement** — `name` is a ForceNew field. Replacement destroys the old role (detaching all attached policies) and creates the new one. Any cross-account trust relationships, instance-profile bindings, or hardcoded ARN references downstream will break. | Treat `name` as immutable in practice. If you need stable identity across name changes, use `name_prefix` from day one and reference the role only through the `name` / `arn` outputs. |
| 8 | **`max_session_duration` is bounded 3600-43200 seconds (1h to 12h)** — the default is 1 hour. Federation flows (SAML, OIDC, AWS SSO) commonly need 4-12h sessions; AssumeRole CLI scripts that run longer than 1h will fail mid-execution if you leave the default. | Set `max_session_duration` based on the longest expected session for the role's use case. Don't over-allocate — long sessions widen the credential exposure window if a session token leaks. The module validates the range at plan time. |
| 9 | **Inline policies are deliberately out of scope** — this module does not expose `inline_policy` blocks even though the underlying `aws_iam_role` resource technically supports them (deprecated). | Author every identity policy as a customer-managed policy via [`terraform-aws-iam-policy`](https://github.com/wanted-cloud/terraform-aws-iam-policy) (T2.01) and pass its `arn` output into `var.managed_policy_arns`. You get a first-class addressable policy with its own ARN, version history, and reuse story — strictly better than inline. |
| 10 | **IAM is eventually consistent** — attaching a policy to a freshly-created role and immediately assuming the role may fail with `NoSuchEntity` or `AccessDenied` for a few seconds. Inside a single `terraform apply` the dependency graph (attachment depends on role) usually masks this, but downstream consumers (Lambda invocations, EC2 launches) on a fresh role+attachment may hit it. | Rely on Terraform's implicit dependency ordering within a single plan. For cross-stack references, prefer reading the role ARN via a data source rather than a hardcoded string — the data source enforces existence at refresh time. For automated test suites, add a short retry/backoff on the first call that exercises the role. |
| 11 | **`tags_all` includes provider-inherited tags** — when the AWS provider has a `default_tags` block, those tags are merged in at apply time and appear in `tags_all` but not `tags`. The `aws_iam_role_policy_attachment` resource is not taggable, so attachments inherit no tags at all. | Use the `tags_all` output (not `tags`) when asserting effective tag state on the role, e.g. in org-level tag-policy compliance checks. Do not expect tags on attachments — tag the role and the underlying policies (via T2.01) instead. |

## Contributing

_Contributions are welcomed and must follow [Code of Conduct](https://github.com/wanted-cloud/.github?tab=coc-ov-file) and common [Contributions guidelines](https://github.com/wanted-cloud/.github/blob/main/docs/CONTRIBUTING.md)._

> If you'd like to report security issue please follow [security guidelines](https://github.com/wanted-cloud/.github?tab=security-ov-file).
---
<sup><sub>_2025 &copy; All rights reserved - WANTED.solutions s.r.o._</sub></sup>
<!-- END_TF_DOCS -->
