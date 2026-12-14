#!/usr/bin/env bash
# Zadanie 2 - Notatka o cudzysłowach
# Uruchamiać z katalogu Część3_ZadanieDomowe: bash scripts/02-Note.sh
# Wyniki opisane w docs/Zadanie2.md

wzor='plik*.txt'   # zmienna ze znakiem *
kat="Zadanie 2"    # katalog ze spacją
plik="plik 1.txt"  # plik ze spacją
x="a    b"         # kilka spacji w wartości
pusta=""           # pusta zmienna

# wypisuje polecenie, jego wynik (razem z błędami) i kod wyjścia
run() { echo "\$ $1"; eval "$1" 2>&1; echo "(kod: $?)"; echo; }

echo "## Para 1: wzorzec wpisany wprost"
run 'ls *.txt'
run 'ls "*.txt"'

echo "## Para 2: zmienna zawierająca *"
run 'echo $wzor'
run 'echo "$wzor"'
run 'printf "[%s]\n" $wzor'

echo "## Para 3: katalog ze spacją w ls"
run 'ls $kat'
run 'ls "$kat"'

echo "## Para 4: katalog ze spacją w cd (w podpowłoce, żeby nie zmieniać katalogu skryptu)"
run '(cd $kat)'
run '(cd "$kat" && pwd)'

echo "## Para 5: plik ze spacją"
run 'ls -l $plik'
run 'ls -l "$plik"'

echo "## Para 6: pojedyncze vs podwójne cudzysłowy"
run 'echo "$wzor"'
run "echo '\$wzor'"

echo "## Para 7: wielokrotne spacje"
run 'echo $x'
run 'echo "$x"'

echo "## Para 8: pętla po wyniku ls (cichy błąd)"
run 'for f in $(ls *.txt); do echo "-> $f"; done'
run 'for f in *.txt; do echo "-> $f"; done'

echo "## Para 9: pętla po katalogu ze spacją"
run 'for f in $kat; do echo "-> $f"; done'
run 'for f in "$kat"; do echo "-> $f"; done'

echo "## Para 10: test pustej zmiennej"
run '[ -n $pusta ] && echo niepusta || echo pusta'
run '[ -n "$pusta" ] && echo niepusta || echo pusta'

echo "## Para 11: find -name ze wzorcem w zmiennej"
run 'find . -name $wzor'
run 'find . -name "$wzor"'
