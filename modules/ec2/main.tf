resource "aws_instance" "face_engine" {
  instance_type = "t3.medium"
  ami           = var.face_engine_ami
  subnet_id     = var.subnet
  vpc_security_group_ids = var.security_groups
}

resource "aws_instance" "score_service" {
  instance_type = "t3.micro"
  ami           = var.score_service_ami
  subnet_id     = var.subnet
  vpc_security_group_ids = var.security_groups
}
