variable "rg_name" {
    type = string
}

variable "location" {
  description = "Azure region name, e.g. uksouth"
  type        = string
  default     = "uksouth"

  validation {
    condition     = contains(["uksouth","ukwest","westeurope","northeurope"], lower(var.location))
    error_message = "Use a valid short region name (e.g., uksouth, westeurope)."
  }
}

