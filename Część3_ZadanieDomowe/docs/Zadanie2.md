# Zadanie 2: Notatka o cudzysłowach

Ściąga z reguł cytowania w Bashu, sprawdzona doświadczalnie. Wyniki poniżej pochodzą z uruchomienia poleceń w katalogu `Część3_ZadanieDomowe/`. Polecenia do powtórzenia eksperymentu są w [`scripts/02-Note.sh`](../scripts/02-Note.sh).

## Materiał do eksperymentów

```
Część3_ZadanieDomowe/
├── Zadanie 2/        ← katalog ze spacją w nazwie
│   └── plik.txt
├── plik 1.txt        ← plik ze spacją w nazwie
├── plik.txt
└── plik2.txt
```

Zmienne:

```bash
wzor='plik*.txt'      # zmienna zawierająca znak *
kat="Zadanie 2"       # nazwa katalogu ze spacją
plik="plik 1.txt"     # nazwa pliku ze spacją
x="a    b"            # wartość z kilkoma spacjami
pusta=""              # pusta zmienna
```

Kod wyjścia sprawdzany przez `echo $?` (0 = sukces).

---

## Para 1: wzorzec `*.txt` wpisany wprost

| Polecenie | Wynik | Kod |
|---|---|---|
| `ls *.txt` | `plik 1.txt`<br>`plik.txt`<br>`plik2.txt` | 0 |
| `ls "*.txt"` | `ls: cannot access '*.txt': No such file or directory` | 2 |

**Dlaczego:** bez cudzysłowów powłoka rozwija `*.txt` w listę pasujących plików (**globbing**), zanim uruchomi `ls`. W cudzysłowach `ls` dostaje dosłowny napis `*.txt` i szuka pliku o takiej nazwie.

## Para 2: zmienna zawierająca `*`

| Polecenie | Wynik | Kod |
|---|---|---|
| `echo $wzor` | `plik 1.txt plik.txt plik2.txt` | 0 |
| `echo "$wzor"` | `plik*.txt` | 0 |

**Dlaczego:** globbing działa też na wartości zmiennej, jeśli nie jest w cudzysłowach. Uwaga: wynik `echo` wygląda jak **cztery** pliki (`plik`, `1.txt`, `plik.txt`, `plik2.txt`), a są trzy. Prawdę pokazuje `printf`, który wypisuje każdy argument osobno:

```
$ printf '[%s]\n' $wzor
[plik 1.txt]
[plik.txt]
[plik2.txt]
```

## Para 3: katalog ze spacją w `ls`

| Polecenie | Wynik | Kod |
|---|---|---|
| `ls $kat` | `ls: cannot access 'Zadanie': No such file or directory`<br>`ls: cannot access '2': No such file or directory` | 2 |
| `ls "$kat"` | `plik.txt` | 0 |

**Dlaczego:** bez cudzysłowów zachodzi **dzielenie na słowa (word splitting)** po spacjach. `ls` dostaje dwa argumenty, `Zadanie` i `2`, i szuka dwóch nieistniejących katalogów.

## Para 4: katalog ze spacją w `cd` (polecenie wbudowane)

| Polecenie | Wynik | Kod |
|---|---|---|
| `cd $kat` | `bash: cd: too many arguments` | 1 |
| `cd "$kat"` | przejście do `Zadanie 2` | 0 |

**Dlaczego:** ten sam mechanizm co w parze 3. `cd` przyjmuje jeden argument, a dostał dwa.

## Para 5: plik ze spacją

| Polecenie | Wynik | Kod |
|---|---|---|
| `ls -l $plik` | `ls: cannot access 'plik': No such file or directory`<br>`ls: cannot access '1.txt': No such file or directory` | 2 |
| `ls -l "$plik"` | `-rw-r--r-- 1 … 0 Dec 14 07:04 plik 1.txt` | 0 |

**Dlaczego:** nazwa `plik 1.txt` rozpada się na `plik` i `1.txt`. Gdyby w katalogu istniał plik `plik`, polecenie zadziałałoby **na niewłaściwym pliku** bez żadnego błędu.

## Para 6: pojedyncze vs podwójne cudzysłowy

| Polecenie | Wynik | Kod |
|---|---|---|
| `echo "$wzor"` | `plik*.txt` | 0 |
| `echo '$wzor'` | `$wzor` | 0 |

**Dlaczego:** w `"..."` zmienne **są** podstawiane, ale bez globbingu i dzielenia na słowa. W `'...'` nic nie jest interpretowane, więc dostajemy dosłownie `$wzor`.

## Para 7: wielokrotne spacje w wartości

| Polecenie | Wynik | Kod |
|---|---|---|
| `echo $x` | `a b` | 0 |
| `echo "$x"` | `a    b` | 0 |

**Dlaczego:** wartość jest dzielona na słowa `a` i `b`, a `echo` skleja argumenty jedną spacją. Dodatkowe spacje **znikają po cichu**.

## Para 8: pętla po wyniku `ls`

| Polecenie | Wynik | Kod |
|---|---|---|
| `for f in $(ls *.txt); do echo "-> $f"; done` | `-> plik`<br>`-> 1.txt`<br>`-> plik.txt`<br>`-> plik2.txt` | 0 |
| `for f in *.txt; do echo "-> $f"; done` | `-> plik 1.txt`<br>`-> plik.txt`<br>`-> plik2.txt` | 0 |

