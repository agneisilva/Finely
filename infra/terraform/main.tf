terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

resource "aws_s3_bucket" "artifacts" {
  bucket = var.artifacts_bucket
  acl    = "private"
  tags = {
    Name = "finely-artifacts"
  }
}

module "lambda_auth" {
  source    = "./modules/lambda"
  name      = "finely-auth"
  s3_bucket = aws_s3_bucket.artifacts.id
  s3_key    = var.auth_s3_key
  handler   = "handler.handler"
  environment = {
    JWT_SECRET = var.jwt_secret
  }
}

output "auth_lambda_arn" {
  value = module.lambda_auth.lambda_arn
}
