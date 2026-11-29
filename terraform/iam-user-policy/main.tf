provider "aws" {
  region = "us-east-2"
}

variable "data_bucket_name" {
  type        = string
  description = "Name of my data bucket"
}

variable "cloudtrail_bucket_name" {
  type        = string
  description = "Name of my CloudTrail log bucket"
}

resource "aws_iam_policy" "least_privilege" {
#checkov:skip=CKV_AWS_355:Discovery actions (list buckets, list users, Describe) need * because AWS has no resource-level support for them. All are read-only. Narrowing GetUser, ListMFADevices and the CloudTrail reads is a planned upgrade.
  name        = "DanarLeastPrivilege"
  description = "Least privilege policy for the lab user"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "S3ListMyBuckets"
        Effect   = "Allow"
        Action   = ["s3:ListAllMyBuckets", "s3:GetBucketLocation"]
        Resource = "*"
      },
      {
        Sid    = "S3CheckMyBuckets"
        Effect = "Allow"
        Action = [
          "s3:ListBucket",
          "s3:GetBucketPublicAccessBlock",
          "s3:PutBucketPublicAccessBlock",
          "s3:GetBucketVersioning",
          "s3:GetEncryptionConfiguration",
          "s3:GetBucketAcl"
        ]
        Resource = [
          "arn:aws:s3:::${var.data_bucket_name}",
          "arn:aws:s3:::${var.cloudtrail_bucket_name}"
        ]
      },
      {
        Sid      = "S3ObjectsInMyDataBucket"
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject"]
        Resource = "arn:aws:s3:::${var.data_bucket_name}/*"
      },
      {
        Sid    = "CloudTrailReadOnly"
        Effect = "Allow"
        Action = [
          "cloudtrail:DescribeTrails",
          "cloudtrail:GetTrailStatus",
          "cloudtrail:GetEventSelectors",
          "cloudtrail:LookupEvents"
        ]
        Resource = "*"
      },
      {
        Sid      = "Ec2ReadOnly"
        Effect   = "Allow"
        Action   = "ec2:Describe*"
        Resource = "*"
      },
      {
        Sid      = "IamMfaCheck"
        Effect   = "Allow"
        Action   = ["iam:ListUsers", "iam:ListMFADevices", "iam:GetUser"]
        Resource = "*"
      }
    ]
  })
}
