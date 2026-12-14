# Eksploracja systemu plików Linuksa

Notatki do zadania 3. Wszystkie polecenia są zebrane w skrypcie
[`scripts/03-explore.sh`](../scripts/03-explore.sh). Pełny wynik każdego
uruchomienia jest widoczny w zakładce **Actions** (job „Zadanie 3 – eksploracja systemu plików”).

## `/etc` – konfiguracja systemu

- Tu znajdują się pliki konfiguracyjne całego systemu i usług. Są to zwykłe pliki
  tekstowe, które można edytować w edytorze.
- Ważniejsze pliki:
  | Plik | Do czego służy |
  |---|---|
  | `/etc/os-release` | nazwa i wersja dystrybucji |
  | `/etc/passwd` | lista kont użytkowników (login, UID, katalog domowy, powłoka) |
  | `/etc/shadow` | hasze haseł (czytać może tylko root) |
  | `/etc/group` | grupy i ich członkowie, tu widać np. `developers:x:1003:developer1,developer2` |
  | `/etc/hostname`, `/etc/hosts` | nazwa maszyny i lokalne mapowanie nazw na adresy IP |
  | `/etc/apt/` | źródła pakietów dla `apt` |
  | `/etc/ufw/` | konfiguracja firewalla |
- Polecenia `useradd` i `groupadd` z zadania 2 dopisują nowe wiersze do `/etc/passwd`
  i `/etc/group`.

## `/var/log` – logi

- Tu trafiają logi systemu i usług. Ten katalog rośnie z czasem, dlatego logi są
  rotowane (`logrotate`, pliki `*.1`, `*.gz`).
- Ważniejsze pliki:
  - `syslog` – ogólny log systemu,
  - `auth.log` – logowania, `sudo` i zmiany kont,
  - `dpkg.log`, `apt/history.log` – historia instalacji pakietów (tu widać wynik zadania 1),
  - `ufw.log` – zdarzenia firewalla.
- Na systemach z systemd część logów jest w dzienniku binarnym. Odczytuje się je przez `journalctl`.

## `/proc` – wirtualny system plików

- `/proc` nie leży na dysku. To widok na struktury jądra, który jądro generuje
  w momencie odczytu, dlatego większość plików ma rozmiar 0, a i tak zwraca treść.
- Każdy działający proces ma katalog `/proc/<PID>/` (np. `cmdline`, `status`, `fd/`).
  Z tych danych korzystają `ps`, `top` i `htop`.
- Przydatne pliki:
  | Plik | Co zawiera | Narzędzie, które z niego korzysta |
  |---|---|---|
  | `/proc/cpuinfo` | informacje o procesorze | `lscpu` |
  | `/proc/meminfo` | zużycie pamięci | `free -h` |
  | `/proc/loadavg` | średnie obciążenie z 1, 5 i 15 minut | `uptime` |
  | `/proc/version` | wersja jądra | `uname -a` |
  | `/proc/mounts` | zamontowane systemy plików | `df -h`, `mount` |

## Gdzie jest konfiguracja Gita?

Git czyta konfigurację z trzech poziomów. Poziom niższy nadpisuje wyższy:

| Poziom | Plik | Polecenie |
|---|---|---|
| systemowy | **`/etc/gitconfig`** | `git config --system` |
| globalny (użytkownik) | `~/.gitconfig` | `git config --global` |
| lokalny (repozytorium) | `.git/config` | `git config --local` |

Systemowy plik `gitconfig` jest w katalogu **`/etc`**. Na świeżo zainstalowanym Ubuntu
może go jeszcze nie być, bo powstaje dopiero po pierwszym `git config --system ...`.
Najprościej sprawdzić, skąd git bierze każde ustawienie, poleceniem:

```bash
git config --list --show-origin
```

## Zajętość katalogów w `/var`

```bash
sudo du -sh /var/*
```

Wnioski:
- najwięcej miejsca zajmują zwykle `/var/cache` (głównie `apt/archives`, czyli pobrane
  paczki `.deb`, które można wyczyścić przez `sudo apt clean`) i `/var/lib`
  (bazy danych pakietów `dpkg`/`apt`, dane usług, np. `/var/lib/docker`),
- `/var/log` trzeba obserwować na serwerach, bo bez rotacji logi potrafią zapełnić dysk,
- `/var/tmp` to pliki tymczasowe, które w przeciwieństwie do `/tmp` przetrwają restart.

## Monitorowanie zasobów

| Polecenie | Co pokazuje |
|---|---|
| `df -h` | zajętość systemów plików (dysków) |
| `du -sh <katalog>` | rozmiar konkretnego katalogu |
| `free -h` | pamięć RAM i swap |
| `ps aux --sort=-%mem` | procesy posortowane według zużycia pamięci |
| `htop` | interaktywny podgląd procesów, CPU i pamięci |
| `uptime` | czas działania i obciążenie systemu |
