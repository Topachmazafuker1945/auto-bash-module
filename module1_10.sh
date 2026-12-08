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

task_10_clients() {
    echo "[*] Задание 10 (клиенты): Прописываем DNS 192.168.100.2..."
    if [[ "$ROLE" == "ISP" || "$ROLE" == "HQ-SRV" ]]; then echo "  -> Для ISP и HQ-SRV это не требуется."; return; fi
    rm -f /etc/resolv.conf
    echo "nameserver 192.168.100.2" > /etc/resolv.conf
    echo "  -> DNS клиента настроен."
}

while true; do
    echo ""
    echo "======================================================"
    echo " УСТРОЙСТВО: $ROLE | ВЫБЕРИТЕ ЗАДАНИЕ ДЛЯ ВЫПОЛНЕНИЯ:"
    echo "======================================================"
    select TASK in \
        "1. Прописываем DNS 192.168.100.2..." \
        "Выход"; do
        case $TASK in
            "1. Прописываем DNS 192.168.100.2..." ) task_10_base; break;;
            "Выход" ) exit 0;;
        esac
    done
done