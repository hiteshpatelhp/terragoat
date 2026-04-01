data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

# VULN: no IMDSv2 required (CKV_AWS_79)
# VULN: EBS root volume not encrypted (CKV_AWS_8)
# VULN: public IP associated (CKV_AWS_88)
resource "aws_instance" "web" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public.id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.wide_open.id]

  # VULN: IMDSv1 still enabled (hop limit = 2 makes it accessible from containers)
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "optional"
    http_put_response_hop_limit = 2
  }

  # VULN: no encrypted root block device
  root_block_device {
    volume_size = 20
    encrypted   = false
  }

  # VULN: no monitoring enabled (CKV_AWS_126)
  monitoring = false

  # VULN: user data contains a hardcoded secret
  user_data = <<-EOF
    #!/bin/bash
    export DB_PASSWORD="SuperSecret123!"
    export API_KEY="sk-prod-abcdef1234567890"
    echo "DB_PASSWORD=$DB_PASSWORD" >> /etc/environment
  EOF

  tags = {
    Name = "terragoat-web"
  }
}

# VULN: EBS volume not encrypted (CKV_AWS_3)
resource "aws_ebs_volume" "unencrypted" {
  availability_zone = "us-east-1a"
  size              = 40
  encrypted         = false

  tags = {
    Name = "terragoat-unencrypted-ebs"
  }
}

# VULN: EBS snapshot not encrypted (CKV_AWS_4)
resource "aws_ebs_snapshot" "unencrypted_snap" {
  volume_id = aws_ebs_volume.unencrypted.id
}

# VULN: launch template without IMDSv2 (CKV_AWS_79)
resource "aws_launch_template" "insecure" {
  name_prefix   = "terragoat-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"

  metadata_options {
    http_tokens = "optional"
  }

  network_interfaces {
    associate_public_ip_address = true
  }
}
