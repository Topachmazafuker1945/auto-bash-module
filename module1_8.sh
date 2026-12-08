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

task_9_dhcp() {
    echo "[*] Задание 9: Настройка DHCP сервера..."
    if [ "$ROLE" != "HQ-RTR" ]; then echo "  -> Не для этого устройства."; return; fi
    apt update && apt install -y isc-dhcp-server > /dev/null 2>&1
    sed -i 's/INTERFACESv4=""/INTERFACESv4="vlan200"/' /etc/default/isc-dhcp-server
    cat << 'EOF' > /etc/dhcp/dhcpd.conf
option domain-name "au-team.irpo";
option domain-name-servers 192.168.100.2;
default-lease-time 600;
max-lease-time 7200;
authoritative;
subnet 192.168.200.0 netmask 255.255.255.240 {
    range 192.168.200.2 192.168.200.14;
    option routers 192.168.200.1;
}
EOF
    systemctl restart isc-dhcp-server
    echo "  -> DHCP настроен."
}

while true; do
    echo ""
    echo "======================================================"
    echo " УСТРОЙСТВО: $ROLE | ВЫБЕРИТЕ ЗАДАНИЕ ДЛЯ ВЫПОЛНЕНИЯ:"
    echo "======================================================"
    select TASK in \
        "1. Настройка DHCP сервера..." \
        "Выход"; do
        case $TASK in
            "1. Настройка DHCP сервера..." ) task_9_base; break;;
            "Выход" ) exit 0;;
        esac
    done
done