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

task_8_ospf() {
    echo "[*] Задание 7: Установка и настройка FRR (OSPF)..."
    if [[ "$ROLE" != "HQ-RTR" && "$ROLE" != "BR-RTR" && "$ROLE" != "BR-FW" ]]; then echo "  -> Не для этого устройства."; return; fi
    apt update && apt install -y frr > /dev/null 2>&1
    sed -i 's/ospfd=no/ospfd=yes/' /etc/frr/daemons
    
    if [ "$ROLE" == "HQ-RTR" ]; then
        vtysh -c "conf t" -c "int gre0" -c "ip ospf message-digest-key 1 md5 P@ssw0rd" -c "exit" \
              -c "router ospf" -c "router-id 1.1.1.1" -c "area 0 authentication message-digest" \
              -c "network 10.10.10.0/30 area 0" -c "network 192.168.100.0/27 area 0" \
              -c "network 192.168.200.0/28 area 0" -c "network 192.168.99.0/29 area 0" -c "exit" -c "wr"
    elif [ "$ROLE" == "BR-RTR" ]; then
        vtysh -c "conf t" -c "int gre0" -c "ip ospf message-digest-key 1 md5 P@ssw0rd" -c "exit" \
              -c "int ens4" -c "ip ospf message-digest-key 1 md5 P@ssw0rd" -c "exit" \
              -c "router ospf" -c "router-id 2.2.2.2" -c "area 0 authentication message-digest" \
              -c "network 10.10.10.0/30 area 0" -c "network 172.16.10.0/30 area 0" -c "exit" -c "wr"
    elif [ "$ROLE" == "BR-FW" ]; then
        vtysh -c "conf t" -c "int ens3" -c "ip ospf message-digest-key 1 md5 P@ssw0rd" -c "exit" \
              -c "router ospf" -c "router-id 3.3.3.3" -c "area 0 authentication message-digest" \
              -c "network 172.16.10.0/30 area 0" -c "network 172.16.20.0/28 area 0" -c "exit" -c "wr"
    fi
    systemctl enable --now frr
    echo "  -> OSPF настроен и запущен."
}

while true; do
    echo ""
    echo "======================================================"
    echo " УСТРОЙСТВО: $ROLE | ВЫБЕРИТЕ ЗАДАНИЕ ДЛЯ ВЫПОЛНЕНИЯ:"
    echo "======================================================"
    select TASK in \
        "1. Установка и настройка FRR (OSPF)" \
        "Выход"; do
        case $TASK in
            "1. Установка и настройка FRR (OSPF)" ) task_8_base; break;;
            "Выход" ) exit 0;;
        esac
    done
done