# Backup maszyny Windows 11 na libvirt/KVM

Windows 11 wymaga UEFI (OVMF) i TPM 2.0 (`swtpm`). Poza obrazem dysku trzeba więc zachować także stan firmware i TPM, inaczej odtworzenie nie będzie wierne.

## Co skopiować

| Element | Typowa ścieżka | Po co |
|---|---|---|
| **Definicja VM (XML)** | `virsh dumpxml --inactive --security-info win11 > win11.xml` | Konfiguracja sprzętu, UUID, adresy MAC, kontrolery, odniesienia do dysków i NVRAM. |
| **Dyski VM** | `/var/lib/libvirt/images/win11.qcow2` (zobacz `virsh domblklist win11`) | Dane. Dotyczy też dodatkowych dysków i ewentualnego ISO ze sterownikami virtio. |
| **NVRAM UEFI** | `/var/lib/libvirt/qemu/nvram/win11_VARS.fd` | Zmienne UEFI: kolejność bootowania, wpisy Boot####, klucze Secure Boot. Bez tego pliku VM zwykle wystartuje z czystym NVRAM, a Windows może nie wystartować lub będzie wymagał naprawy bootloadera. |
| **Stan TPM (swtpm)** | `/var/lib/libvirt/swtpm/<UUID>/tpm2/` (np. `tpm2-00.permall`) | Klucze TPM. Bez nich BitLocker, Windows Hello i aktywacja powiązana ze sprzętem przestaną działać. |
| **Firmware (OVMF_CODE)** | `/usr/share/edk2/ovmf/OVMF_CODE*.fd` | Zwykle nie trzeba kopiować, bo to część pakietu. Zanotuj wersję pakietu i ścieżkę z `<loader>` w XML. |

Opcjonalnie:

- **Sieci i pule libvirt**, jeśli VM ich używa: `virsh net-dumpxml <net>`, `virsh pool-dumpxml <pool>`.
- **Snapshoty**: `virsh snapshot-list win11` i `virsh snapshot-dumpxml`. Snapshoty wewnętrzne qcow2 siedzą w pliku dysku, a metadane w `/var/lib/libvirt/qemu/snapshot/win11/`.
- **Klucze odzyskiwania BitLocker**: zapisz osobno, poza backupem VM.

## Przykładowy skrypt

```bash
VM=win11
DST=/backup/$VM/$(date +%F)
mkdir -p "$DST"

virsh shutdown $VM    # poczekaj aż VM się wyłączy (virsh domstate $VM)

virsh dumpxml --inactive --security-info $VM > $DST/$VM.xml

# dyski (lista: virsh domblklist $VM --details)
cp --sparse=always /var/lib/libvirt/images/$VM.qcow2 $DST/

# NVRAM
cp /var/lib/libvirt/qemu/nvram/${VM}_VARS.fd $DST/

# TPM
UUID=$(virsh domuuid $VM)
cp -a /var/lib/libvirt/swtpm/$UUID $DST/swtpm

sha256sum $DST/* > $DST/SHA256SUMS
```

## Odtwarzanie

1. Przywróć pliki na te same ścieżki. Jeśli ścieżki są inne, popraw je w XML (`<source file>`, `<nvram>`).
2. Skopiuj stan swtpm do `/var/lib/libvirt/swtpm/<UUID>/` i ustaw właściciela `tss:tss`.
3. `virsh define win11.xml`, a potem `virsh start win11`.
4. Na hostach z SELinux: `restorecon -Rv /var/lib/libvirt`.

## Uwagi

- **Spójność**: najlepiej kopiować wyłączoną VM. Kopia działającej VM wymaga snapshotu (`virsh snapshot-create-as --disk-only --quiesce`, wymaga qemu-guest-agent) albo `virsh backup-begin` (libvirt ≥ 7.2, backup przyrostowy przez QEMU). Przy `--disk-only` NVRAM i TPM kopiuj w tym samym momencie.
- **Pliki sparse**: kopiuj z `--sparse=always` lub użyj `qemu-img convert -O qcow2`. Zobacz [qemu-img](qemu-img.md).
- **Łańcuch backing file**: jeśli dysk ma overlay, skopiuj cały łańcuch. Sprawdzisz to przez `qemu-img info --backing-chain`.
- **Zmiana hosta**: odtworzenie wymaga zgodnej wersji QEMU/libvirt oraz dostępnych pakietów OVMF i swtpm. Typ maszyny (`pc-q35-x.y`) zapisany w XML musi być obsługiwany.
