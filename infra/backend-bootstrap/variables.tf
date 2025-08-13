variable "aws_region" {
  type        = string
  description = "AWS region"
  default     = "ap-south-1"
}
variable "bucket_name" {
  type        = string
  description = "S3 bucket for Terraform state"
}
variable "dynamodb_table" {
  type        = string
  description = "DynamoDB table for Terraform state locking"
}
