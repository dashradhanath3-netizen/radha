#!/bin/bash
set -euo pipefail
exec > >(tee /var/log/user-data.log) 2>&1

echo "=== bootstrap start $(date) ==="

# --- Install Docker (Amazon Linux 2023) ---
dnf -y update
dnf -y install docker jq awscli
systemctl enable --now docker
usermod -aG docker ec2-user

REGION="${region}"
ACCOUNT_ID="${account_id}"
ECR_REPO="${ecr_repo_url}"
IMAGE_TAG="${image_tag}"
APP_PORT="${app_port}"
SECRET_ARN="${secret_arn}"

# --- Authenticate to ECR ---
aws ecr get-login-password --region "$REGION" \
  | docker login --username AWS --password-stdin "$ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com"

# --- Pull DB credentials from Secrets Manager ---
SECRET_JSON=$(aws secretsmanager get-secret-value \
  --secret-id "$SECRET_ARN" --region "$REGION" --query SecretString --output text)
DB_HOST=$(echo "$SECRET_JSON" | jq -r .host)
DB_PORT=$(echo "$SECRET_JSON" | jq -r .port)
DB_USER=$(echo "$SECRET_JSON" | jq -r .username)
DB_PASS=$(echo "$SECRET_JSON" | jq -r .password)
DB_NAME=$(echo "$SECRET_JSON" | jq -r .dbname)

# --- Pull and run the application container ---
docker pull "$ECR_REPO:$IMAGE_TAG"

docker rm -f app 2>/dev/null || true
docker run -d --name app --restart unless-stopped \
  -p "$APP_PORT:$APP_PORT" \
  -e PORT="$APP_PORT" \
  -e DB_HOST="$DB_HOST" \
  -e DB_PORT="$DB_PORT" \
  -e DB_USER="$DB_USER" \
  -e DB_PASSWORD="$DB_PASS" \
  -e DB_NAME="$DB_NAME" \
  "$ECR_REPO:$IMAGE_TAG"

echo "=== bootstrap done $(date) ==="
