variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "artifacts_bucket" {
  type    = string
}

variable "auth_s3_key" {
  type    = string
  default = "finely-auth.zip"
}

variable "jwt_secret" {
  type = string
}
