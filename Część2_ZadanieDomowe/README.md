# Linux – zadania 1–3

[![Linux – zadania](https://github.com/Michciu16/DOS1-11-26/actions/workflows/linux-tasks.yml/badge.svg)](https://github.com/Michciu16/DOS1-11-26/actions/workflows/linux-tasks.yml)

| Zadanie | Skrypt |
|---|---|
| 1. Instalacja i konfiguracja (apt, narzędzia, ufw) | [`scripts/01-setup.sh`](scripts/01-setup.sh) |
| 2. Użytkownicy, grupy, uprawnienia `/home/project` | [`scripts/02-users.sh`](scripts/02-users.sh) |
| 2. Automatyczna weryfikacja | [`scripts/verify.sh`](scripts/verify.sh) |
| 3. Eksploracja systemu plików | [`scripts/03-explore.sh`](scripts/03-explore.sh), notatki: [`docs/filesystem-notes.md`](docs/filesystem-notes.md) |

## Jak sprawdzić

**Bez instalowania czegokolwiek:** otwórz zakładkę **Actions** w repozytorium. Przy każdym
pushu GitHub uruchamia skrypty w dwóch środowiskach:
- **Ubuntu VM** – prawdziwa maszyna wirtualna z Ubuntu 24.04, wykonują się wszystkie kroki, także `ufw`,
- **kontener Docker** – czysty obraz `ubuntu:24.04`.

Każdy krok ma osobny log z wynikami (`df -h`, `free -h`, `ufw status`, `ls -la /home/project`,
`groups`, `getfacl`, `du -sh /var/*`).

**Lokalnie w Dockerze:**
```bash
docker build -t linux-zadania Część2_ZadanieDomowe/
docker run --rm linux-zadania
```

**Na Ubuntu / WSL** (zmienia system, najlepiej uruchamiać na maszynie testowej):
```bash
sudo bash Część2_ZadanieDomowe/scripts/run-all.sh
```

Skrypty można uruchamiać wielokrotnie: istniejących użytkowników i grup nie tworzą ponownie.

## Decyzje i uwagi

### Uprawnienia testerów (ACL)
Treść zadania wymaga jednocześnie `drwxrwx--- root developers` oraz odczytu dla grupy `testers`.
Katalog w Linuksie ma tylko **jedną** grupę, więc przy samym `chmod` testerzy wpadają do
„pozostałych” i nie mają dostępu. Rozwiązanie: **ACL**.

```bash
chown root:developers /home/project
chmod 770 /home/project                         # drwxrwx---
setfacl -m g:testers:r-x /home/project          # testers: tylko odczyt
setfacl -d -m g:developers:rwx /home/project    # nowe pliki: developers mogą edytować
setfacl -d -m g:testers:r-x /home/project       # nowe pliki: testers tylko czytają
```

W efekcie `ls -la` pokazuje `drwxrwx---+`. Znak `+` oznacza, że katalog ma dodatkowe wpisy ACL
(widać je przez `getfacl /home/project`). Testerzy dostają `r-x`, a nie `r--`, bo bez prawa `x`
nie można wejść do katalogu ani otworzyć znajdujących się w nim plików.

Domyślne ACL (`-d`) sprawiają, że plik utworzony przez `developer1` może edytować `developer2`.
Bez nich nowy plik należałby do prywatnej grupy `developer1` i reszta zespołu nie mogłaby go zmieniać.

### Firewall w Dockerze
`ufw` steruje regułami iptables w jądrze, a kontener nie ma do nich dostępu bez `--privileged`.
Dlatego w kontenerze ten krok jest pomijany, a w pełni wykonuje się w jobie „Ubuntu VM”.

### Dlaczego Ubuntu, a nie Alpine
Polecenia z zadania (`apt`, `useradd`, `ufw`) są typowe dla Debiana i Ubuntu. Alpine używa `apk`
i `adduser`, więc trzeba by było przepisać rozwiązanie.
