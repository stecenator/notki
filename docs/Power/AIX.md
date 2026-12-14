---
icon: AIX-old
---

# AIX

Mój ulubiony szablon pliku `.kshrc`. Na VIOSie z resztą też :shrug:.

```sh title=".kshrc"
--8<-- "Power/template/kshrc_template.sh"
```

### Ulinoxowienie AIXa

Ale `bash` jest fajniejszy. Podczas logowania czyta plik `.bash_profile`, dlatego jełśi chcesz mieć login shell "bash", to:

```bash title="~/.bash_profile"
--8<-- "scripts/aix_bash_profile"
```

A `.bashrc` wygląda tak:

```bash title="~/.bashrc"
--8<-- "scripts/aix_bashrc"
```

!!! Tip 

    Jeśli `chsh` nie pokazuje Basha jako shella możliwego do ustawianie, upewnij się, że scieżka `/opt/freeware/bin/bash` jest dopisana do stanzy `usw` w pliku `/etc/security/login.cfg`. Tak jest np w AIX 7.2. A w 7.3 jest już ładnie :smile:.


---

#### DNF

Dnf na AIXie można instalować na dwa sposoby. Lokalnie z krążka scięgnießego z ESS albo skryptem ze strony IBM. 

##### Instalcja z DVD

1. Zamontuj krążek np z VIOSa. W poniższym przykładzie, to jest `cd1`:

    ```sh title="Montowanie DVD na AIX"
    mount -V cdrfs -o ro /dev/cd1 /mnt
    ```

1. Upewnij się, że `/tmp` i `/opt` jest przynajmniej po 1G wolnego miejsca. W razie potrzeby dodaj. (tutaj dodaję po 2G):

    ```sh title="Rozszerzanie fileystemu pod AIXem"
    chfs -a size=+2G /opt
    chfs -a size=+2G /tmp
    ```

1. Przejdź do `/mnt/ezinstall/ppc` i puść sktypt `dnf_aixtoolbox_local.sh`

    ```sh title="Instlacja DNF z lokalnego nośnika"
    ./dnf_aixtoolbox_local.sh /mnt
    ```

    !!! Note "Ważne"
        Jako prametr nalezy podać punk montowania DVD z Toolboxem.

##### Instalacja z Internetu

1. Sciągnij [skrypt](https://public.dhe.ibm.com/aix/freeSoftware/aixtoolbox/ezinstall/ppc/dnf_aixtoolbox.sh)

1. Odpal go: 

    ```bash
    ./dnf_aixtoolbox.sh -y
    ```

    Może marudzić na certyfikat, wtedy: 

    ```bash
    export PERL_LWP_SSL_VERIFY_HOSTNAME=0 ; ./dnf_aixtoolbox.sh -y
    ```