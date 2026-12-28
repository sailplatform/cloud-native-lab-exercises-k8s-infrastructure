variable "location" {
  description = "Azure region for all resources. setup.bash sets it in terraform.tfvars."
  type        = string
  default     = "centralus"
}

variable "acr_name" {
  description = "Name of the container registry. Must be unique in all of Azure."
  type        = string
}
