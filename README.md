# canman

Webprojekt unter https://canman.we.idner.de

## Aufbau

- `public/` – alles hier drin wird auf den Webspace geladen
- `scripts/deploy-ftp.sh` – Upload per lftp (FTPS, FTP oder SFTP), ohne Debug-Ausgabe
- `scripts/remove-from-server.txt` – Dateien, die beim Deploy auf dem Server gelöscht werden
  (der Upload selbst löscht nie etwas, was im Repository entfernt wurde)
- `.github/workflows/deploy.yml` – automatisches Deploy bei Push auf `main`

## Deploy einrichten

**Settings → Environments → `production`** (nur für Branch `main` freigegeben), Environment secrets:

| Name | Inhalt |
|---|---|
| `FTP_SERVER` | FTP-Server des Webhostings |
| `FTP_USERNAME` | FTP-Benutzer (eigener Benutzer nur für den Ordner von canman) |
| `FTP_PASSWORD` | FTP-Passwort |

**Settings → Secrets and variables → Actions → Variables** (Repository-Ebene):

| Name | Wert |
|---|---|
| `DEPLOY_ENABLED` | `true` |
| `FTP_DIR` | Zielverzeichnis aus Sicht des FTP-Benutzers, Standard `/htdocs/canman` |
| `FTP_PROTOCOL` | optional, Standard `ftps` |

Danach: Actions → Deployen → Run workflow, oder einfach auf `main` pushen.

## Wichtig bei öffentlichem Repo

- Keine Zugangsdaten, Schlüssel oder Konfigurationsdateien mit echten Werten committen.
  Solche Dateien werden im Workflow aus Secrets erzeugt.
- Die Actions-Logs sind öffentlich – Skripte geben keine Server, Pfade oder Werte aus.
- Secret scanning und Push protection sind aktiviert (Settings → Code security).
