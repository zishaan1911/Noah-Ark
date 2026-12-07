variable "region" {
  description = "AWS region for the demo host. Bedrock must be available here, or set bedrock_region."
  type        = string
  default     = "ap-southeast-5" # Malaysia
}

variable "bedrock_region" {
  description = "Region for Bedrock calls when the model is not in the host region. Empty = region."
  type        = string
  default     = ""
}

variable "instance_type" {
  description = "EC2 size. t3.medium (2 vCPU, 4 GB) runs the whole stack; t3.small is tight."
  type        = string
  default     = "t3.medium"
}

variable "instance_name" {
  type    = string
  default = "noah-ark-demo"
}

variable "ssh_public_key_path" {
  description = "Public key that may log in as ubuntu."
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "ssh_cidr" {
  description = "CIDR allowed to reach SSH (port 22). Narrow this to your IP."
  type        = string
  default     = "0.0.0.0/0"
}

variable "repo_url" {
  type    = string
  default = "https://github.com/zishaan1911/Noah-Ark.git"
}

variable "repo_branch" {
  type    = string
  default = "main"
}

variable "operator_password" {
  description = "Password for the MQTT operator login used by Ark Command."
  type        = string
  sensitive   = true
}

variable "bedrock_model_id" {
  description = "Bedrock model or inference profile for triage, kits and rationale. global.* routes cross-region; Malaysia has no on-demand Claude for this account."
  type        = string
  default     = "global.anthropic.claude-haiku-4-5-20251001-v1:0"
}

variable "domain" {
  description = "Public hostname for Caddy. Empty = <elastic-ip>.nip.io (HTTPS without owning a domain)."
  type        = string
  default     = ""
}

variable "duckdns_subdomain" {
  description = "Optional DuckDNS subdomain without .duckdns.org. When set, the VM points it at its Elastic IP."
  type        = string
  default     = ""
}

variable "duckdns_token" {
  description = "DuckDNS token for duckdns_subdomain."
  type        = string
  default     = ""
  sensitive   = true
}

variable "sim_cpus" {
  description = "CPU cap for the SITL container. Keep it at the instance's vCPU count or below."
  type        = number
  default     = 2
}

variable "volume_gb" {
  type    = number
  default = 30
}
