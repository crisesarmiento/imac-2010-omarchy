#!/usr/bin/env bash
# Para el servicio, lo saca y devuelve fan2 al SMC.
#   sudo ./uninstall.sh
set -euo pipefail
shopt -s nullglob

if [[ ${EUID:-$(id -u)} -ne 0 ]]; then
  echo "Corré este script como root: sudo $0" >&2
  exit 1
fi

systemctl disable --now imac-hdd-fan.service 2>/dev/null || true
rm -f /etc/systemd/system/imac-hdd-fan.service
rm -f /usr/local/bin/imac-hdd-fand
rm -f /etc/imac-hdd-fan.conf
rm -f /etc/modules-load.d/imac-hdd-fan.conf
systemctl daemon-reload

# El daemon ya debería haber soltado fan2 al parar; lo reafirmamos por si
# no llegó a hacerlo. En este kernel (layout hwmon) auto es pwm2_enable=2,
# no 0: un 0 apagaría el ventilador. En el layout viejo, fan2_manual=0.
SMC=""
for d in /sys/class/hwmon/hwmon*; do
  if [[ $(cat "$d/name" 2>/dev/null || true) == applesmc ]]; then
    SMC=$d
    break
  fi
done
if [[ -n $SMC ]]; then
  if [[ -e $SMC/pwm2_enable ]]; then
    echo 2 > "$SMC/pwm2_enable" || true
  elif [[ -e $SMC/fan2_manual ]]; then
    echo 0 > "$SMC/fan2_manual" || true
  fi
fi

echo "imac-hdd-fan eliminado. fan2 volvió al SMC (es normal que suba otra vez a ~6000 rpm)."
