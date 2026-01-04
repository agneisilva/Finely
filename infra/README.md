Infra overview

- `infra/terraform` contains a minimal Terraform example to provision:
  - S3 bucket for artifacts
  - Lambda function (auth) that pulls code from S3

CI workflow `deploy_infra.yml` packages the auth service, uploads to S3, and runs `terraform apply`.

Secrets required in GitHub repository:
- AWS_ACCESS_KEY_ID
- AWS_SECRET_ACCESS_KEY
- AWS_REGION
- ARTIFACTS_BUCKET
- JWT_SECRET

Notes:
- Enhance the Terraform code (APIs, DynamoDB, Cognito) before production.
