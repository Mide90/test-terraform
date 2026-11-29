variable "principal_id" {
  type        = string
  description = "The Azure AD Object ID of the user, security group, or service principal receiving PIM eligibility."

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", var.principal_id))
    error_message = "The principal_id must be a valid 36-character UUID/GUID string."
  }
}
