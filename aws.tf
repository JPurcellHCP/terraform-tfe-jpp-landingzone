data "aws_caller_identity" "current" {}

resource "aws_iam_openid_connect_provider" "tfc_provider" {
  url             = "https://${var.host_name}"
  client_id_list  = ["aws.workload.identity"]
  thumbprint_list = ["${data.tls_certificate.tfc_certificate.certificates.0.sha1_fingerprint}"]
}

data "tls_certificate" "tfc_certificate" {
  url = "https://${var.host_name}"
}

resource "aws_subnet" "unsecure_subnet" {
  vpc_id                  = data.aws_vpc.default.id
  cidr_block             = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-east-1"
  tags = {
    Name = "unsecure_subnet"
  }
}

data "aws_vpc" "default" {
  default = true
}