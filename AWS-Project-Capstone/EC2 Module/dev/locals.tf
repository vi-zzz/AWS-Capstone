locals {
  
  IAM_role = toset(["EC2-NewRole"])

  ec2_instance_name = "Developers-EC2-Instance"

  instance_profile = toset(["New-EC2-Instance-Profile"])

  ami_name = "ami-0360c520857e3138f"

  instance_type ="t2.micro"

  key_name = "dev_ec2"

  security_group = ["sg-0326d0cdb57ddce89"]

  subnet_id = "subnet-07ee502ac0c88a79c"
  


  #instance_profile = "EC2-Instance-Profile"

}