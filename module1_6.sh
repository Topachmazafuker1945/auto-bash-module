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

task_7_gre() {
    echo "[*] Задание 6: Настройка GRE туннеля..."
    if [ "$ROLE" == "HQ-RTR" ]; then
        cat << 'EOF' >> /etc/network/interfaces
auto gre0
iface gre0 inet static
address 10.10.10.1/30
pre-up ip tunnel add gre0 mode gre local 172.16.1.2 remote 172.16.2.2 ttl 64
post-up ip link set gre0 up
post-down ip tunnel del gre0
EOF
    elif [ "$ROLE" == "BR-RTR" ]; then
        cat << 'EOF' >> /etc/network/interfaces
auto gre0
iface gre0 inet static
address 10.10.10.2/30
pre-up ip tunnel add gre0 mode gre local 172.16.2.2 remote 172.16.1.2 ttl 64
post-up ip link set gre0 up
post-down ip tunnel del gre0
EOF
    else
        echo "  -> Не для этого устройства."; return
    fi
    echo "  -> GRE добавлен в interfaces."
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
            "1. Настройка SSH (порт 2027)" ) task_7_base; break;;
            "Выход" ) exit 0;;
        esac
    done
done