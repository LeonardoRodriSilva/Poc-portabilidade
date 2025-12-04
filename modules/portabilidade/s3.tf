resource "aws_s3_bucket" "entrada" {
  bucket = "${var.bucket_name}-${var.environment}-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name        = "${var.project_name}-entrada-${var.environment}"
    Environment = var.environment
  }
}

resource "aws_s3_bucket_versioning" "entrada" {
  bucket = aws_s3_bucket.entrada.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "entrada" {
  bucket = aws_s3_bucket.entrada.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_notification" "entrada_eventbridge" {
  bucket      = aws_s3_bucket.entrada.id
  eventbridge = true
}

resource "aws_s3_bucket_lifecycle_configuration" "entrada" {
  bucket = aws_s3_bucket.entrada.id

  rule {
    id     = "cleanup-old-files"
    status = "Enabled"

    filter {
      prefix = var.upload_prefix
    }

    expiration {
      days = 30
    }

    noncurrent_version_expiration {
      noncurrent_days = 7
    }
  }
}