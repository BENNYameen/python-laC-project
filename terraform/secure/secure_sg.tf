# Baseline "secure" fixture — restricted ingress, no 0.0.0.0/0 on admin ports.

resource "aws_security_group" "good_sg_restricted" {
  name        = "fixture-good-restricted-ssh"
  description = "Fixture: SSH only from RFC1918 private ranges"

  ingress {
    description = "ssh-from-private-ranges-only"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
