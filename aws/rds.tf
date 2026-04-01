resource "aws_db_subnet_group" "main" {
  name       = "terragoat-db-subnet"
  subnet_ids = [aws_subnet.public.id, aws_subnet.private.id]
}

# VULN: RDS not encrypted (CKV_AWS_17)
# VULN: RDS publicly accessible (CKV_AWS_17)
# VULN: no deletion protection (CKV_AWS_293)
# VULN: no backup retention (CKV_AWS_133)
# VULN: minor version auto upgrade disabled (CKV_AWS_226)
# VULN: no multi-AZ (CKV_AWS_157)
resource "aws_db_instance" "insecure" {
  identifier             = "terragoat-insecure-db"
  engine                 = "mysql"
  engine_version         = "5.7"
  instance_class         = "db.t3.micro"
  db_name                = "terragoat"
  username               = "admin"
  password               = var.db_password
  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.wide_open.id]

  # VULN: publicly accessible
  publicly_accessible = true

  # VULN: not encrypted
  storage_encrypted = false

  # VULN: no deletion protection
  deletion_protection = false

  # VULN: no backup
  backup_retention_period = 0

  # VULN: auto minor version upgrade disabled
  auto_minor_version_upgrade = false

  # VULN: not multi-AZ
  multi_az = false

  # VULN: no performance insights
  performance_insights_enabled = false

  # VULN: no enhanced monitoring
  monitoring_interval = 0

  # VULN: no IAM authentication
  iam_database_authentication_enabled = false

  skip_final_snapshot = true
}

# VULN: RDS cluster without encryption (CKV_AWS_162)
resource "aws_rds_cluster" "unencrypted" {
  cluster_identifier      = "terragoat-cluster"
  engine                  = "aurora-mysql"
  engine_version          = "5.7.mysql_aurora.2.11.2"
  database_name           = "mydb"
  master_username         = "root"
  master_password         = "password123"
  skip_final_snapshot     = true
  storage_encrypted       = false
  deletion_protection     = false
  backup_retention_period = 1
  db_subnet_group_name    = aws_db_subnet_group.main.name
}
