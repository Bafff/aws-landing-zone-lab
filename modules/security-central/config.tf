# Central delivery bucket for AWS Config: every account's recorder delivers
# history and snapshots here. Kept separate from the CloudTrail bucket so each
# bucket policy stays single-purpose.
#
# Known noise: recorders run on service-linked roles, which cannot HeadBucket
# a cross-account bucket, so each delivery is preceded by a harmless
# AccessDenied in CloudTrail (HeadBucket, invokedBy config.amazonaws.com);
# delivery itself succeeds via the config.amazonaws.com service principal.
# Documented in "Permissions for the Amazon S3 Bucket for the AWS Config
# Delivery Channel":
#   https://docs.aws.amazon.com/config/latest/developerguide/s3-bucket-policy.html
# To eliminate it, replace the service-linked roles with custom recorder
# roles that hold s3:ListBucket on this bucket, and grant those role ARNs
# ListBucket in the bucket policy (section "Required Permissions ... When
# Delivering Cross-Account" of the page above). Not worth the four custom
# roles here.

resource "aws_s3_bucket" "config" {
  bucket = "lab-config-${data.aws_caller_identity.security.account_id}"
}

resource "aws_s3_bucket_public_access_block" "config" {
  bucket = aws_s3_bucket.config.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "config" {
  bucket = aws_s3_bucket.config.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "config" {
  bucket = aws_s3_bucket.config.id

  rule {
    id     = "expire-logs"
    status = "Enabled"

    filter {}

    expiration {
      days = var.log_retention_days
    }
  }
}

# Bucket policy per the AWS Config "Permissions for the Amazon S3 Bucket"
# docs: ACL check, existence check, and delivery, each pinned to the known
# source accounts.
data "aws_iam_policy_document" "config_bucket" {
  statement {
    sid     = "AWSConfigBucketPermissionsCheck"
    effect  = "Allow"
    actions = ["s3:GetBucketAcl"]

    principals {
      type        = "Service"
      identifiers = ["config.amazonaws.com"]
    }

    resources = [aws_s3_bucket.config.arn]

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceAccount"
      values   = var.member_account_ids
    }
  }

  statement {
    sid     = "AWSConfigBucketExistenceCheck"
    effect  = "Allow"
    actions = ["s3:ListBucket"]

    principals {
      type        = "Service"
      identifiers = ["config.amazonaws.com"]
    }

    resources = [aws_s3_bucket.config.arn]

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceAccount"
      values   = var.member_account_ids
    }
  }

  statement {
    sid     = "AWSConfigBucketDelivery"
    effect  = "Allow"
    actions = ["s3:PutObject"]

    principals {
      type        = "Service"
      identifiers = ["config.amazonaws.com"]
    }

    resources = [
      for id in var.member_account_ids :
      "${aws_s3_bucket.config.arn}/AWSLogs/${id}/Config/*"
    ]

    condition {
      test     = "StringEquals"
      variable = "s3:x-amz-acl"
      values   = ["bucket-owner-full-control"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceAccount"
      values   = var.member_account_ids
    }
  }
}

resource "aws_s3_bucket_policy" "config" {
  bucket = aws_s3_bucket.config.id
  policy = data.aws_iam_policy_document.config_bucket.json
}

# Organization aggregator: unlike recorders (service-linked roles), the
# aggregator needs an explicit IAM role that can enumerate the organization.
data "aws_iam_policy_document" "config_aggregator_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["config.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "config_aggregator" {
  name               = "config-organization-aggregator"
  assume_role_policy = data.aws_iam_policy_document.config_aggregator_assume.json
}

resource "aws_iam_role_policy_attachment" "config_aggregator" {
  role       = aws_iam_role.config_aggregator.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSConfigRoleForOrganizations"
}

resource "aws_config_configuration_aggregator" "organization" {
  name = "organization"

  organization_aggregation_source {
    role_arn = aws_iam_role.config_aggregator.arn
    regions  = ["eu-west-1"]
  }

  depends_on = [aws_iam_role_policy_attachment.config_aggregator]
}
