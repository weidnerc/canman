#!/usr/bin/env bash
# Lädt ein lokales Verzeichnis per FTP, FTPS oder SFTP hoch (lftp).
# Aufruf: scripts/deploy-ftp.sh <lokales-verzeichnis> <ziel-verzeichnis>
# Umgebung: FTP_SERVER, FTP_USERNAME, FTP_PASSWORD, FTP_PROTOCOL (ftps|ftp|sftp), FTP_PORT, FTP_VERIFY_CERT (yes|no)
set -euo pipefail

LOCAL_DIR="$1"
REMOTE_DIR="$2"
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
    echo "Unbekanntes FTP_PROTOCOL: $PROTO (erlaubt: ftps, ftp, sftp, ftps-implicit)" >&2
    exit 1
    ;;
esac

echo "Ziel: ${PROTO} → ${REMOTE_DIR}"
export LFTP_PASSWORD="${FTP_PASSWORD}"

lftp --env-password -u "${FTP_USERNAME}" "${URL}" <<LFTP
set cmd:fail-exit true
set net:timeout 20
set net:max-retries 2
set net:reconnect-interval-base 5
set ftp:passive-mode true
set ftp:prefer-epsv false
${PROTO_SETTINGS}
debug -t 2
mkdir -p -f "${REMOTE_DIR}"
mirror --reverse --verbose --parallel=2 \
  --exclude-glob .git* \
  --exclude-glob config.sample.php \
  --exclude-glob mail.log \
  "${LOCAL_DIR}" "${REMOTE_DIR}"
bye
LFTP
echo "Fertig: ${LOCAL_DIR} → ${REMOTE_DIR}"
