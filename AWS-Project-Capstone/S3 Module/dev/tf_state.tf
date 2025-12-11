terraform {
    backend "s3" {
        bucket         = "project-state-lock-s3bucket"
        #dynamodb_table = "terraform-state-lock-db"
        key            = "meta/state/terraform-dev-S3/terraform.tfstate"
        region         = "us-east-1"
        use_lockfile = true      
    }
}