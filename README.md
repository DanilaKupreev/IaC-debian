# Развертывание ВМ Debian 13 (Trixie) в Proxmox VE через Terraform

Конфигурация для развертывания виртуальных машин на новом или существующем железе под управлением Proxmox VE.

Для работы Terraform используется официальный облачный образ Debian с предустановленным `cloud-init` (обычный установочный `.iso` не подходит):
https://cloud.debian.org/images/cloud/trixie/latest/debian-13-genericcloud-amd64.qcow2

Terraform сам проверит наличие образа на ноде Proxmox и скачает его при отсутствии.

---

## Что нужно сделать после клонирования репозитория

### Шаг 1. Подготовьте Proxmox VE (выполняется 1 раз)

1. **Включите тип контента `Snippets` на хранилище `local`:**  
   В веб-интерфейсе Proxmox откройте `Datacenter -> Storage -> local -> Edit -> Content`, зажмите `Ctrl` и выделите **Snippets**.
2. **Проверьте поддержку VLAN на мосту:**  
   Откройте `Node -> System -> Network -> vmbr0 -> Edit` и убедитесь, что стоит галочка **VLAN aware**.
3. **Создайте API-токен:**  
   Откройте `Datacenter -> Permissions -> API Tokens -> Add`, выберите пользователя (например, `root@pam`), задайте имя токена и **снимите галочку Privilege Separation**.

### Шаг 2. Создайте локальный файл с паролями и токенами (`terraform.tfvars`)

Файл `terraform.tfvars` добавлен в `.gitignore`, его нужно создать вручную в корне проекта (рядом с `debian.tf` и `variables.tf`):

```bash
cp terraform.tfvars.example terraform.tfvars
```
*(Либо создайте файл `terraform.tfvars` с нуля).*

Откройте `terraform.tfvars` и заполните его по следующей структуре своими данными:

```hcl
proxmox_endpoint      = "https://IP_ВАШЕГО_PROXMOX:8006/"
proxmox_api_token     = "root@pam!terraform=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
proxmox_root_password = "ваш_пароль_от_root_proxmox"
vm_password           = "сложный_пароль_пользователя_debian"
```

### Шаг 3. Настройте список серверов в `debian.tf`

В блоке `locals -> vms` файла `debian.tf` указать параметры виртуальных машин (имя ВМ, статический IP с маской, шлюз, номер VLAN, ядра, RAM и диск).

---

## Запуск развертывания

# Предварительно накатить пакеты

```bash
wget https://github.com/opentofu/opentofu/releases/download/v1.10.6/tofu_1.10.6_amd64.deb
sudo dpkg -i tofu_1.10.6_amd64.deb
tofu --version
```
*Это опен тофу аналог тераформа*

```bash
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt install terraform
```
*Это Тераформ*


```bash
mkdir -p ~/.terraform.d/plugins/registry.opentofu.org/bpg/proxmox/0.66.3/linux_amd64
cd /tmp
wget https://github.com/bpg/terraform-provider-proxmox/releases/download/v0.66.3/terraform-provider-proxmox_0.66.3_linux_amd64.zip
unzip terraform-provider-proxmox_0.66.3_linux_amd64.zip -d ~/.terraform.d/plugins/registry.opentofu.org/bpg/proxmox/0.66.3/linux_amd64/
```
*Это установка провайдера*


1. **Инициализация (скачивание плагина Proxmox):**
   ```bash
   terraform init
   ```
   ```bash
   tofu init
   ```
   *Ожидаемый результат:* `Terraform has been successfully initialized!`

2. **Предпросмотр плана (проверка подключения и синтаксиса):**
   ```bash
   terraform plan
   ```
   ```bash
   tofu plan
   ```
   *Ожидаемый результат:* `Plan: 3 to add, 0 to change, 0 to destroy.` (1 образ + 1 сниппет + 1 ВМ).

3. **Развертывание сервера:**
   ```bash
   terraform apply
   ```
   ```bash
   tofu apply
   ```
   *Terraform спросит подтверждение*

4. **Подключение к готовому серверу:**
   Примерно через некоторое время после инита (`cloud-init` настроит сеть и установит `qemu-guest-agent`) можно подключаться к VM по SSH:
   ```bash
   ssh debian@IP_ВАШЕЙ_ВМ
   ```
