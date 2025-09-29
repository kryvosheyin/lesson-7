# Uncomment to connect the backend to Terraform

# terraform {
#   backend "s3" {
#     bucket         = "clp-tfstate-kryvosheyin-938094936571-dev"               # S3 bucket
#     key            = "lesson-10/terraform.tfstate"                            # State file path
#     region         = "us-east-1"                                              # AWS region
#     dynamodb_table = "terraform-locks"                                        # DynamoDB table for state locking
#     encrypt        = true                                                     # Enable encryption
#   }
# }
