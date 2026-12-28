#!/usr/bin/env bash
# One-time hub setup: generates .env secrets, Mosquitto users and Zigbee2MQTT config.
# Run from anywhere: ./maker/hub/scripts/init.sh  (macOS, Linux, or WSL2 on Windows)
set -euo pipefail
cd "$(dirname "$0")/.."

command -v docker  >/dev/null || { echo "ERROR: docker not installed" >&2; exit 1; }
command -v openssl >/dev/null || { echo "ERROR: openssl not installed" >&2; exit 1; }

# 1. Secrets: random 32-hex-char values, file readable by owner only.
if [[ ! -f .env ]]; then
  cp .env.example .env
  for key in MQTT_HA_PASSWORD MQTT_Z2M_PASSWORD MQTT_DEVICES_PASSWORD Z2M_FRONTEND_TOKEN ESPHOME_PASSWORD; do
    sed -i.bak "s|^${key}=.*|${key}=$(openssl rand -hex 16)|" .env
  done
  rm -f .env.bak
  chmod 600 .env
  echo "Created .env - set ZIGBEE_COORDINATOR to your coordinator's IP."
fi
set -a; source .env; set +a

# 2. Mosquitto password file (hashed). Recreated on every run from .env.
mkdir -p mosquitto/data
docker run --rm \
  -e HA="$MQTT_HA_PASSWORD" -e Z2M="$MQTT_Z2M_PASSWORD" -e DEV="$MQTT_DEVICES_PASSWORD" \
  -v "$PWD/mosquitto/config:/mosquitto/config" eclipse-mosquitto:2 sh -ec '
    rm -f /mosquitto/config/passwd
    touch /mosquitto/config/passwd
    chmod 0700 /mosquitto/config/passwd
    mosquitto_passwd -b /mosquitto/config/passwd ha      "$HA"
    mosquitto_passwd -b /mosquitto/config/passwd z2m     "$Z2M"
    mosquitto_passwd -b /mosquitto/config/passwd devices "$DEV"
    chown mosquitto:mosquitto /mosquitto/config/passwd'

# 3. Zigbee2MQTT config (only if absent: it holds the generated network key once running).
[[ -f zigbee2mqtt/configuration.yaml ]] || cp zigbee2mqtt/configuration.example.yaml zigbee2mqtt/configuration.yaml

# 4. ESPHome device secrets template.
[[ -f esphome/secrets.yaml ]] || { cp esphome/secrets.example.yaml esphome/secrets.yaml; chmod 600 esphome/secrets.yaml; \
  echo "Edit esphome/secrets.yaml (Wi-Fi, keys)."; }

echo "Done. Start with: docker compose up -d"
