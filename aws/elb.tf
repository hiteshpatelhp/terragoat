# VULN: ALB with HTTP listener (no HTTPS redirect) (CKV_AWS_2)
resource "aws_lb" "insecure_alb" {
  name               = "terragoat-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.wide_open.id]
  subnets            = [aws_subnet.public.id]

  # VULN: access logs disabled (CKV_AWS_91)
  # access_logs { ... }

  # VULN: deletion protection disabled (CKV_AWS_150)
  enable_deletion_protection = false

  # VULN: HTTP/2 not enforced
  drop_invalid_header_fields = false
}

resource "aws_lb_target_group" "http" {
  name     = "terragoat-http-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id
}

# VULN: HTTP listener — no redirect to HTTPS (CKV_AWS_2)
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.insecure_alb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.http.arn
  }
}

# VULN: classic ELB with no access logs and HTTP (CKV_AWS_92)
resource "aws_elb" "classic_insecure" {
  name    = "terragoat-classic"
  subnets = [aws_subnet.public.id]

  # VULN: no access logs
  # access_logs { ... }

  listener {
    instance_port     = 80
    instance_protocol = "HTTP"
    lb_port           = 80
    lb_protocol       = "HTTP"
  }

  # VULN: no health check
}
