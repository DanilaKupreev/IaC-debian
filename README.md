Развернуть образ с помощью терраформа на новом или существующем железе
Для тераформа требуется готовый образ не просто .iso

https://cloud.debian.org/images/cloud/trixie/latest/debian-13-genericcloud-amd64.qcow2


1. Инициализация (скачивание плагина Proxmox):bash

terraform init

Ожидаемый результат: Terraform has been successfully initialized!.

2. Предпросмотр плана (проверка подключения и синтаксиса):bash

terraform plan

Ожидаемый результат: Plan: 3 to add, 0 to change, 0 to destroy. (1 образ + 1 сниппет + 1 ВМ).

3. Развертывание сервера:bash

terraform apply

Terraform спросит подтверждение.

4. Подключение к готовому серверу:

примерно через 40 секунд можно подключаться к VM
