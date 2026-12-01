#!/usr/bin/env bash
# Wspólne funkcje pomocnicze dla skryptów zadań.

# Nagłówek sekcji w logu
section() { printf '\n\033[1;34m=== %s ===\033[0m\n' "$*"; }

# Wypisuje polecenie (jak w terminalu), a potem je wykonuje
run() { printf '\033[0;33m$ %s\033[0m\n' "$*"; "$@"; }

require_root() {
  if [ "$EUID" -ne 0 ]; then
    echo "Ten skrypt wymaga uprawnień roota. Uruchom: sudo bash $0" >&2
    exit 1
  fi
}

# Czy działamy w kontenerze Dockera?
in_container() { [ -f /.dockerenv ]; }
