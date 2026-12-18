# Grimoire Launcher – Katalog

Dieses Repo liefert dem [Grimoire Launcher](https://github.com/Trobikus/grimoire-launcher) die Liste der Spiele im Store-Tab.

Der Launcher lädt beim Start (Timeout 5 s, max. 1 MiB):

    https://raw.githubusercontent.com/Trobikus/launcher-catalog/main/catalog.json

**Das Repo muss dafür öffentlich sein.** Fehlt die Datei, ist sie ungültig oder nicht signiert, nutzt der Launcher stillschweigend seinen eingebauten Katalog (Ashen Crown, Archiv des Vergessens).

## Dateien

| Datei | Zweck |
|---|---|
| `payload.json` | Quelle: die Spieleliste (hier bearbeiten) |
| `payload.example.json` | Beispiel für einen Eintrag |
| `sign.ps1` | Signiert `payload.json` zu `catalog.json` |
| `catalog.json` | **Signierte Hülle**, die der Launcher lädt (nie von Hand editieren) |

## Eintrag hinzufügen

1. In `payload.json` unter `games` einen Eintrag ergänzen:
   - `publisherId`: `grimoire-interactive`
   - `owner` / `name`: GitHub-Repo des Spiels (nur `A-Za-z0-9._-`)
   - `title` (max. 120 Zeichen), `description` (max. 2000)
   - `assetPattern` (optional): Dateiname des Release-Assets, z. B. `spiel.zip`
   - `coverUrl` (optional): nur `https` auf `raw.githubusercontent.com`, `objects.githubusercontent.com` oder `grimoire-interactive.de`
   - Keine zusätzlichen Felder, sonst wird der **ganze** Katalog verworfen. Gleiches gilt für einen einzigen ungültigen Eintrag oder doppelte `owner/name`.
2. Das Spiel-Repo muss in `src-tauri/src/trust/trust_config.json` des Launchers unter dem Publisher `grimoire-interactive` → `repos` stehen. Sonst lehnt der Launcher den Katalog ab. Das erfordert einen neuen Launcher-Release.
3. Das Spiel-Release braucht pro Asset ein `<asset>.manifest.json` (signiert, siehe `docs/TRUST_KEY_MANAGEMENT.md` im Launcher-Repo). Ohne Manifest ist ein Spiel nach dem 2027-06-30 nicht mehr installierbar (Übergangsregel nur für die beiden Startspiele).
4. Signieren: `.\sign.ps1 -LauncherRepo <Pfad> -KeyFile <privater Schlüssel> -KeyId <keyId>`
5. `payload.json` und `catalog.json` committen und nach `main` pushen. Der Launcher holt den Katalog beim nächsten Start.

## Einmalige Einrichtung (Signaturschlüssel)

Der Launcher akzeptiert nur Kataloge, die mit einem in `trust_config.json` eingetragenen Schlüssel signiert sind. Dort ist aktuell `keys` noch leer. Daher wird ein Remote-Katalog erst akzeptiert, wenn:

1. `cargo run --example sign_tool -- keygen <pfad>/grimoire-pkg.key grimoire-2027-a` (im Ordner `src-tauri` des Launchers) den Schlüssel erzeugt. Die Schlüsseldatei **nie** einchecken und sichern.
2. Der ausgegebene Eintrag in `keys` von `trust_config.json` kommt (mit `publisherId` `grimoire-interactive`).
3. Ein neuer Launcher-Release erscheint.

## Spiel-Releases signieren

Jedes Release-Asset braucht ein signiertes `<asset>.manifest.json` im selben Release (bindet an SHA-256 und Größe). Nach **jedem** neuen Release des Spiels erneut ausführen:

    .\sign-release.ps1 -Repo Trobikus/archiv-des-vergessens-2 -AssetName archiv-des-vergessens-2.zip -LauncherRepo <Launcher-Quellordner> -KeyFile "$env:USERPROFILE\.grimoire\grimoire-pkg.key" -KeyId grimoire-2027-a

Das Skript lädt das Asset, erzeugt und signiert das Manifest und lädt es per `gh` ins Release hoch. Ohne Manifest gilt für Ashen Crown und Archiv des Vergessens bis 2027-06-30 eine Übergangsregel, danach wird unsigniert abgelehnt.
