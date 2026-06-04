# IAM Role
resource "aws_iam_role" "two-tier-iam-role" {
  name = var.iam-role

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = var.iam-role
  }
}

# IAM Policy
resource "aws_iam_policy" "two-tier-iam-policy" {
  name = var.iam-policy

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ssm:GetParameter",
          "ssm:GetParameters",
          "ssm:DescribeParameters",
          "ssmmessages:CreateControlChannel",
          "ssmmessages:CreateDataChannel",
          "ssmmessages:OpenControlChannel",
          "ssmmessages:OpenDataChannel",
          "ec2messages:AcknowledgeMessage",
          "ec2messages:DeleteMessage",
          "ec2messages:FailMessage",
          "ec2messages:GetEndpoint",
          "ec2messages:GetMessages",
          "ec2messages:SendReply"
        ]
        Resource = "*"
      }
    ]
  })

  tags = {
    Name = var.iam-policy
  }
}

# Attach Policy to Role
resource "aws_iam_role_policy_attachment" "two-tier-policy-attach" {
  role       = aws_iam_role.two-tier-iam-role.name
  policy_arn = aws_iam_policy.two-tier-iam-policy.arn
}

# IAM Instance Profile
resource "aws_iam_instance_profile" "two-tier-instance-profile" {
  name = var.instance-profile-name
  role = aws_iam_role.two-tier-iam-role.name

  tags = {
    Name = var.instance-profile-name
  }
}
