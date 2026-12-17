variable "docker_host" {
  description = "Docker host"
  type        = string
  default     = "unix:///var/run/docker.sock"
}

variable "port" {
  description = "Host port"
  type        = number
  default     = 8080
}

variable "bind_ip" {
  description = "Host IP"
  type        = string
  default     = "127.0.0.1"
}

variable "web_count" {
  description = "Web copies"
  type        = number
  default     = 2
}