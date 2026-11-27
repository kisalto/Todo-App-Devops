terraform {
  backend "s3" {
    bucket       = "todoapp-tfstate-grupo14"
    key          = "todoapp/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}