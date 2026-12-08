#!/bin/bash

if [ "$EUID" -ne 0 ]; then
  echo "❌ Ошибка: Скрипт необходимо запускать от имени root (sudo su -)."
  exit 1
fi

echo "======================================================"
echo " ВЫБЕРИТЕ УСТРОЙСТВО, КОТОРОЕ НАСТРАИВАЕТЕ:"
echo "======================================================"
select ROLE in "ISP" "HQ-RTR" "HQ-SRV" "HQ-CLI" "BR-RTR" "BR-FW" "BR-SRV" "Выход"; do
    case $ROLE in
        "ISP"|"HQ-RTR"|"HQ-SRV"|"HQ-CLI"|"BR-RTR"|"BR-FW"|"BR-SRV" ) break;;
        "Выход" ) exit 0;;
    esac
done
echo ">>> Выбрано устройство: $ROLE"

task_4_users() {
    echo "[*] Задание 3: Создание пользователей..."
    if [[ "$ROLE" == "HQ-SRV" || "$ROLE" == "BR-SRV" ]]; then
        useradd -m -u 2027 -s /bin/bash sshuser || true
        echo "sshuser:P@ssw0rd" | chpasswd
        usermod -aG sudo sshuser
        echo "sshuser ALL=(ALL:ALL) NOPASSWD:ALL" > /etc/sudoers.d/sshuser
        echo "  -> Пользователь sshuser создан."
    elif [[ "$ROLE" == "HQ-RTR" || "$ROLE" == "BR-RTR" ]]; then
        useradd -m -s /bin/bash net_admin || true
        echo "net_admin:P@ssw0rd" | chpasswd
        usermod -aG sudo net_admin
        echo "net_admin ALL=(ALL:ALL) NOPASSWD:ALL" > /etc/sudoers.d/net_admin
        echo "  -> Пользователь net_admin создан."
    else
        echo "  -> Для этого устройства создание пользователей не предусмотрено."
    fi
}

while true; do
    echo ""
    echo "======================================================"
    echo " УСТРОЙСТВО: $ROLE | ВЫБЕРИТЕ ЗАДАНИЕ ДЛЯ ВЫПОЛНЕНИЯ:"
    echo "======================================================"
    select TASK in \
        "1. Создание пользователей" \
        "Выход"; do
        case $TASK in
            "1. Создание пользователей" ) task_4_base; break;;
            "Выход" ) exit 0;;
        esac
    done
done