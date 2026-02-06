resource "aws_key_pair" "this" {
  key_name   = "vesselyi-key"
  public_key = file("~/.ssh/vesselyi-key.pub")
}

