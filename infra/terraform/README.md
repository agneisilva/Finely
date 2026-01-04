Terraform infra (skeleton)

This directory contains a minimal Terraform setup to:
- create an S3 bucket for lambda artifacts
- create a lambda function using code uploaded to S3

Workflow:
1. Build lambda zip and upload to S3 (scripts/build_and_upload.sh or CI)
2. Set variables (e.g., AWS region, artifacts_bucket, jwt_secret)
3. terraform init && terraform apply -var 'artifacts_bucket=your-bucket' -var 'jwt_secret=replace'

NOTE: This is a starting point. Add additional modules (API Gateway, DynamoDB, Cognito) as needed.