**Dlaczego:** wynik `$(ls ...)` bez cudzysłowów jest dzielony na słowa, więc `plik 1.txt` staje się dwoma „plikami”, których nie ma. Pętla wykonała się **4 razy zamiast 3**. Poprawnie: niech wzorzec rozwinie sama powłoka (`for f in *.txt`), a w środku pętli używaj `"$f"`.

## Para 9: pętla po katalogu ze spacją

| Polecenie | Wynik | Kod |
|---|---|---|
| `for f in $kat; do echo "-> $f"; done` | `-> Zadanie`<br>`-> 2` | 0 |
| `for f in "$kat"; do echo "-> $f"; done` | `-> Zadanie 2` | 0 |

**Dlaczego:** dzielenie na słowa. Pętla przeszła po dwóch nieistniejących nazwach, kod 0, zero ostrzeżeń.

## Para 10: test pustej zmiennej

| Polecenie | Wynik | Kod |
|---|---|---|
| `[ -n $pusta ] && echo niepusta \|\| echo pusta` | `niepusta` | 0 |
| `[ -n "$pusta" ] && echo niepusta \|\| echo pusta` | `pusta` | 0 |

**Dlaczego:** pusta zmienna bez cudzysłowów **znika całkowicie**, więc test zamienia się w `[ -n ]`. Test z jednym argumentem sprawdza tylko, czy napis `-n` jest niepusty, a jest. Test kłamie.

## Para 11: `find -name` ze wzorcem w zmiennej

| Polecenie | Wynik | Kod |
|---|---|---|
| `find . -name $wzor` | `find: paths must precede expression: 'plik.txt'` | 1 |
| `find . -name "$wzor"` | `./plik 1.txt`<br>`./plik.txt`<br>`./plik2.txt`<br>`./Zadanie 2/plik.txt` | 0 |

**Dlaczego:** powłoka rozwinęła `plik*.txt` w trzy nazwy, zanim uruchomiła `find`, więc `find` dostał nadmiarowe argumenty. W cudzysłowach wzorzec trafia do `find` nietknięty i to `find` dopasowuje go w całym drzewie, łącznie z podkatalogiem `Zadanie 2`.

---

## Cichy błąd: dlaczego jest groźniejszy od komunikatu

Najlepszy przykład to **para 8**:

```bash
for f in $(ls *.txt); do echo "-> $f"; done
# -> plik
# -> 1.txt        ← dwa nieistniejące pliki zamiast "plik 1.txt"
# -> plik.txt
# -> plik2.txt
# kod wyjścia: 0
```

Polecenie **zakończyło się sukcesem (kod 0), nie wypisało nic na stderr i zwróciło wiarygodnie wyglądający wynik**. Tymczasem plik `plik 1.txt` w ogóle nie został przetworzony, a w jego miejsce pojawiły się dwie fałszywe nazwy. Tak samo działają pary 7, 9 i 10.

Porównaj to z parami 3, 4, 5 i 11: tam brak cudzysłowów kończy się komunikatem błędu i niezerowym kodem, więc problem od razu widać.

Dlaczego cichy błąd jest groźniejszy:

- **Komunikat o błędzie zatrzymuje** albo przynajmniej zwraca uwagę. Niezerowy kod przerywa skrypt z `set -e` i oznacza krok w CI na czerwono. **Cichy błąd przechodzi dalej** i wszystkie kontrole są zielone.
- Skrypty w **cronie, CI/CD i automatyzacji** nikt nie ogląda na żywo. Jedynym sygnałem problemu jest kod wyjścia, a tu wynosi 0.
- Zły wynik **płynie do kolejnych kroków**: backup pomija pliki ze spacją w nazwie, sprzątanie usuwa nie to, co trzeba, raport jest niepełny. Zauważasz to dopiero, gdy brakuje danych.
- Błąd **zależy od danych, a nie od kodu**: skrypt działa, dopóki ktoś nie utworzy pliku ze spacją, więc trudno go odtworzyć.
- Skrajny przypadek: `rm -rf $katalog/*` przy pustej zmiennej `katalog` zamienia się w `rm -rf /*`. **Tego nie należy testować.**

---

## Ściąga

1. **Zawsze cytuj zmienne:** `"$zmienna"`. To domyślna, bezpieczna forma.
2. **`"..."`** podstawia zmienne i `$(...)`, ale blokuje dzielenie na słowa i globbing.
3. **`'...'`** to tekst dosłowny, nic nie jest interpretowane.
4. **Wzorce przeznaczone dla programu** (`find -name`, `grep`) zawsze w cudzysłowach, żeby nie rozwinęła ich powłoka.
5. **Nie pętluj po `$(ls)`**, tylko po wzorcu: `for f in *.txt; do ... "$f" ...; done`.
6. **Bez cudzysłowów tylko świadomie**, gdy *chcę* globbingu, np. `ls *.txt`.
7. **Szybki test:** `printf '[%s]\n' $zmienna` pokazuje, na ile argumentów rozpadnie się zmienna.
