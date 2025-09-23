terraform {
  backend "s3" {
    bucket         = "lesson-7-tfstate-kryvosheyin-787878"  
    key            = "lesson-7/terraform.tfstate"
    region         = "us-east-1"                          
    dynamodb_table = "terraform-locks-lesson7"
    encrypt        = true
  }
}