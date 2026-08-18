# Český hlasový balíček pro Dreame

> Neoficiální český hlasový balíček pro robotické vysavače Dreame s podporou instalace přes integraci Dreame Vacuum v Home Assistantu.

## Použitá integrace

Balíček se instaluje pomocí akce `dreame_vacuum.vacuum_install_voice_pack` z integrace [Tasshack/dreame-vacuum](https://github.com/Tasshack/dreame-vacuum).

## Stav projektu

České texty jsou po jazykové korektuře. Na Dreame L40s Pro Ultra byly úspěšně
ověřeny věcná i vtipná varianta hlasu `cs-CZ-VlastaNeural`.

- K dispozici jsou věcná Vlasta, věcný Antonín a samostatná vtipná Vlasta.

- Hlas: Vlasta (ženský hlas Azure Neural).
- Poslední kontrola CSV: 594 kódů, z toho 583 mluvených hlášek a 11 systémových zvukových efektů.
- Test potvrdil aktivní `voice_packet_id: cs`; toto vydání je určeno pro komunitní použití.

## Co balíček obsahuje

- 583 českých hlasových hlášek ve formátu OGG/Vorbis.
- 11 původních systémových zvukových efektů, které robot používá místo syntetického hlasu.
- Tar.gz archiv, kontrolní součet MD5 a velikost archivu v bajtech pro instalaci.

## Varianty ve vydání v1.1.0

| Balíček | Hlas a styl | MD5 | Velikost |
| --- | --- | --- | ---: |
| `dreame_cs_antonin_v1.1.0.tar.gz` | Antonín, věcná čeština | `b5a4d6350fc1711fe9460f9637d488ac` | 12 122 780 B |
| `dreame_cs_vlasta_vtipny_v1.1.0.tar.gz` | Vlasta, mírně vtipná čeština | `add9e905331329e064bbc40214c3d6dd` | 14 014 526 B |

Oba archivy jsou součástí [vydání v1.1.0](https://github.com/PeterkoCZ91/dreame-cs-voice-pack/releases/tag/v1.1.0).
Vtipná varianta mění jen 43 běžných stavových hlášek; chyby, bezpečnostní pokyny,
údržba a informace o baterii či vodě zůstávají věcné. Přesný seznam změn je v
souboru [dreame_cs_vtipny_balicek_navrh.md](dreame_cs_vtipny_balicek_navrh.md).

## Kompatibilita

- Připraveno pro Dreame L40s Pro Ultra.
- Formát vychází z veřejně ověřeného maďarského balíčku pro jiné modely Dreame.
- Než balíček použijete na jiném modelu, ověřte si, že vaše integrace nabízí akci `dreame_vacuum.vacuum_install_voice_pack`.

## Před instalací

1. Používejte aktuální zálohu konfigurace Home Assistantu.
2. Uložte si URL, MD5 a velikost balíčku, který budete instalovat.
3. Počítejte s tím, že jde o komunitní, neoficiální balíček. Instalaci provádíte na vlastní odpovědnost.

## Instalace přes Home Assistant

1. Stáhněte nebo otevřete zveřejněný archiv balíčku.
2. Ověřte jeho MD5 a velikost podle hodnot u vydání.
3. V Home Assistantu otevřete Nástroje pro vývojáře → Akce a spusťte:

```yaml
action: dreame_vacuum.vacuum_install_voice_pack
target:
  entity_id: vacuum.vase_entita
data:
  lang_id: cs
  url: https://github.com/PeterkoCZ91/dreame-cs-voice-pack/releases/download/v1.0.0/dreame_cs_vlasta_v1.0.0.tar.gz
  md5: "6d7f5d0718a75be81effd3e8576b0c4d"
  size: 13828789
```

4. Po dokončení zkontrolujte atribut `voice_packet_id` entity vysavače. Očekávaná hodnota je `cs`.

## Aktualizace balíčku

Každé vydání má vlastní URL, MD5 a velikost. Tyto tři hodnoty vždy používejte ze stejného vydání.

## Návrat k původnímu hlasu

Hlas lze změnit zpět v aplikaci Dreame nebo opětovnou instalací známého původního balíčku. Před experimentem si proto poznamenejte aktuálně používaný hlas a jeho zdroj.

## Řešení potíží

- Pokud instalace hlásí chybu integrity, zkontrolujte URL, MD5 a velikost v bajtech.
- Pokud se robot po instalaci stále ozývá anglicky, ověřte atribut `voice_packet_id` a restartujte integraci až poté, co se instalace opravdu dokončí.
- Pokud váš model akci instalace nenabízí, balíček neinstalujte naslepo.

## Licence a poděkování

Systémové zvukové efekty a struktura balíčku vycházejí z projektu [v1k70rk4/dreame_hu_tts](https://github.com/v1k70rk4/dreame_hu_tts), který je vydaný pod licencí MIT. Text licence je v souboru [LICENSE](LICENSE).

## Bezpečnost a soukromí

- Balíček neobsahuje přístupové tokeny, klíče ani osobní údaje.
- Nikdy nezveřejňujte vlastní token Home Assistantu ani klíč Azure Speech.
