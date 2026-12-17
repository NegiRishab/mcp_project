# Terraform bootstrap

Creates the remote state foundation for this project. The state bucket must be created before configuring the remaining Terraform stacks to use it. State is private and must never be committed to Git.