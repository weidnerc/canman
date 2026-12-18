# canman

Webprojekt unter https://canman.we.idner.de

## Aufbau

- `public/` – alles hier drin wird auf den Webspace nach `/htdocs/canman/` geladen
- `scripts/deploy-ftp.sh` – Upload per lftp (FTPS, FTP oder SFTP)
- `.github/workflows/deploy.yml` – automatisches Deploy bei Push auf `main`

## Deploy einrichten

Unter **Settings → Secrets and variables → Actions**:

Secrets (bleiben auch in einem öffentlichen Repo unsichtbar):

| Name | Inhalt |
|---|---|
| `FTP_SERVER` | FTP-Server des Webhostings |
| `FTP_USERNAME` | FTP-Benutzer |
| `FTP_PASSWORD` | FTP-Passwort |

Variables:

| Name | Wert |
|---|---|
| `DEPLOY_ENABLED` | `true` |
| `FTP_DIR` | Zielverzeichnis, Standard `/htdocs/canman` |
| `FTP_PROTOCOL` | optional, Standard `ftps` |

Danach: Actions → Deployen → Run workflow, oder einfach auf `main` pushen.

## Wichtig bei öffentlichem Repo

Keine Zugangsdaten, Schlüssel oder Konfigurationsdateien mit echten Werten committen.
Solche Dateien werden im Workflow aus Secrets erzeugt.
