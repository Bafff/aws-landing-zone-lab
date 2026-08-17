# Per-account Config recorder on the AWS-managed service-linked role,
# delivering to the central bucket in the security account. See the "Known
# noise" note in modules/security-central/config.tf for the harmless
# HeadBucket AccessDenied this setup produces on every delivery.

data "aws_caller_identity" "this" {}

resource "aws_iam_service_linked_role" "config" {
  aws_service_name = "config.amazonaws.com"
}

resource "aws_config_configuration_recorder" "this" {
  name     = "default"
  role_arn = aws_iam_service_linked_role.config.arn

  recording_group {
    all_supported  = false
    resource_types = var.config_resource_types
  }
}

resource "aws_config_delivery_channel" "this" {
  name           = "default"
  s3_bucket_name = var.config_bucket

  depends_on = [aws_config_configuration_recorder.this]
}

resource "aws_config_configuration_recorder_status" "this" {
  name       = aws_config_configuration_recorder.this.name
  is_enabled = true

  depends_on = [aws_config_delivery_channel.this]
}
