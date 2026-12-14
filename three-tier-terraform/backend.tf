terraform {
  backend "s3" {
    bucket       = "backend7483139"
    key          = "three-tier/dev/terraform.tfstate"
    region       = "ap-southeast-2"
    encrypt      = true
    use_lockfile = true
  }
}
