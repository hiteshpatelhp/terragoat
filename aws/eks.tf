# VULN: EKS cluster with public endpoint and no envelope encryption (CKV_AWS_58)
resource "aws_eks_cluster" "insecure" {
  name     = "terragoat-eks"
  role_arn = aws_iam_role.overly_permissive.arn

  vpc_config {
    subnet_ids              = [aws_subnet.public.id]
    # VULN: public endpoint access enabled (CKV_AWS_58)
    endpoint_public_access  = true
    # VULN: private endpoint access disabled
    endpoint_private_access = false
    # VULN: public endpoint not restricted to known CIDRs
    public_access_cidrs     = ["0.0.0.0/0"]
  }

  # VULN: no envelope encryption for secrets
  # encryption_config { ... }

  # VULN: no control plane logging (CKV_AWS_37 / CKV_AWS_38 / CKV_AWS_39)
  # enabled_cluster_log_types = ["api","audit","authenticator","controllerManager","scheduler"]
}

# VULN: EKS node group with no remote access restriction
resource "aws_eks_node_group" "insecure" {
  cluster_name    = aws_eks_cluster.insecure.name
  node_group_name = "terragoat-nodes"
  node_role_arn   = aws_iam_role.overly_permissive.arn
  subnet_ids      = [aws_subnet.public.id]

  scaling_config {
    desired_size = 1
    max_size     = 2
    min_size     = 1
  }

  # VULN: remote access open to 0.0.0.0/0
  remote_access {
    ec2_ssh_key               = "my-key"
    source_security_group_ids = []
  }
}
