Lambda module

Inputs:
- name: lambda function name
- s3_bucket: bucket containing the zip
- s3_key: path to zip
- handler, runtime, memory_size, timeout, environment

Outputs:
- lambda_arn

Usage: see `infra/terraform/main.tf` for example.
