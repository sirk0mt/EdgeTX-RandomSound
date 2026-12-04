# EdgeTX-RandomSound

EdgeTX-RandomSound to zestaw skryptów Lua pozwalający przypisać osiem niezależnych źródeł losowych dźwięków do funkcji specjalnych nadajnika EdgeTX.

Każdy slot może odtwarzać pliki WAV:

- z całego wskazanego folderu, albo
- z własnej, ręcznie wybranej listy plików.

## Jak działa

Repozytorium zawiera:

- `SCRIPTS/TOOLS/RandomSound.lua` — narzędzie konfiguracyjne,
- `SCRIPTS/RNDSND/core.lua` — wspólna logika losowania,
- `SCRIPTS/RNDSND/cfg.lua` — odczyt i zapis ustawień,
- `SCRIPTS/FUNCTIONS/rs1.lua` do `SCRIPTS/FUNCTIONS/rs8.lua` — skrypty dla kolejnych slotów.

Po aktywacji skrypt wybiera losowy plik z konfiguracji slotu i uruchamia go przez `playFile()`. Kolejne losowanie w jednym uruchomieniu skryptu jest blokowane; skrypt musi zostać ponownie uruchomiony, aby odtworzyć kolejny dźwięk. Po odznaczeniu skryptu i ponownym zaznaczeniu zostanie wykonana kolejna próba losowania.

Skrypty nie powtarzają tego samego pliku dwa razy z rzędu, gdy w wybranym źródle znajdują się co najmniej dwa dostępne pliki.

## Instalacja

1. Pobierz zawartość repozytorium.
2. Skopiuj cały katalog `SCRIPTS` na kartę SD nadajnika, tak aby zachować strukturę:

   ```text
   /SCRIPTS/
   ├── TOOLS/
   │   └── RandomSound.lua
   ├── FUNCTIONS/
   │   ├── rs1.lua
   │   ├── ...
   │   └── rs8.lua
   └── RNDSND/
       ├── cfg.lua
       └── core.lua
   ```

3. Umieść pliki WAV w katalogu `/SOUNDS` lub dowolnym jego podfolderze.
4. Uruchom ponownie EdgeTX lub odśwież listę skryptów.

Pliki audio powinny być kompatybilne z odtwarzaniem EdgeTX. Skrypt rozpoznaje pliki o rozszerzeniu `.wav`.

## Konfiguracja

### Narzędzie Random Sound

W EdgeTX uruchom narzędzie:

```text
TOOLS -> Random Sound
```

Ekran główny zawiera osiem pozycji `rs1`–`rs8`.

1. Wybierz slot.
2. Ustaw tryb:
   - **FOLDER** — losuj wszystkie pliki `.wav` bezpośrednio z wybranego folderu,
   - **LISTA PLIKOW** — losuj tylko z wybranej ręcznie listy plików.
3. W trybie folderu przejdź do katalogu i wybierz `Wybierz: N wav`.
4. W trybie listy wybierz `Lista plikow`, a następnie `Dodaj pliki` i zaznacz właściwe pliki WAV.
5. Aby wyczyścić slot, użyj opcji **Wyczysc slot**.

Zmiany są zapisane natychmiast po wyborze opcji.

### Sposób sterowania

Interfejs narzędzia obsługuje standardowe zdarzenia EdgeTX:

- `NEXT` / `NEXT_REPT` — przejście do następnej pozycji,
- `PREV` / `PREV_REPT` — przejście do poprzedniej pozycji,
- `ENTER` — wybór pozycji,
- `EXIT` — powrót do poprzedniego ekranu.

## Podłączenie do funkcji specjalnych

Każdy slot należy przypisać osobno w ustawieniach modelu EdgeTX:

1. Otwórz **Funkcje specjalne** modelu.
2. Dodaj funkcję **Lua Script**.
3. Wybierz odpowiedni skrypt:
   - `rs1.lua` dla slotu 1,
   - `rs2.lua` dla slotu 2,
   - ...
   - `rs8.lua` dla slotu 8.
4. Powiąż funkcję z przełącznikiem, przyciskiem lub innym zdarzeniem.

Przykład:

```text
Fun. specjalna: Lua Script
Nazwa/skrypt: rs3.lua
Warunek: SWA Up
```

W ten sposób slot 3 może mieć inny zestaw dźwięków niż slot 1, 2 lub 4–8.

## Plik konfiguracji

Ustawienia są przechowywane na karcie SD w:

```text
/SCRIPTS/RNDSND/config.txt
```

Format jest czytelny i może być również edytowany ręcznie:

```text
1.mode=folder
1.folder=/SOUNDS/pl/

2.mode=list
2.file=/SOUNDS/pl/a.wav
2.file=/SOUNDS/pl/b.wav
```

Obsługiwane wartości:

- `1.mode=folder` — losowanie z folderu,
- `1.mode=list` — losowanie z listy plików,
- `1.folder=/sciezka/do/folderu` — folder źródłowy,
- `1.file=/sciezka/do/pliku.wav` — jeden plik z listy.

Czytnik obsługuje także starszy format `1=/folder`.

## Zachowanie losowania

- Tryb folderu odczytuje bieżącą zawartość folderu przy każdym uruchomieniu.
- Tryb listy wybiera tylko istniejące pliki wymienione w konfiguracji.
- Ukryte nazwy rozpoczynające się od `.` są pomijane.
- Powtórzenie tej samej ścieżki jest wybierane ponownie dopiero po losowaniu innego pliku.
- Brak dostępnych plików oznacza ciche zakończenie bez odtworzenia dźwięku.
- Zmiany wykonane narzędziem są od razu widoczne dla skryptów funkcyjnych.