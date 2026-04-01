variable "db_name" {}
variable "db_username" { default = "admin" }
variable "db_password" { default = "password123" }
variable "subnet_ids" { type = list(string) }
variable "sg_id" {}

resource "aws_db_subnet_group" "this" {
  name       = "${var.db_name}-subnet"
  subnet_ids = var.subnet_ids
}

# VULN: all insecure RDS defaults in a reusable module
resource "aws_db_instance" "this" {
  identifier             = var.db_name
  engine                 = "mysql"
  engine_version         = "5.7"
  instance_class         = "db.t3.micro"
  db_name                = var.db_name
  username               = var.db_username
  password               = var.db_password
  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [var.sg_id]

  publicly_accessible                  = true
  storage_encrypted                    = false
  deletion_protection                  = false
  backup_retention_period              = 0
  auto_minor_version_upgrade           = false
  multi_az                             = false
  iam_database_authentication_enabled  = false
  skip_final_snapshot                  = true
}

output "endpoint" {
  value = aws_db_instance.this.endpoint
}
