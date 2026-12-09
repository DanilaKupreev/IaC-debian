variable "proxmox_endpoint" {
  description = "URL веб-интерфейса Proxmox VE (например, https://192.168.1)"
  type        = string
}

variable "proxmox_api_token" {
  description = "API-токен Proxmox в формате user@realm!token_id=secret"
  type        = string
  sensitive   = true
}

variable "proxmox_root_password" {
  description = "Пароль пользователя root для SSH-доступа к хосту Proxmox"
  type        = string
  sensitive   = true
}

variable "vm_password" {
  description = "Пароль пользователя debian внутри создаваемых виртуальных машин"
  type        = string
  sensitive   = true
}
