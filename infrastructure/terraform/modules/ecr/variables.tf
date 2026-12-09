variable "repositories" {
  description = "Repository names (prefixed with tickguard/)"
  type        = list(string)
}

variable "keep_images" {
  description = "Number of images to keep per repository"
  type        = number
  default     = 20
}
