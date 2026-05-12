# Intentionally vulnerable fixture — SSH open to the world (0.0.0.0/0).
# Scanner overlap: typically flagged by Checkov (e.g. CKV_AWS_24-style),
# tfsec (AWS009 / similar), and KICS AWS security-group rules.

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_security_group" "bad_sg_open_ssh" {
  name        = "fixture-bad-open-ssh"
  description = "Fixture: unrestricted SSH ingress"

  ingress {
    description = "fixture-overlap-all-scanners-open-ssh"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
