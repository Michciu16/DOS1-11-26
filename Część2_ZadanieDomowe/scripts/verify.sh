#!/usr/bin/env bash
# Automatyczna weryfikacja zadania 2.
# Sprawdza konfigurację i testuje dostęp w praktyce, logując się jako każdy użytkownik (runuser).
# Kończy się kodem 1, jeśli którykolwiek test nie przejdzie.
set -uo pipefail
source "$(dirname "$0")/lib.sh"
require_root

PROJECT_DIR=/home/project
fail=0

check() {      # check "opis" polecenie...   -> polecenie ma się udać
  local desc=$1; shift
  if "$@" &>/dev/null; then echo "  [OK]   $desc"; else echo "  [FAIL] $desc"; fail=1; fi
}
check_not() {  # check_not "opis" polecenie... -> polecenie ma się NIE udać
  local desc=$1; shift
  if "$@" &>/dev/null; then echo "  [FAIL] $desc"; fail=1; else echo "  [OK]   $desc"; fi
}
in_group() { id -nG "$1" | tr ' ' '\n' | grep -qx "$2"; }
shell_is() { [ "$(getent passwd "$1" | cut -d: -f7)" = "$2" ]; }
as() { local u=$1; shift; runuser -u "$u" -- "$@"; }

section "Użytkownicy"
for u in developer1 developer2 tester1; do
  check "użytkownik $u istnieje"            id "$u"
  check "$u ma katalog domowy /home/$u"     test -d "/home/$u"
  check "$u ma powłokę /bin/bash"           shell_is "$u" /bin/bash
done

section "Grupy"
check     "developer1 należy do developers"   in_group developer1 developers
check     "developer2 należy do developers"   in_group developer2 developers
check     "tester1 należy do testers"         in_group tester1 testers
check_not "tester1 NIE należy do developers"  in_group tester1 developers

section "Uprawnienia $PROJECT_DIR"
check "właściciel: root"                   [ "$(stat -c %U "$PROJECT_DIR")" = root ]
check "grupa: developers"                  [ "$(stat -c %G "$PROJECT_DIR")" = developers ]
check "tryb: 770 (drwxrwx---)"             [ "$(stat -c %a "$PROJECT_DIR")" = 770 ]
check "ACL: group::rwx (grupa developers)"  sh -c "getfacl -p '$PROJECT_DIR' | grep -qx 'group::rwx'"
check "ACL: group:testers:r-x"             sh -c "getfacl -p '$PROJECT_DIR' | grep -qx 'group:testers:r-x'"

section "Test praktyczny: dostęp jako konkretni użytkownicy"
TEST_FILE="$PROJECT_DIR/.verify_test"
rm -f "$PROJECT_DIR"/.verify_*
check     "developer1 może utworzyć plik"            as developer1 touch "$TEST_FILE"
check     "developer2 może edytować plik developer1" as developer2 sh -c "echo test >> '$TEST_FILE'"
check     "tester1 może wylistować katalog"          as tester1 ls "$PROJECT_DIR"
check     "tester1 może czytać plik"                 as tester1 cat "$TEST_FILE"
check_not "tester1 NIE może tworzyć plików"          as tester1 touch "$PROJECT_DIR/.verify_tester"
check_not "tester1 NIE może edytować plików"         as tester1 sh -c "echo x >> '$TEST_FILE'"
check_not "inni (nobody) NIE mają dostępu"           as nobody ls "$PROJECT_DIR"
rm -f "$PROJECT_DIR"/.verify_*

section "Podsumowanie"
ls -la "$PROJECT_DIR"
groups developer1
if [ "$fail" -eq 0 ]; then
  echo "Wszystkie testy przeszły ✅"
else
  echo "Część testów nie przeszła ❌" >&2
fi
exit "$fail"
