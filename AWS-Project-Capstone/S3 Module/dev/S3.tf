resource "aws_kms_key" "s3_bucket_key" {
  description             = "KMS key for S3 bucket encryption"
  deletion_window_in_days = 7
  enable_key_rotation     = true
}


module "S3_bucket_creation" {
  source = "../common_modules/create aws_s3_bucket"

  bucket = local.bucket

}

# Configure S3 Bucket Public Access Block
resource "aws_s3_bucket_public_access_block" "bucket" {
  bucket                     = local.bucket
  block_public_acls          = true
  block_public_policy        = true
  ignore_public_acls         = true
  restrict_public_buckets    = true
}



resource "aws_s3_bucket_ownership_controls" "ownership" {
  bucket = local.bucket

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}


resource "aws_s3_bucket_server_side_encryption_configuration" "encryption" {
  bucket = local.bucket

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.s3_bucket_key.arn
    }
  }
}

/*
resource "aws_config_config_rule" "s3_encrypted" {
  name = "s3-bucket-server-side-encryption-enabled"
  source {
    owner             = "AWS"
    source_identifier = "S3_BUCKET_SERVER_SIDE_ENCRYPTION_ENABLED"
  }
}
*/





