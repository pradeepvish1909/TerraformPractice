# 1. VPC
resource "aws_vpc" "name" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "LabVPC"
  }
}

# 2. Public Subnet
resource "aws_subnet" "public" {
  vpc_id = aws_vpc.name.id
  cidr_block = "10.0.1.0/24"
  map_public_ip_on_launch = true # Gives instances a public IP automatically
  tags = {
    Name = "PublicSubnet"
  }
}

# 3. Private Subnet
resource "aws_subnet" "private" {
  vpc_id = aws_vpc.name.id
  cidr_block = "10.0.2.0/24"
  tags = {
    Name = "PrivateSubnet"
  }
}

# 4. Internet Gateway (Required for Public traffic)
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.name.id
}

# 5. Route Table (For Public Subnet)
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.name.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}

resource "aws_route_table_association" "public_assoc" {
  subnet_id = aws_subnet.public.id
  route_table_id = aws_route_table.public_rt.id
}

# 6. EC2 Instance (Will be launched in Public Subnet by default)
resource "aws_instance" "public_node" {
  ami = "ami-098e39bafa7e7303d"
  instance_type = "t2.micro"
  subnet_id = aws_subnet.public.id
  tags = {
    Name = "PublicInstance"
  }
}

resource "aws_instance" "private_node" {
  ami = "ami-098e39bafa7e7303d"
  instance_type = "t2.micro"
  subnet_id = aws_subnet.private.id
  tags = {
    Name = "PrivateInstance"
  }
}