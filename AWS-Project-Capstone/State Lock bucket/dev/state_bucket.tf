resource "aws_s3_bucket" "tf_state_bucket" {
  bucket = "project-state-lock-s3bucket"

  tags = {
    Name        = "Terraform state file bucket"
    Environment = "Dev"
  }
}

resource "aws_s3_bucket_ownership_controls" "tf_state_bucket" {
  bucket = aws_s3_bucket.tf_state_bucket.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

resource "aws_dynamodb_table" "terraform_lock_table" {
  name           = "terraform-state-lock-db"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "LockID"

  attribute {
    name = "LockID"
    type = "S" 
  }

  tags = {
    Name        = "Terraform state lock table"
    Environment = "dev"
  }
}