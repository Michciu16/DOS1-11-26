#!/usr/bin/env bash
# Zadanie 1 - Mapa mojej powłoki
# Tworzenie folderu i pliku do zapisu tabeli
mkdir ~/devops-kurs/lekcja-03 && cd ~/devops-kurs/lekcja-03/
printf '| Polecenie | poziom hierarchii (type -t) | Lokalizacja (command -v / which) | Pakiet |\n|---|---|---|---|\n' > ~/devops-kurs/lekcja-03/mapa-powloki.md

# wybrane 5 poleceń do opisania: ls python3 cd man grep
# dwie drogi: type -a ls | tail -n 2 | head -n 1 lub which ls do uzyskania ścieżki pliku
# dpkf -S /usr/bin/ls do uzyskania informacji o pakiecie
# cześć z polecen jest systemowa cześć jest funkcją a cześć ma aliasy przed dodaniem wiersza 
# należy zbadać poleceniem type -t
type -t ls
type -t python3
type -t cd
type -t man 
type -t grep
# polecenie ed oraz echo to polecenia systemowe 
echo "| ls | $(type -t ls) | $(command -v ls) | $(dpkg -S '*bin/ls' | cut -d: -f1 | head -1) |" | tee -a ~/devops-kurs/lekcja-03/mapa-powloki.md
echo "| python3 | $(type -t python3) | $(command -v python3) | $(dpkg -S '*bin/python3' | cut -d: -f1 | head -1) |" | tee -a ~/devops-kurs/lekcja-03/mapa-powloki.md
echo "| cd | $(type -t cd) | $(type cd) | bash |" | tee -a mapa-powloki.md
echo "| man | $(type -t man) | $(which man) | $(dpkg -S '*bin/man' | cut -d: -f1 | head -1) |" | tee -a mapa-powloki.md
echo "| grep | $(type -t grep) | $(command -v grep) | $(dpkg -S '*bin/grep' | cut -d: -f1 | head -1) |" | tee -a ~/devops-kurs/lekcja-03/mapa-powloki.md

#Dopytać prowadzącego co w przypadku lokalizacji czy samo stwierdzenie "cd is a shell builtin" wystarczy