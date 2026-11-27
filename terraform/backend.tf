terraform {
  backend "s3" {
    bucket       = "todoapp-tfstate-grupo14"
    key          = "todoapp/terraform.tfstate"
    region       = "us-east-2"
    encrypt      = true
    use_lockfile = true
  }
}