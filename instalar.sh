#!/bin/sh
set -eu

if [ "$(id -u)" -ne 0 ]; then
    echo "Ejecute: sudo sh instalar.sh" >&2
    exit 1
fi

. /etc/os-release
if [ "${ID:-}" != ubuntu ] || [ "${VERSION_ID:-}" != 24.04 ]; then
    echo "Este instalador está preparado únicamente para Ubuntu 24.04." >&2
    exit 1
fi
if [ ! -d /run/systemd/system ]; then
    echo "Se necesita un sistema iniciado con systemd." >&2
    exit 1
fi
if ! command -v apt-get >/dev/null 2>&1 || ! command -v systemctl >/dev/null 2>&1 || \
   ! command -v udevadm >/dev/null 2>&1 || ! command -v runuser >/dev/null 2>&1; then
    echo "Faltan apt-get, systemctl, udevadm o runuser; no se modificará el sistema." >&2
    exit 1
fi
if [ -z "${SUDO_USER:-}" ] || [ "$SUDO_USER" = root ] || \
   [ "$(id -u "$SUDO_USER" 2>/dev/null || true)" != "${SUDO_UID:-}" ]; then
    echo "Ejecute el instalador con sudo desde su cuenta normal, no desde una sesión root." >&2
    exit 1
fi

base=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
for file in \
    "$base/controlador/Makefile" \
    "$base/controlador/debian/trvisionmaxd.conf" \
    "$base/controlador/debian/trvisionmaxd.udev" \
    "$base/controlador/debian/trvisionmaxd.service" \
    "$base/vision-max.desktop"; do
    if [ ! -f "$file" ]; then
        echo "Falta un archivo necesario: $file" >&2
        exit 1
    fi
done
if [ ! -d "$base/controlador/themes" ] || [ -z "$(find "$base/controlador/themes" -mindepth 1 -maxdepth 1 -type d -print -quit)" ]; then
    echo "No se encontraron temas para instalar en controlador/themes." >&2
    exit 1
fi

for path in \
    /usr/bin/trvisionmaxd \
    /etc/trvisionmaxd \
    /usr/share/trvisionmaxd \
    /etc/systemd/system/trvisionmaxd.service \
    /usr/lib/systemd/system/trvisionmaxd.service \
    /lib/systemd/system/trvisionmaxd.service \
    /etc/udev/rules.d/60-trvisionmaxd.rules \
    /usr/share/applications/vision-max.desktop; do
    if [ -e "$path" ] || [ -L "$path" ]; then
        echo "Ya existe $path; no se modificará el sistema." >&2
        exit 1
    fi
done

if id trvisionmaxd >/dev/null 2>&1 && [ "$(id -gn trvisionmaxd)" != trvisionmaxd ]; then
    echo "La cuenta trvisionmaxd existente no pertenece al grupo esperado." >&2
    exit 1
fi

cd "$base/controlador"

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    build-essential libusb-1.0-0-dev libjpeg-dev libfreetype-dev \
    libfontconfig-dev libavcodec-dev libavformat-dev libavutil-dev \
    libswscale-dev fonts-dejavu-core
runuser -u "$SUDO_USER" -- make clean
runuser -u "$SUDO_USER" -- make
runuser -u "$SUDO_USER" -- make test

if ! getent group trvisionmaxd >/dev/null; then
    groupadd --system trvisionmaxd
fi
if ! id trvisionmaxd >/dev/null 2>&1; then
    useradd --system --no-create-home --shell /usr/sbin/nologin \
        --gid trvisionmaxd trvisionmaxd
fi

install -d -o root -g root -m 755 /etc/trvisionmaxd/themes \
    /usr/share/trvisionmaxd/themes /usr/share/applications \
    /etc/udev/rules.d /etc/systemd/system
install -m 755 trvisionmaxd /usr/bin/trvisionmaxd
if [ ! -e /etc/trvisionmaxd/trvisionmaxd.conf ]; then
    install -m 644 debian/trvisionmaxd.conf /etc/trvisionmaxd/trvisionmaxd.conf
fi
for theme in themes/*; do
    cp -a "$theme" /usr/share/trvisionmaxd/themes/
done
install -m 644 debian/trvisionmaxd.udev /etc/udev/rules.d/60-trvisionmaxd.rules
install -m 644 debian/trvisionmaxd.service /etc/systemd/system/trvisionmaxd.service
install -m 644 "$base/vision-max.desktop" /usr/share/applications/vision-max.desktop

udevadm control --reload-rules
udevadm trigger --action=add --subsystem-match=usb \
    --attr-match=idVendor=87ad --attr-match=idProduct=70db
systemctl daemon-reload
systemctl enable --now trvisionmaxd.service
systemctl is-active --quiet trvisionmaxd.service
runuser -u "$SUDO_USER" -- make clean
echo "Instalado. Abra «Pantalla Vision Max» o ejecute sudo trvisionmaxd --pick."
