variable "environment" {
  type = string
  description = "Ambiente de destino (dev, homolog, prod)"
  default = "dev"
  validation {
    condition = contains(["dev", "homolog", "prod"], var.environment)
    error_message = "Use dev, homolog ou prod."
  }
}

variable "instance_name" {
  type = string
  description = "Prefixo do nome das VMs (tag Name)"
  default = "todoapp"
}

variable "region" {
  type    = string
  default = "us-east-1"
}

variable "project_name" {
  type    = string
  default = "todoapp"
}

variable "tags" {
  type        = map(string)
  description = ""
  default = {
    Project   = "ToDoApp"
    ManagedBy = "Terraform"
    CreatedAt = "2026-11-26"
  }
}

variable "my_ip" {
  type        = string
  description = ""
  default = "0.0.0.0/32"
  validation {
    condition     = can(cidrhost(var.my_ip, 0)) && endswith(var.my_ip, "/32")
    error_message = "Use um IP único no formato x.x.x.x/32."
  }
}

variable "key_name" {
  type        = string
  description = ""
  default = "todoapp-key"
}

variable "app_instance_type" {
  type    = string
  default = "t3.micro"
}

variable "db_instance_type" {
  type    = string
  default = "t3.small"
}

variable "db_volume_size" {
  type        = number
  description = "Tamanho do disco persistente MongoDB"
  default     = 10
}

variable "backup_bucket_name" {
  type        = string
  description = ""
  default = "backup-bucket-todoapp-grupo14-2"
}

variable "force_destroy_backup" {
  type        = bool
  description = "Se true, o destroy apaga o bucket mesmo com backups dentro"
  default     = false
}