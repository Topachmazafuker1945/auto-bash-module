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

task_6_ssh() {
    echo "[*] Задание 5: Настройка SSH (порт 2027)..."
    if [[ "$ROLE" != "HQ-SRV" && "$ROLE" != "BR-SRV" ]]; then echo "  -> Не для этого устройства."; return; fi
    apt update && apt install -y openssh-server > /dev/null 2>&1
    sed -i 's/#Port 22/Port 2027/' /etc/ssh/sshd_config
    echo -e "\nAllowUsers sshuser\nMaxAuthTries 2\nBanner /etc/ssh_banner" >> /etc/ssh/sshd_config
    echo -e "*************************\n*                       *\n* Authorized access only *\n*                       *\n*************************" > /etc/ssh_banner
    systemctl restart ssh
    echo "  -> SSH настроен."
}

while true; do
    echo ""
    echo "======================================================"
    echo " УСТРОЙСТВО: $ROLE | ВЫБЕРИТЕ ЗАДАНИЕ ДЛЯ ВЫПОЛНЕНИЯ:"
    echo "======================================================"
    select TASK in \
        "1. Настройка SSH (порт 2027)" \
        "Выход"; do
        case $TASK in
            "1. Настройка SSH (порт 2027)" ) task_6_base; break;;
            "Выход" ) exit 0;;
        esac
    done
done