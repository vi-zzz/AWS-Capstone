resource "aws_kms_key" "dynamodb_cmk" {
  description             = "Customer-managed KMS CMK for DynamoDB encryption"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  tags = {
    Name        = "dynamodb-cmk"
    Environment = "dev"
  }
}


resource "aws_dynamodb_table" "secure_table" {
  name         = "secure-dynamodb-table"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "UserId"

  attribute {
    name = "UserId"
    type = "S"
  }

  server_side_encryption {
    enabled     = true
    kms_key_arn = aws_kms_key.dynamodb_cmk.arn
  }

  point_in_time_recovery {
    enabled = true
  }

  lifecycle {
    prevent_destroy = true
  }

  tags = {
    Name        = "secure-dynamodb-table"
    Environment = "production"
  }
}



resource "aws_vpc_endpoint" "dynamodb_endpoint" {
  vpc_id            = "vpc-0de4c61ca807cf590"          # <-- replace with your VPC ID
  service_name      = "com.amazonaws.us-east-1.dynamodb"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = ["rtb-0b84976c0593167b1"]         # <-- replace with your route table ID(s)

  tags = {
    Name        = "dynamodb-gateway-endpoint"
    Environment = "production"
  }
}