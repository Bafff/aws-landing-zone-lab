# Static per-application permission sets (stage 1 of the role-play model).
# One permission set per role on the dev account; the application name is
# hard-coded in the policy. Attribute-based access control replaces this
# scheme later without touching the account assignments.
#
# The bootstrap AdministratorAccess permission set and its management-account
# assignment stay outside Terraform on purpose: Terraform itself runs under
# that permission set, so managing it here would let a plan revoke the
# credentials executing it.

data "aws_ssoadmin_instances" "this" {}

locals {
  sso_instance_arn  = tolist(data.aws_ssoadmin_instances.this.arns)[0]
  identity_store_id = tolist(data.aws_ssoadmin_instances.this.identity_store_ids)[0]
}

data "aws_identitystore_user" "operator" {
  identity_store_id = local.identity_store_id

  alternate_identifier {
    unique_attribute {
      attribute_path  = "UserName"
      attribute_value = var.sso_user_name
    }
  }
}

# --- lab-dev-platform: full control over the dev account ---

resource "aws_ssoadmin_permission_set" "dev_platform" {
  name             = "lab-dev-platform"
  description      = "Platform engineer: full access to the dev account"
  instance_arn     = local.sso_instance_arn
  session_duration = "PT4H"
}

resource "aws_ssoadmin_managed_policy_attachment" "dev_platform_admin" {
  instance_arn       = local.sso_instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.dev_platform.arn
  managed_policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# --- lab-dev-orders: manage only resources of the orders application ---
#
# Two layers: ViewOnlyAccess provides the wide List*/Describe* surface
# (many of those actions do not support resource-level permissions), and
# the inline policy grants writes only on resources whose names carry the
# application prefix. The write statements grow together with layers 03-05.

resource "aws_ssoadmin_permission_set" "dev_orders" {
  name             = "lab-dev-orders"
  description      = "Orders team: manage resources of the orders application only"
  instance_arn     = local.sso_instance_arn
  session_duration = "PT4H"
}

resource "aws_ssoadmin_managed_policy_attachment" "dev_orders_view" {
  instance_arn       = local.sso_instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.dev_orders.arn
  managed_policy_arn = "arn:aws:iam::aws:policy/job-function/ViewOnlyAccess"
}

data "aws_iam_policy_document" "dev_orders" {
  statement {
    sid = "OrdersParameters"

    actions = [
      "ssm:PutParameter",
      "ssm:GetParameter",
      "ssm:GetParameters",
      "ssm:GetParametersByPath",
      "ssm:DeleteParameter",
      "ssm:AddTagsToResource",
    ]

    resources = [
      "arn:aws:ssm:eu-west-1:${aws_organizations_account.dev.id}:parameter/apps/orders/*",
    ]
  }
}

resource "aws_ssoadmin_permission_set_inline_policy" "dev_orders" {
  instance_arn       = local.sso_instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.dev_orders.arn
  inline_policy      = data.aws_iam_policy_document.dev_orders.json
}

# --- lab-dev-readonly: look, don't touch ---

resource "aws_ssoadmin_permission_set" "dev_readonly" {
  name             = "lab-dev-readonly"
  description      = "Read-only view of the dev account"
  instance_arn     = local.sso_instance_arn
  session_duration = "PT4H"
}

resource "aws_ssoadmin_managed_policy_attachment" "dev_readonly_view" {
  instance_arn       = local.sso_instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.dev_readonly.arn
  managed_policy_arn = "arn:aws:iam::aws:policy/job-function/ViewOnlyAccess"
}

# --- assignments: all three roles, one operator, the dev account ---

resource "aws_ssoadmin_account_assignment" "dev" {
  for_each = {
    platform = aws_ssoadmin_permission_set.dev_platform.arn
    orders   = aws_ssoadmin_permission_set.dev_orders.arn
    readonly = aws_ssoadmin_permission_set.dev_readonly.arn
  }

  instance_arn       = local.sso_instance_arn
  permission_set_arn = each.value

  principal_type = "USER"
  principal_id   = data.aws_identitystore_user.operator.user_id

  target_type = "AWS_ACCOUNT"
  target_id   = aws_organizations_account.dev.id
}
