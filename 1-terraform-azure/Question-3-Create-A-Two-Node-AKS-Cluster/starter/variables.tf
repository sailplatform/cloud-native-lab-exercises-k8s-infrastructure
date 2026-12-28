variable "location" {
  description = "Azure region for all resources. setup.bash sets it in terraform.tfvars."
  type        = string
  default     = "centralus"
}
