data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_caller_identity" "current" {}

locals {
  subnet_azs = length(var.availability_zones) > 0 ? var.availability_zones : slice(
    data.aws_availability_zones.available.names,
    0,
    length(var.public_subnet_cidrs)
  )

  installers_bucket_name = var.installers_bucket_name != "" ? var.installers_bucket_name : "${var.project_name}-installers-${data.aws_caller_identity.current.account_id}"
  create_fleet            = var.appstream_image_name != ""
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(var.tags, {
    Name = "${var.project_name}-vpc"
  })
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = merge(var.tags, {
    Name = "${var.project_name}-igw"
  })
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = merge(var.tags, {
    Name = "${var.project_name}-public-rt"
  })
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

resource "aws_subnet" "public" {
  count                   = length(var.public_subnet_cidrs)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = local.subnet_azs[count.index]
  map_public_ip_on_launch = true

  tags = merge(var.tags, {
    Name = "${var.project_name}-public-${count.index + 1}"
  })
}

resource "aws_route_table_association" "public" {
  count          = length(var.public_subnet_cidrs)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "appstream" {
  name        = "${var.project_name}-appstream-sg"
  description = "Security group for AppStream resources."
  vpc_id      = aws_vpc.main.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-appstream-sg"
  })
}

resource "aws_s3_bucket" "installers" {
  bucket        = local.installers_bucket_name
  force_destroy = var.installers_bucket_force_destroy

  tags = merge(var.tags, {
    Name = "${var.project_name}-installers"
  })
}

resource "aws_s3_bucket_public_access_block" "installers" {
  bucket                  = aws_s3_bucket.installers.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_iam_role" "image_builder" {
  name = "${var.project_name}-image-builder-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "appstream.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = var.tags
}

resource "aws_iam_role_policy" "image_builder_s3" {
  name = "${var.project_name}-image-builder-s3"
  role = aws_iam_role.image_builder.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = [aws_s3_bucket.installers.arn]
      },
      {
        Effect = "Allow"
        Action = ["s3:GetObject", "s3:PutObject"]
        Resource = [
          "${aws_s3_bucket.installers.arn}/*"
        ]
      }
    ]
  })
}

resource "aws_appstream_image_builder" "powerbuilder" {
  count = var.create_image_builder ? 1 : 0

  name                           = "${var.project_name}-image-builder"
  description                    = var.image_builder_description
  instance_type                  = var.image_builder_instance_type
  image_name                     = var.base_image_name
  enable_default_internet_access = var.enable_default_internet_access
  iam_role_arn                   = aws_iam_role.image_builder.arn

  vpc_config {
    subnet_ids         = aws_subnet.public[*].id
    security_group_ids = [aws_security_group.appstream.id]
  }

  tags = var.tags
}

resource "aws_appstream_stack" "main" {
  name         = "${var.project_name}-stack"
  display_name = var.stack_display_name
  description  = var.stack_description

  tags = var.tags
}

resource "aws_appstream_fleet" "main" {
  count = local.create_fleet ? 1 : 0

  name                           = "${var.project_name}-fleet"
  description                    = var.fleet_description
  instance_type                  = var.fleet_instance_type
  image_name                     = var.appstream_image_name
  fleet_type                     = var.fleet_type
  enable_default_internet_access = var.enable_default_internet_access

  compute_capacity {
    desired_instances = var.fleet_desired_instances
  }

  vpc_config {
    subnet_ids         = aws_subnet.public[*].id
    security_group_ids = [aws_security_group.appstream.id]
  }

  tags = var.tags
}

resource "aws_appstream_fleet_stack_association" "main" {
  count = local.create_fleet ? 1 : 0

  fleet_name = aws_appstream_fleet.main[0].name
  stack_name = aws_appstream_stack.main.name
}
