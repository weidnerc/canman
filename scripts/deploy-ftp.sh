#!/usr/bin/env bash
# Lädt ein lokales Verzeichnis per FTP, FTPS oder SFTP hoch (lftp).
# Aufruf: scripts/deploy-ftp.sh <lokales-verzeichnis> <ziel-verzeichnis> [loeschliste]
# Umgebung: FTP_SERVER, FTP_USERNAME, FTP_PASSWORD, FTP_PROTOCOL (ftps|ftp|sftp|ftps-implicit),
#           FTP_PORT, FTP_VERIFY_CERT (yes|no)
#
# Optionale Löschliste: Textdatei mit je einem Pfad pro Zeile (relativ zum Zielverzeichnis),
# z. B. "test.php". Diese Dateien werden nach dem Upload auf dem Server gelöscht, falls vorhanden.
# Nötig, weil der Upload (mirror ohne --delete) auf dem Server nie etwas löscht.
# Leerzeilen und Zeilen mit # werden ignoriert.
#
# Die Actions-Logs eines öffentlichen Repositorys sind öffentlich: Dieses Skript gibt deshalb
# weder Server, Zielordner noch das FTP-Protokoll im Detail aus (kein lftp-debug).
set -euo pipefail

LOCAL_DIR="$1"
REMOTE_DIR="$2"
REMOVE_LIST="${3:-}"
PROTO="${FTP_PROTOCOL:-ftps}"
VERIFY="${FTP_VERIFY_CERT:-yes}"
# Leerzeichen und versehentliche Präfixe entfernen
SERVER="$(printf '%s' "${FTP_SERVER}" | tr -d '[:space:]' | sed -E 's#^[a-z]+://##; s#/.*$##')"

case "$PROTO" in
  sftp)
    URL="sftp://${SERVER}:${FTP_PORT:-22}"
    PROTO_SETTINGS="set sftp:auto-confirm yes;"
    ;;
  ftps)
    URL="ftp://${SERVER}:${FTP_PORT:-21}"
    PROTO_SETTINGS="set ftp:ssl-force true; set ftp:ssl-protect-data true; set ftp:ssl-protect-list true; set ssl:verify-certificate ${VERIFY};"
    ;;
  ftps-implicit)
    URL="ftps://${SERVER}:${FTP_PORT:-990}"
    PROTO_SETTINGS="set ftp:ssl-protect-data true; set ssl:verify-certificate ${VERIFY};"
    ;;
  ftp)
    URL="ftp://${SERVER}:${FTP_PORT:-21}"
    PROTO_SETTINGS="set ftp:ssl-allow false;"
    ;;
  *)
    echo "Unbekanntes FTP_PROTOCOL (erlaubt: ftps, ftp, sftp, ftps-implicit)" >&2
    exit 1
    ;;
esac

# Löschbefehle aus der Liste bauen (nur relative Pfade ohne "..")
REMOVE_CMDS=""
REMOVE_COUNT=0
if [ -n "$REMOVE_LIST" ] && [ -f "$REMOVE_LIST" ]; then
  while IFS= read -r line || [ -n "$line" ]; do
    line="$(printf '%s' "$line" | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//')"
    [ -z "$line" ] && continue
    case "$line" in \#*) continue ;; esac
    case "$line" in
      /*|*..*) echo "Löschliste: unzulässiger Eintrag übersprungen (absolut oder mit ..)" >&2; continue ;;
    esac
    REMOVE_CMDS+="rm -f \"${REMOTE_DIR%/}/${line}\""$'\n'
    REMOVE_COUNT=$((REMOVE_COUNT + 1))
  done < "$REMOVE_LIST"
fi

echo "Upload startet"
export LFTP_PASSWORD="${FTP_PASSWORD}"

lftp --env-password -u "${FTP_USERNAME}" "${URL}" <<LFTP
set cmd:fail-exit true
set net:timeout 20
set net:max-retries 2
set net:reconnect-interval-base 5
set ftp:passive-mode true
set ftp:prefer-epsv false
${PROTO_SETTINGS}
mkdir -p -f "${REMOTE_DIR}"
mirror --reverse --parallel=2 \
  --exclude-glob .git* \
  --exclude-glob config.sample.php \
  --exclude-glob mail.log \
  "${LOCAL_DIR}" "${REMOTE_DIR}"
set cmd:fail-exit false
${REMOVE_CMDS}
bye
LFTP
echo "Upload fertig, Löschliste: ${REMOVE_COUNT} Einträge abgearbeitet"
