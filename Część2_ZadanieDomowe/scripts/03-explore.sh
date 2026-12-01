#!/usr/bin/env bash
# Zadanie 3 – eksploracja systemu plików.
# Wyniki są opisane w docs/filesystem-notes.md
set -euo pipefail
source "$(dirname "$0")/lib.sh"
require_root

section "/etc – pliki konfiguracyjne"
echo "Liczba wpisów w /etc: $(ls -A /etc | wc -l)"
run ls /etc
run cat /etc/os-release
run head -n 5 /etc/passwd
run tail -n 5 /etc/group

section "/var/log – logi systemowe"
run ls -la /var/log

section "/proc – wirtualny system plików jądra"
echo "Liczba procesów (katalogów /proc/<PID>): $(ls -d /proc/[0-9]* | wc -l)"
echo "Wpisy w /proc, które nie są procesami:"
ls -d /proc/[a-z]* | xargs -n 8 echo
run cat /proc/version
run grep -m1 "model name" /proc/cpuinfo || true
run head -n 5 /proc/meminfo
run cat /proc/loadavg
run cat /proc/uptime
run cat /proc/self/status | head -n 10 || true

section "Gdzie jest konfiguracja Gita (gitconfig)?"
run git config --list --show-origin || true
echo
echo "Pliki *gitconfig* w typowych lokalizacjach:"
find /etc /root /home /usr/share/git-core -name '*gitconfig*' 2>/dev/null || true
echo
echo "Poziomy konfiguracji gita:"
echo "  --system  -> /etc/gitconfig    (dla wszystkich użytkowników; plik powstaje po pierwszym 'git config --system')"
echo "  --global  -> ~/.gitconfig      (dla jednego użytkownika)"
echo "  --local   -> <repo>/.git/config (dla jednego repozytorium)"

section "Zajętość katalogów w /var"
printf '\033[0;33m$ %s\033[0m\n' "du -sh /var/*"
du -sh /var/* 2>/dev/null || true
