terraform {
  backend "s3" {
    bucket         = "afradhayat-terraform-state"   # <--- change to your bucket
    key            = "eks/prod/terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "terraform-locks"              # <--- change to your DynamoDB table
    encrypt        = true
  }
}
