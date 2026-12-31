terraform {                     # settings for Terraform itself
  required_providers {          # which plugins to download
    aws = {                     # the AWS plugin
      source  = "hashicorp/aws" # where it comes from
      version = "~> 6.0"        # any 6.x
    }
  }

  backend "s3" {                               # keep the state in S3
    bucket       = "tfstate-760460643507-lab"  # your existing bucket
    key          = "waf-lab/terraform.tfstate" # the file inside it
    region       = "us-east-1"                 # where the bucket is
    use_lockfile = true                        # one run at a time
  }
}

provider "aws" {       # talk to AWS
  region = "us-east-1" # your region
}

resource "aws_vpc" "main" {     # your own private network
  cidr_block = "10.0.0.0/16"    # its address range
  tags       = { Name = "lab" } # name shown in the console
}

resource "aws_subnet" "public" {                # subnet facing the internet
  vpc_id                  = aws_vpc.main.id     # inside your VPC
  cidr_block              = "10.0.1.0/24"       # a slice of the range
  availability_zone       = "us-east-1a"        # data centre a
  map_public_ip_on_launch = true                # servers here get a public IP
  tags                    = { Name = "public" } # name
}

resource "aws_subnet" "private" {          # subnet hidden from the internet
  vpc_id            = aws_vpc.main.id      # inside your VPC
  cidr_block        = "10.0.2.0/24"        # another slice
  availability_zone = "us-east-1b"         # data centre b
  tags              = { Name = "private" } # name
}

resource "aws_internet_gateway" "main" { # the door to the internet
  vpc_id = aws_vpc.main.id               # attached to your VPC
  tags   = { Name = "lab-igw" }          # name
}

resource "aws_route_table" "public" { # road map for the public subnet
  vpc_id = aws_vpc.main.id            # inside your VPC

  route {                                     # one road
    cidr_block = "0.0.0.0/0"                  # to anywhere
    gateway_id = aws_internet_gateway.main.id # goes through the door
  }

  tags = { Name = "public-rt" } # name
}

resource "aws_route_table" "private" { # road map with no way out
  vpc_id = aws_vpc.main.id             # inside your VPC
  tags   = { Name = "private-rt" }     # name
}

resource "aws_route_table_association" "public" { # plug a map into a subnet
  subnet_id      = aws_subnet.public.id           # the public subnet
  route_table_id = aws_route_table.public.id      # gets the public map
}

resource "aws_route_table_association" "private" { # same for private
  subnet_id      = aws_subnet.private.id           # the private subnet
  route_table_id = aws_route_table.private.id      # gets the private map
}
