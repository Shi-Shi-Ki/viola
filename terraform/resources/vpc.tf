#
# VPC
#

data "aws_region" "current" {}

# 使える AZ を問い合わせて使う（実 AWS の東京は 1a・1c・1d、Floci は 1a・1b・1c を返すため、名前を直書きしない）
data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_vpc" "viola_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
}

resource "aws_subnet" "viola_vpc_public_subnet" {
  vpc_id            = aws_vpc.viola_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = data.aws_availability_zones.available.names[0]
}

resource "aws_subnet" "viola_vpc_private_subnet" {
  vpc_id            = aws_vpc.viola_vpc.id
  cidr_block        = "10.0.10.0/24"
  availability_zone = data.aws_availability_zones.available.names[1]
}

resource "aws_internet_gateway" "viola_vpc_igw" {
  vpc_id = aws_vpc.viola_vpc.id
}

resource "aws_route_table" "viola_vpc_public_route_table" {
  vpc_id = aws_vpc.viola_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.viola_vpc_igw.id
  }
}

resource "aws_route_table_association" "viola_vpc_route_table_association" {
  subnet_id      = aws_subnet.viola_vpc_public_subnet.id
  route_table_id = aws_route_table.viola_vpc_public_route_table.id
}

resource "aws_route_table" "viola_vpc_private_route_table" {
  vpc_id = aws_vpc.viola_vpc.id
}

resource "aws_route_table_association" "viola_vpc_private_route_table_association" {
  subnet_id      = aws_subnet.viola_vpc_private_subnet.id
  route_table_id = aws_route_table.viola_vpc_private_route_table.id
}

# VPCとS3を繋ぐエンドポイント
resource "aws_vpc_endpoint" "viola_vpc_endpoint_s3" {
  vpc_id            = aws_vpc.viola_vpc.id
  service_name      = "com.amazonaws.${data.aws_region.current.region}.s3"
  route_table_ids   = [aws_route_table.viola_vpc_private_route_table.id]
  vpc_endpoint_type = "Gateway"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = "*"
      Action    = ["s3:GetObject", "s3:PutObject", "s3:ListBucket"]
      Resource  = [aws_s3_bucket.viola_llm_knowledge.arn, "${aws_s3_bucket.viola_llm_knowledge.arn}/*"]
    }]
  })
}

# 各Lambdaのセキュリティグループ
resource "aws_security_group" "viola_lambda_sg" {
  name        = "viola-lambda-sg"
  description = "data organize lambdas"
  vpc_id      = aws_vpc.viola_vpc.id
}

# S3 へ（Gateway エンドポイントのプレフィックスリスト宛て）
resource "aws_vpc_security_group_egress_rule" "lambda_to_s3" {
  security_group_id = aws_security_group.viola_lambda_sg.id
  prefix_list_id    = aws_vpc_endpoint.viola_vpc_endpoint_s3.prefix_list_id
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

# VPC 内の LiteLLM へ
resource "aws_vpc_security_group_egress_rule" "lambda_to_litellm" {
  security_group_id = aws_security_group.viola_lambda_sg.id
  cidr_ipv4         = aws_vpc.viola_vpc.cidr_block
  ip_protocol       = "tcp"
  from_port         = 4000
  to_port           = 4000
}

# VPC 内の Postgres へ（index 用）
resource "aws_vpc_security_group_egress_rule" "lambda_to_postgres" {
  security_group_id = aws_security_group.viola_lambda_sg.id
  cidr_ipv4         = aws_vpc.viola_vpc.cidr_block
  ip_protocol       = "tcp"
  from_port         = 5432
  to_port           = 5432
}

# VPC 内の otel-collector へ（OTLP/HTTP）
resource "aws_vpc_security_group_egress_rule" "lambda_to_otel" {
  security_group_id = aws_security_group.viola_lambda_sg.id
  cidr_ipv4         = aws_vpc.viola_vpc.cidr_block
  ip_protocol       = "tcp"
  from_port         = 4318
  to_port           = 4318
}

### Output

output "output_lambda_security_group_id" {
  description = "lambda security group id"
  type        = string
  value       = aws_security_group.viola_lambda_sg.id
}

output "output_vpc_id" {
  description = "vpc id"
  type        = string
  value       = aws_vpc.viola_vpc.id
}

output "output_private_subnet_id" {
  description = "vpc private subnet id"
  type        = string
  value       = aws_subnet.viola_vpc_private_subnet.id
}

output "output_public_subnet_id" {
  description = "vpc public subnet id"
  type        = string
  value       = aws_subnet.viola_vpc_public_subnet.id
}
