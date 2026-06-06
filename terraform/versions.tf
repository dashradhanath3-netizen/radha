terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.40"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }

  # ---------------------------------------------------------------------------
  # Remote state. Create the bucket + DynamoDB table ONCE before `init`:
  #
  #   aws s3api create-bucket --bucket my-tfstate-<acct-id> --region ap-south-1 \
  #     --create-bucket-configuration LocationConstraint=ap-south-1
  #   aws s3api put-bucket-versioning --bucket my-tfstate-<acct-id> \
  #     --versioning-configuration Status=Enabled
  #   aws dynamodb create-table --table-name tf-locks \
  #     --attribute-definitions AttributeName=LockID,AttributeType=S \
  #     --key-schema AttributeName=LockID,KeyType=HASH \
  #     --billing-mode PAY_PER_REQUEST --region ap-south-1
  #
  # Then uncomment and fill in:
  # ---------------------------------------------------------------------------
  # backend "s3" {
  #   bucket         = "my-tfstate-<acct-id>"
  #   key            = "prod-app/terraform.tfstate"
  #   region         = "ap-south-1"
  #   dynamodb_table = "tf-locks"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}
