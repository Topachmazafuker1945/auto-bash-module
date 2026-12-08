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

task_9_dns() {
    echo "[*] Задание 10: Настройка DNS (dnsmasq)..."
    if [ "$ROLE" != "HQ-SRV" ]; then echo "  -> Не для этого устройства."; return; fi
    apt update && apt install -y dnsmasq > /dev/null 2>&1
    systemctl stop systemd-resolved || true
    systemctl disable systemd-resolved || true
    rm -f /etc/resolv.conf
    echo "nameserver 127.0.0.1" > /etc/resolv.conf
    cat << 'EOF' > /etc/dnsmasq.conf
interface=ens3
domain=au-team.irpo
server=8.8.8.8
listen-address=192.168.100.2
no-resolv
no-hosts
address=/hq-rtr.au-team.irpo/192.168.100.1
ptr-record=1.100.168.192.in-addr.arpa,hq-rtr.au-team.irpo
address=/hq-srv.au-team.irpo/192.168.100.2
ptr-record=2.100.168.192.in-addr.arpa,hq-srv.au-team.irpo
address=/hq-cli.au-team.irpo/192.168.200.3
ptr-record=3.200.168.192.in-addr.arpa,hq-cli.au-team.irpo
address=/br-rtr.au-team.irpo/172.16.10.1
address=/br-fw.au-team.irpo/172.16.20.1
ptr-record=1.20.16.172.in-addr.arpa,br-fw.au-team.irpo
address=/br-srv.au-team.irpo/172.16.20.2
ptr-record=2.20.16.172.in-addr.arpa,br-srv.au-team.irpo
EOF
    systemctl restart dnsmasq
    echo "  -> DNS настроен."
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