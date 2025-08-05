data "aws_caller_identity" "current" {}

resource "aws_iam_openid_connect_provider" "tfc_provider" {
  url             = "https://${var.host_name}"
  client_id_list  = ["aws.workload.identity"]
  thumbprint_list = ["${data.tls_certificate.tfc_certificate.certificates.0.sha1_fingerprint}"]
}

data "tls_certificate" "tfc_certificate" {
  url = "https://${var.host_name}"
}

locals {
  subnet_config = {
    "insecure" = {
      cidr_block = "10.0.1.0/24"
      az         = "us-east-1a"
    }
  }

  availability_zone_map = {
    "us-east-1a" = "az1"
    "us-east-1b" = "az2"
  }
}

resource "aws_subnet" "insecure_subnet" {
  count = local.subnet_config["insecure"] != null && local.availability_zone_map[local.subnet_config["insecure"].az] != null ? 1 : 0

  vpc_id                  = data.aws_vpc.default.id
  cidr_block             = local.subnet_config["insecure"].cidr_block
  map_public_ip_on_launch = true
  availability_zone       = local.subnet_config["insecure"].az

  tags = {
    Name = "insecure_subnet"
  }
}

data "aws_vpc" "default" {
  default = true
}