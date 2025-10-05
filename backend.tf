# Uncomment to connect the backend to Terraform

#terraform {
#  backend "s3" {
#    bucket         = "clp-tfstate-938094936571-dev"           # S3 bucket name
#    key            = "terraform.tfstate"                      # Path to the state file
#    region         = "us-east-1"                              # AWS region
#    dynamodb_table = "use_lockfile"                           # DynamoDB table name
#    encrypt        = true                                     # State file encryption
#  }
#}
