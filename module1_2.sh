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

task_2_base() {
    echo "[*] Задание 1: Базовая настройка..."

    if [ "$ROLE" == "ISP"]; then
        cat << 'EOF' > /etc/network/interfaces
source /etc/network/interfaces.d/*

auto lo
iface lo inet loopback

auto ens3
iface ens3 inet dhcp

auto ens4
iface ens4 inet static
address 172.16.1.1/28

auto ens5
iface ens5 inet static
address 172.16.2.1/28

post-up nft -f /etc/nftables.conf
EOF
    fi
    echo "  -> ISP Сеть настроена. Рекомендуется перезагрузить networking: systemctl restart networking"

    if [[ "$ROLE" == *"RTR"* || "$ROLE" == "ISP" || "$ROLE" == "BR-FW" ]]; then
        echo "net.ipv4.ip_forward=1" > /etc/sysctl.d/sysctl.conf
        sysctl --system > /dev/null 2>&1
        echo "  -> IP-Forwarding настроен."
    fi

    if [[ "$ROLE" == *"RTR"* || "$ROLE" == "ISP" || "$ROLE" == "BR-FW" ]]; then
        echo "[*] Настройка nftables.conf ..."
        cat << 'EOF' > /etc/nftables.conf

#!/usr/sbin/nft -f
flush ruleset
table ip nat {
    chain postrouting {
        type nat hook postrouting priority 100; policy accept;
        meta l4proto { gre, ipip, ospf } counter return
        masquerade
    }
}
table inet filter {
    chain input { type filter hook input priority filter; policy accept; }
    chain forward { type filter hook forward priority filter; policy accept; }
    chain output { type filter hook output priority filter; policy accept; }
}
EOF
        echo " -> nftables.conf настроен."
    fi

    if [ "$ROLE" == "HQ-RTR" ]; then
        hostnamectl set-hostname hq-rtr.au-team.irpo
        cat << 'EOF' > /etc/network/interfaces
source /etc/network/interfaces.d/*

auto lo
iface lo inet loopback

auto ens3
iface ens3 inet static
address 172.16.1.2/28
gateway 172.16.1.1

auto ens4
iface ens4 inet static
address 192.168.100.1/27

auto ens5
iface ens5 inet static
address 192.168.200.1/28

auto ens6
iface ens6 inet static
address 192.168.99.1/29

post-up nft -f /etc/nftables.conf
EOF
    if [ "$ROLE" == "HQ-SRV" ]; then
        hostnamectl set-hostname hq-srv.au-team.irpo
        cat << 'EOF' > /etc/network/interfaces
source /etc/network/interfaces.d/*

auto lo
iface lo inet loopback

auto ens3
iface ens3 inet static
address 192.168.100.2/27
gateway 192.168.100.1
EOF
    elif [ "$ROLE" == "HQ-CLI" ]; then
        hostnamectl set-hostname hq-cli.au-team.irpo
        cat << 'EOF' > /etc/network/interfaces
source /etc/network/interfaces.d/*

auto lo
iface lo inet loopback

auto ens3
iface ens3 inet dhcp
EOF
    elif [ "$ROLE" == "BR-RTR" ]; then
        hostnamectl set-hostname br-rtr.au-team.irpo
        cat << 'EOF' > /etc/network/interfaces
source /etc/network/interfaces.d/*

auto lo
iface lo inet loopback

auto ens3
iface ens3 inet static
address 172.16.2.2/28
gateway 172.16.2.1

auto ens4
iface ens4 inet static
address 172.16.10.1/30

post-up nft -f /etc/nftables.conf
EOF
    elif [ "$ROLE" == "BR-FW" ]; then
        hostnamectl set-hostname br-fw.au-team.irpo
        cat << 'EOF' > /etc/network/interfaces
source /etc/network/interfaces.d/*

auto lo
iface lo inet loopback

auto ens3
iface ens3 inet static
address 172.16.10.2/30
gateway 172.16.10.1

auto ens4
iface ens4 inet static
address 172.16.20.1/28

post-up nft -f /etc/nftables.conf
EOF
    elif [ "$ROLE" == "BR-SRV" ]; then
        hostnamectl set-hostname br-srv.au-team.irpo
        cat << 'EOF' > /etc/network/interfaces
source /etc/network/interfaces.d/*

auto lo
iface lo inet loopback

auto ens3
iface ens3 inet static
address 172.16.20.2/28
gateway 172.16.20.1
EOF
    fi
    echo "  -> Сеть настроена. Рекомендуется перезагрузить networking: systemctl restart networking"
}

while true; do
    echo ""
    echo "======================================================"
    echo " УСТРОЙСТВО: $ROLE | ВЫБЕРИТЕ ЗАДАНИЕ ДЛЯ ВЫПОЛНЕНИЯ:"
    echo "======================================================"
    select TASK in \
        "1. БАЗОВАЯ НАСТРОЙКА ВСЕХ УСТРОЙСТ" \
        "Выход"; do
        case $TASK in
            "1. Настройка всех устройств" ) task_2_base; break;;
            "Выход" ) exit 0;;
        esac
    done
done