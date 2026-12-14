terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "=6.75.0"
    }
  }

  backend "s3" {
    bucket     = "agc-terraform-state-001"
    key        = "floci-feasibility/terraform.tfstate"
    region     = "us-east-1"
    access_key = "test"
    secret_key = "test"

    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    use_path_style              = true
    use_lockfile                = true

    endpoints = {
      s3 = "http://localhost:4566"
    }
  }
}

provider "aws" {
  region     = "us-east-1"
  access_key = "test"
  secret_key = "test"

  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true
  skip_region_validation      = true
  s3_use_path_style           = true

  endpoints {
    s3 = "http://localhost:4566"
  }
}

resource "aws_s3_bucket" "agc-logging-storage-001" {
  bucket = "agc-logging-storage-001"
}

resource "aws_s3_bucket" "agc-logging-storage-002" {
  bucket = "agc-logging-storage-002"
}

resource "aws_s3_object" "agc-logging-storage-001-backups" {
  bucket  = aws_s3_bucket.agc-logging-storage-001.id
  key     = "backups/"
  content = ""
}

resource "aws_s3_object" "agc-logging-storage-002-backups" {
  bucket  = aws_s3_bucket.agc-logging-storage-002.id
  key     = "backups/"
  content = ""
}

resource "aws_s3_object" "agc-logging-storage-001-archives" {
  bucket  = aws_s3_bucket.agc-logging-storage-001.id
  key     = "archives/"
  content = ""
}

resource "aws_s3_object" "agc-logging-storage-002-archives" {
  bucket  = aws_s3_bucket.agc-logging-storage-002.id
  key     = "archives/"
  content = ""
}

resource "aws_s3_object" "agc-logging-storage-001-validations" {
  bucket  = aws_s3_bucket.agc-logging-storage-001.id
  key     = "validations/"
  content = ""
}

resource "aws_s3_object" "agc-logging-storage-002-validations" {
  bucket  = aws_s3_bucket.agc-logging-storage-002.id
  key     = "validations/"
  content = ""
}
