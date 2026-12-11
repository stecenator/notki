---
icon: lpar
---

# Logiczne Partycje

## Kopiowanie pomiędzy maszynami

Partycje można przenosić na kilka sposobów:

- LPM - _Logical Partition Mobility_
- _Remote Restart_ - Niby fajne, ale:
    - Pudłą muszą być zgodne: to samo CPU
    - Fimrłery 
    - Wszystkio 100% zwirtualizowane (u mnie też).

Ja tutaj opiszę metodę "na piechotę", którą stosuję przy migracjach pomiędzy bardzo różnymi pudałmi i większości obchodzi ograniczenia LPM i Remote Restart.

!!! Danger "Uwaga!"

    LPAR po skopiowaniu tym sposobem będzie miał ==te same WWWPNy i MAC adresy==!

!!! Note

    Ta procedura działa dla całkowicie zwirtualizowanych LPARów.

1. Ściągnij profil migrowanego LPARu.

    Na HMC:

    ```bash
    lssyscfg -r prof  -m PUDŁO --filter lpar_names=LPAR
    ```

    albo zgrabniej, od razu na stacji roboczej, bo potem ten plik będzie trzeba zmienić:

    ```bash
    $ ssh hmc "lssyscfg -r prof  -m PUDŁO --filter lpar_names=LPAR" > profil.lpar
    ```

1. Wypruj z pliku `profil.lpar` zbędne informacje, które uczyną go niestrawnym dla komendy `mksyscfg`. Wyhalucyniłem sobie do tego skrypt [`prep_lpar_prof`](#wycinanie-zbednych-atrybutow-z-profilu).

    ```bash
    prep_lpar_prof profil.lpar --drop-id -o profil.mksyscfg
    ```

1. Zidentyfikuj sloty wirtualnych kart FC. Będą potrzebne do tworzenia odpowiednich kart typu `vfchost`.



### Skrypty

#### Wycinanie zbędnych atrybutów z profilu

```python title="prep_lpar_prof"
--8<-- "scripts/prep_lpar_prof"
```

