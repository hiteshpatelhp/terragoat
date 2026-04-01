# VULN: security group allows all inbound traffic from 0.0.0.0/0 (CKV_AWS_25)
resource "aws_security_group" "wide_open" {
  name        = "wide-open-sg"
  description = "Allow all traffic"
  vpc_id      = aws_vpc.main.id

  # VULN: unrestricted SSH (CKV_AWS_25)
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "SSH from anywhere"
  }

  # VULN: unrestricted RDP (CKV_AWS_25)
  ingress {
    from_port   = 3389
    to_port     = 3389
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "RDP from anywhere"
  }

  # VULN: all ports open inbound
  ingress {
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # VULN: unrestricted outbound (CKV_AWS_26)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# VULN: all ICMP inbound allowed
resource "aws_security_group" "open_icmp" {
  name   = "open-icmp-sg"
  vpc_id = aws_vpc.main.id

  ingress {
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# VULN: IPv6 also wide open (CKV_AWS_25)
resource "aws_security_group" "ipv6_open" {
  name   = "ipv6-open-sg"
  vpc_id = aws_vpc.main.id

  ingress {
    from_port        = 0
    to_port          = 65535
    protocol         = "tcp"
    ipv6_cidr_blocks = ["::/0"]
  }

  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    ipv6_cidr_blocks = ["::/0"]
  }
}
