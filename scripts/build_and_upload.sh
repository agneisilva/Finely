#!/usr/bin/env bash
set -e

# Usage: ./scripts/build_and_upload.sh <service> <s3-bucket>
SERVICE=${1:-auth}
S3_BUCKET=${2}

if [ -z "$S3_BUCKET" ]; then
  echo "Usage: $0 <service> <s3-bucket>"
  exit 1
fi

pushd backend/$SERVICE
rm -f /tmp/${SERVICE}.zip
zip -r /tmp/${SERVICE}.zip . -x "*.pyc" "__pycache__/*"
aws s3 cp /tmp/${SERVICE}.zip s3://$S3_BUCKET/finely-${SERVICE}.zip
popd

echo "Uploaded finely-${SERVICE}.zip to s3://$S3_BUCKET/"