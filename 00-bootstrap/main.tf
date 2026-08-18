provider "aws" {
  region  = "eu-west-1"
  profile = "lab-mgmt-admin"

  assume_role {
    role_arn = "arn:aws:iam::892278726999:role/OrganizationAccountAccessRole"
  }

  default_tags {
    tags = {
      Application = "landing-zone"
      Environment = "shared"
      Owner       = "platform"
      ManagedBy   = "terraform"
      Lifecycle   = "permanent"
    }
  }
}

resource "aws_s3_bucket" "state" {
  bucket = "lab-tf-state-892278726999"

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
  bucket = aws_s3_bucket.state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "state" {
  bucket = aws_s3_bucket.state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
