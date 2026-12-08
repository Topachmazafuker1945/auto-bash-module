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

task_1_network() {
    echo "[*] Задание 0: Настройка всех устройств."
    if [ "$ROLE" == "ISP" ]; then
        hostnamectl set-hostname isp.au-team.irpo
    elif [ "$ROLE" == "HQ-RTR" ]; then
        hostnamectl set-hostname hq-rtr.au-team.irpo
    elif [ "$ROLE" == "HQ-SRV" ]; then
        hostnamectl set-hostname hq-srv.au-team.irpo
    elif [ "$ROLE" == "HQ-CLI" ]; then
        hostnamectl set-hostname hq-cli.au-team.irpo
    elif [ "$ROLE" == "BR-RTR" ]; then
        hostnamectl set-hostname br-rtr.au-team.irpo
    elif [ "$ROLE" == "BR-FW" ]; then
        hostnamectl set-hostname br-fw.au-team.irpo
    elif [ "$ROLE" == "BR-SRV" ]; then
        hostnamectl set-hostname br-srv.au-team.irpo
    fi
    echo "  -> Базовая настройка завершена"
}

while true; do
    echo ""
    echo "======================================================"
    echo " УСТРОЙСТВО: $ROLE | ВЫБЕРИТЕ ЗАДАНИЕ ДЛЯ ВЫПОЛНЕНИЯ:"
    echo "======================================================"
    select TASK in \
        "1. Настройка всех устройств." \
        "Выход"; do
        case $TASK in
            "1. Настройка всех устройств." ) task_1_base; break;;
            "Выход" ) exit 0;;
        esac
    done
done