#!/usr/bin/env bash
# Zadanie 2 – zarządzanie użytkownikami i uprawnieniami.
# Skrypt można uruchamiać wielokrotnie (jest idempotentny).
set -euo pipefail
source "$(dirname "$0")/lib.sh"
require_root

PROJECT_DIR=/home/project

section "Użytkownicy"
for u in developer1 developer2 tester1; do
  if id "$u" &>/dev/null; then
    echo "Użytkownik $u już istnieje, pomijam"
  else
    run useradd -m -s /bin/bash "$u"
  fi
done

section "Grupy"
for g in developers testers; do
  if getent group "$g" >/dev/null; then
    echo "Grupa $g już istnieje, pomijam"
  else
    run groupadd "$g"
  fi
done
run usermod -aG developers developer1
run usermod -aG developers developer2
run usermod -aG testers tester1

section "Katalog $PROJECT_DIR"
run mkdir -p "$PROJECT_DIR"
run chown root:developers "$PROJECT_DIR"
# Usuwamy ACL odziedziczone po katalogu nadrzędnym (np. domyślne ACL na /home na runnerach
# GitHuba) lub z poprzedniego uruchomienia. Gdy katalog ma ACL, chmod zmienia tylko MASKĘ,
# a nie uprawnienia grupy-właściciela – developers mogliby zostać bez prawa zapisu.
run getfacl -p "$PROJECT_DIR"
run setfacl -b "$PROJECT_DIR"
# rwx dla właściciela i grupy developers, nic dla pozostałych -> drwxrwx---
run chmod 770 "$PROJECT_DIR"

# Testerzy: tylko odczyt.
# Katalog może mieć tylko jedną grupę (developers), więc samo chmod nie wystarczy:
# testers wpadliby do "pozostałych" i nie mieli żadnego dostępu. Dlatego ACL.
# r-x zamiast r--: bez "x" nie da się wejść do katalogu ani otworzyć plików w nim.
run setfacl -m g:testers:r-x "$PROJECT_DIR"

# Domyślne ACL dla NOWYCH plików i podkatalogów:
#  - developers: odczyt i zapis (developer2 może edytować pliki developer1)
#  - testers:    tylko odczyt
run setfacl -d -m g:developers:rwx "$PROJECT_DIR"
run setfacl -d -m g:testers:r-x "$PROJECT_DIR"

section "Wynik"
# "+" na końcu uprawnień (drwxrwx---+) oznacza, że katalog ma dodatkowe wpisy ACL
run ls -la "$PROJECT_DIR"
run groups developer1
run groups developer2
run groups tester1
run getfacl "$PROJECT_DIR"
