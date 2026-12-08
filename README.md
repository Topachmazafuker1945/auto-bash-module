# README — Комплект скриптов «Демо-экзамен 2027, Модуль 1»

Набор bash-скриптов для пошаговой настройки стенда по гайду **Демо 2027 (Модуль 1)**.
Каждый скрипт — отдельное задание. Все скрипты интерактивные: при запуске выбираете устройство, затем нужный пункт меню.

---

## Требования

- Debian 13 (trixie) на всех устройствах.
- Запуск **только от root** (`sudo su -` или `sudo bash module1_X.sh`).
- Имена интерфейсов должны соответствовать топологии гайда:
  - `ens3` — внешний/аплинк,
  - `ens4`, `ens5`, `ens6` — внутренние (на HQ-RTR: VLAN 100/200/999).
- Если у вас другие имена (`eth0`, `ens18` и т.п.) — **правьте конфиги вручную** перед запуском `module1_2.sh` и `module1_4.sh`, иначе сеть «упадёт».

---

## Состав комплекта

| Файл | Задание | Где запускать | Что делает |
|------|---------|---------------|------------|
| `module1_0.sh` | 0. Базовая настройка | **все** | Перезаписывает `/etc/apt/sources.list` на официальные репы Debian trixie, комментирует `deb cdrom:`. |
| `module1_1.sh` | 1 (продолжение). Hostname | **все** | `hostnamectl set-hostname <role>.au-team.irpo` для выбранной роли. |
| `module1_2.sh` | 2. Сеть | **все** | Перезаписывает `/etc/network/interfaces` (IP, шлюзы, маски по таблице 2). На ISP/RTR/FW включает `ip_forward` и пишет `/etc/nftables.conf` (NAT/masquerade). |
| `module1_3.sh` | 3. Пользователи | HQ-SRV, BR-SRV, HQ-RTR, BR-RTR | `sshuser` (UID 2027, `P@ssw0rd`, sudo без пароля) на SRV; `net_admin` (`P@ssw0rd`, sudo без пароля) на RTR. |
| `module1_4.sh` | 4. VLAN (OVS) | **только HQ-RTR** | Ставит `openvswitch-switch`, создаёт мост `hq-sw`, порты `ens4→tag100`, `ens5→tag200`, `ens6→tag999`, внутренние `vlan100/200/999`, заменяет имена в `interfaces`. |
| `module1_5.sh` | 5. SSH | HQ-SRV, BR-SRV | `Port 2027`, `AllowUsers sshuser`, `MaxAuthTries 2`, баннер `/etc/ssh_banner`. |
| `module1_6.sh` | 6. GRE | HQ-RTR, BR-RTR | Добавляет `gre0` (10.10.10.1/30 ↔ 10.10.10.2/30) в `interfaces` с `pre-up/post-up/post-down`. |
| `module1_7.sh` | 7. OSPF (FRR) | HQ-RTR, BR-RTR, BR-FW | Ставит `frr`, включает `ospfd`, настраивает router-id, сети и MD5 `P@ssw0rd`. |
| `module1_8.sh` | 8. DHCP | HQ-RTR | Ставит `isc-dhcp-server`, слушает `vlan200`, диапазон `192.168.200.2–14/28`, шлюз `.1`, DNS `192.168.100.2`, домен `au-team.irpo`. |
| `module1_9.sh` | 9. DNS-сервер | **только HQ-SRV** | Ставит `dnsmasq`, отключает `systemd-resolved`, прописывает прямые и обратные записи для всех устройств в зоне `au-team.irpo`. |
| `module1_10.sh` | 10. (клиенты). DNS | все, **кроме ISP и HQ-SRV** | Прописывает `nameserver 192.168.100.2` в `/etc/resolv.conf`. |
| `module1_11.sh` | 11. Часовой пояс | **все** | `timedatectl set-timezone Asia/Krasnoyarsk`. |

---

## Порядок выполнения (важно!)

Некоторые задания зависят от предыдущих. Рекомендуемая последовательность **на каждом устройстве**:
