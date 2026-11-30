# imac-hdd-fan

Servicio chico para la iMac 21,5" mid-2010 (iMac11,2, Omarchy/Arch) cuyo
HDD se cambió por una SSD Kingston SV300S37A240G. El SMC lee TH0O/TH1O a
9 °C (valor falso) y deja el ventilador del disco (fan2) a ~6079 de 6300
rpm. **Solo se toma el control de fan2**; ODD y CPU siguen en el SMC.

No instala nada por su cuenta: el paso con `sudo` lo tenés que correr vos.

Inspirado en [omarchy-oldmac-tricks](https://github.com/carcuevas/omarchy-oldmac-tricks)
de Carlos Cuevas (licencia MIT), pensado para una iMac11,3. Esto es una
implementación nueva, más chica, para este modelo.

## Comportamiento

- Piso ~1800 rpm (también mueve aire por la fuente). Intervalo 5 s.
- Sube de forma lineal con el máximo de: SSD (`drivetemp`), fuente
  (máx. de las claves `Tp*`), ambiente `TA0P` y memoria (máx. de `Tm*`).
- Curvas (piso → fondo): SSD 45–68 °C, fuente 68–90 °C, RAM 60–82 °C,
  ambiente 34–44 °C. El tope es a valores claramente calientes. Con el
  ventilador ya a fondo, Tp2H midió 63.5 °C y la RAM 53 °C: por eso la
  fuente arranca antes que en el repo de la 27".
- EMA (0.4) y histéresis de 3 °C; rampa 1000 rpm/tick al subir y 400 al
  bajar. Un failsafe no espera la rampa.
- Si falla una lectura o no queda ningún sensor usable: 4500 rpm.
- En cada tick reafirma el modo manual (el SMC lo pierde al dormir).
- Al parar o con SIGTERM, fan2 vuelve al SMC. En este kernel el sysfs es
  el nuevo (`pwm2_enable` / `fan2_target`): auto es **2**, no 0 (un 0
  apagaría el ventilador). El script también entiende el layout viejo
  (`fan2_manual` / `fan2_output`).
- Busca `applesmc` por nombre en `/sys/class/hwmon/`, sin fijar el índice.
- `drivetemp` existe en el kernel pero no está cargado; `install.sh` lo
  deja en `modules-load.d` y hace `modprobe`. Hasta que aparezca, mandan
  fuente/RAM/ambiente.

## Instalar (vos lo corrés en la iMac)

Copiá la carpeta `fan/` a la iMac y corré el instalador ahí:

```sh
# desde un clon de este repo
scp -r fan <usuario>@<host-de-la-imac>:~/imac-hdd-fan
ssh <usuario>@<host-de-la-imac>
cd ~/imac-hdd-fan
sudo ./install.sh
```

## Verificar

```sh
SMC=$(for d in /sys/class/hwmon/hwmon*; do
  [ "$(cat "$d/name")" = applesmc ] && echo "$d"
done)
cat "$SMC/pwm2_enable" "$SMC/fan2_target" "$SMC/fan2_input"
journalctl -u imac-hdd-fan -b --no-pager
```

`pwm2_enable` tiene que ser `1`, `fan2_target` cerca de 1800 en reposo,
y `fan2_input` debería bajar hacia ~1800 en unos segundos. Si `drivetemp`
cargó, va a aparecer otro hwmon con ese nombre.

## Volver atrás

```sh
cd ~/imac-hdd-fan
sudo ./uninstall.sh
```

fan2 vuelve al SMC; es normal que suba otra vez a ~6000 rpm.

## Probar sin tocar los ventiladores

```sh
./imac-hdd-fand --self-test
./imac-hdd-fand --dry-run --once --config ./imac-hdd-fan.conf \
  --temps ssd=36,psu=63.5,mem=53.3,ambient=30
```
