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

task_5_vlan() {
    echo "[*] Задание 4: Настройка VLAN (Open vSwitch) на HQ-RTR..."
    if [ "$ROLE" != "HQ-RTR" ]; then echo "  -> Не для этого устройства."; return; fi
    apt update && apt install -y openvswitch-switch > /dev/null 2>&1
    systemctl enable --now openvswitch-switch > /dev/null 2>&1
    ovs-vsctl add-br hq-sw || true
    ovs-vsctl add-port hq-sw ens4 tag=100 || true
    ovs-vsctl add-port hq-sw ens5 tag=200 || true
    ovs-vsctl add-port hq-sw ens6 tag=999 || true
    ovs-vsctl add-port hq-sw vlan100 tag=100 -- set interface vlan100 type=internal || true
    ovs-vsctl add-port hq-sw vlan200 tag=200 -- set interface vlan200 type=internal || true
    ovs-vsctl add-port hq-sw vlan999 tag=999 -- set interface vlan999 type=internal || true
    
    sed -i 's/ens4/vlan100/g; s/ens5/vlan200/g; s/ens6/vlan999/g' /etc/network/interfaces
    echo "post-up ip link set hq-sw up" >> /etc/network/interfaces
    echo "  -> VLAN настроены. В interfaces заменены имена."
}

while true; do
    echo ""
    echo "======================================================"
    echo " УСТРОЙСТВО: $ROLE | ВЫБЕРИТЕ ЗАДАНИЕ ДЛЯ ВЫПОЛНЕНИЯ:"
    echo "======================================================"
    select TASK in \
        "1. Настройка VLAN (Open vSwitch)" \
        "Выход"; do
        case $TASK in
            "1. Настройка VLAN (Open vSwitch)" ) task_5_base; break;;
            "Выход" ) exit 0;;
        esac
    done
done