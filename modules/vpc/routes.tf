 # Creating a routing table for public subnets
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id  # Прив'язуємо таблицю до нашої VPC

  tags = {
    Name = "${var.vpc_name}-public-rt"  # Тег для таблиці маршрутів
  }
}

# Adding a route to access the Internet via the Internet Gateway
resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id  # ID таблиці маршрутів
  destination_cidr_block = "0.0.0.0/0"               # Всі IP-адреси
  gateway_id             = aws_internet_gateway.igw.id  # Вказуємо Internet Gateway як вихід
}

# Bind the route table to public subnets
resource "aws_route_table_association" "public" {
  count          = length(var.public_subnets)  # Прив'язуємо кожну підмережу
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

 ## Creating a routing table for private subnets
 #resource "aws_route_table" "private" {
 #  vpc_id = aws_vpc.main.id
 #
 #  route {
 #    cidr_block     = "0.0.0.0/0"
 #    nat_gateway_id = aws_nat_gateway.nat.id
 #  }
 #
 #  tags = {
 #    Name = "${var.vpc_name}-private-rt"
 #  }
 #}
 #
 ## Bind the route table to private subnets
 #resource "aws_route_table_association" "private" {
 #  count          = length(var.private_subnets)
 #  subnet_id      = aws_subnet.private[count.index].id
 #  route_table_id = aws_route_table.private.id
 #}
