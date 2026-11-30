#!/usr/bin/env bash
# Instala imac-hdd-fan en esta iMac. Hay que correrlo como root, a mano:
#   sudo ./install.sh
set -euo pipefail
shopt -s nullglob

if [[ ${EUID:-$(id -u)} -ne 0 ]]; then
  echo "Corré este script como root: sudo $0" >&2
  exit 1
fi

HERE=$(cd "$(dirname "$0")" && pwd)
BIN=/usr/local/bin/imac-hdd-fand
CONF=/etc/imac-hdd-fan.conf
UNIT=/etc/systemd/system/imac-hdd-fan.service
MOD=/etc/modules-load.d/imac-hdd-fan.conf

if ! command -v python3 >/dev/null; then
  echo "hace falta python3" >&2
  exit 1
fi

SMC=""
for d in /sys/class/hwmon/hwmon*; do
  if [[ $(cat "$d/name" 2>/dev/null || true) == applesmc ]]; then
    SMC=$d
    break
  fi
done
if [[ -z $SMC ]]; then
  echo "no encontré applesmc en /sys/class/hwmon" >&2
  exit 1
fi

install -m 0755 "$HERE/imac-hdd-fand" "$BIN"
install -m 0644 "$HERE/imac-hdd-fan.service" "$UNIT"
if [[ -f $CONF ]]; then
  echo ":: dejé $CONF como está (ya existía); el de este paquete queda en $HERE/imac-hdd-fan.conf"
else
  install -m 0644 "$HERE/imac-hdd-fan.conf" "$CONF"
fi

echo ":: cargo drivetemp para la temperatura de la SSD"
cat > "$MOD" <<'MOD'
drivetemp
MOD
if ! modprobe drivetemp 2>/dev/null; then
  echo "   aviso: drivetemp no se pudo cargar ahora; el ventilador va a usar fuente/RAM/ambiente hasta que esté disponible" >&2
fi

echo ":: enable --now imac-hdd-fan"
systemctl daemon-reload
systemctl enable imac-hdd-fan.service
systemctl restart imac-hdd-fan.service

echo
echo "Listo. Para verificar, en unos segundos fan2_input debería bajar hacia ~1800:"
echo "  cat $SMC/pwm2_enable $SMC/fan2_target $SMC/fan2_input"
echo "  journalctl -u imac-hdd-fan -b --no-pager"
echo "Para desinstalar: sudo $HERE/uninstall.sh"
