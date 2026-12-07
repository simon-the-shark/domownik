#!/usr/bin/env bash
# Starts the local Garage (single node) and points the development server at it.
# The S3 key is random and stays in domownik_server/.env and config/passwords.yaml, both gitignored.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
server="$root/domownik_server"
env_file="$server/.env"
passwords="$server/config/passwords.yaml"

if [[ ! -f "$passwords" ]]; then
  echo "Missing $passwords. Run scripts/generate_passwords.sh first." >&2
  exit 1
fi

if [[ ! -f "$env_file" ]] || ! grep -q '^GARAGE_RPC_SECRET=' "$env_file"; then
  umask 077
  {
    echo "GARAGE_RPC_SECRET=$(openssl rand -hex 32)"
    echo "GARAGE_ADMIN_TOKEN=$(openssl rand -base64 32 | tr -d '\n')"
    echo "GARAGE_METRICS_TOKEN=$(openssl rand -base64 32 | tr -d '\n')"
    echo "GARAGE_DEFAULT_ACCESS_KEY=GK$(openssl rand -hex 16)"
    echo "GARAGE_DEFAULT_SECRET_KEY=$(openssl rand -hex 32)"
  } >> "$env_file"
  echo "Wrote Garage secrets to $env_file"
fi

# shellcheck disable=SC1090
set -a
source "$env_file"
set +a

docker compose -f "$server/docker-compose.yaml" up -d garage

ready=0
for _ in $(seq 1 30); do
  code="$(curl --silent --output /dev/null --write-out '%{http_code}' --max-time 1 "http://127.0.0.1:3900/" || true)"
  if [[ "$code" != "000" ]]; then
    ready=1
    break
  fi
  sleep 1
done
if [[ "$ready" != 1 ]]; then
  echo "Garage did not answer on http://127.0.0.1:3900" >&2
  docker compose -f "$server/docker-compose.yaml" logs garage
  exit 1
fi

python3 - "$passwords" "$GARAGE_DEFAULT_ACCESS_KEY" "$GARAGE_DEFAULT_SECRET_KEY" <<'PY'
import sys
from pathlib import Path

path, access, secret = sys.argv[1:]
text = Path(path).read_text()
if "s3Endpoint:" in text:
    sys.exit(0)
block = (
    '  s3Endpoint: "http://127.0.0.1:3900"\n'
    '  s3Bucket: "domownik-private"\n'
    '  s3Region: "garage"\n'
    f'  AWSAccessKeyId: "{access}"\n'
    f'  AWSSecretKey: "{secret}"\n'
)
marker = "development:\n"
if marker not in text:
    sys.exit("passwords.yaml has no development: section")
Path(path).write_text(text.replace(marker, marker + block, 1))
print("Added the Garage bucket to config/passwords.yaml")
PY

echo "Garage S3 is at http://127.0.0.1:3900, bucket domownik-private. Restart the Serverpod server so it picks up passwords.yaml."
