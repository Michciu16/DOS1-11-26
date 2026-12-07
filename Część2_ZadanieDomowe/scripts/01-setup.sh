#!/usr/bin/env bash
# Zadanie 1 – instalacja i podstawowa konfiguracja systemu
set -euo pipefail
source "$(dirname "$0")/lib.sh"
require_root

# Bez interaktywnych pytań apt/dpkg (ważne w CI i w Dockerze)
export DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=a

section "Aktualizacja systemu"
run apt-get update
# Na runnerach GitHuba aktualizacja preinstalowanego Firefoxa wywala apt-get upgrade,
# więc na czas upgrade'u go wstrzymujemy.
if dpkg -s firefox &>/dev/null; then
  run apt-mark hold firefox
  trap 'apt-mark unhold firefox >/dev/null' EXIT
fi
run apt-get upgrade -y -o Dpkg::Options::=--force-confold

section "Instalacja podstawowych narzędzi"
# ufw, acl (setfacl) i procps (ps, free) są potrzebne w kolejnych krokach
run apt-get install -y git curl wget htop tree jq build-essential ufw acl procps

section "Firewall (ufw)"
if in_container; then
  echo "Kontener Dockera: ufw potrzebuje dostępu do iptables jądra hosta, więc pomijam ten krok."
  echo "Na WSL, w maszynie wirtualnej i w GitHub Actions ten krok wykonuje się normalnie."
else
  # Najpierw reguła dla SSH, potem włączenie firewalla, żeby nie odciąć sobie zdalnego dostępu.
  # --force pomija pytanie "Command may disrupt existing ssh connections. Proceed?"
  run ufw allow ssh
  run ufw --force enable
fi

section "Sprawdzenie wyniku"
run df -h
run free -h
if ! in_container; then
  run ufw status verbose
fi

section "Monitoring procesów (top 10 wg pamięci)"
printf '\033[0;33m$ %s\033[0m\n' "ps aux --sort=-%mem | head -n 11"
ps aux --sort=-%mem | head -n 11 || true
run uptime
