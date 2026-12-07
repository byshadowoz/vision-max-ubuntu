# Pantalla Vision Max para Ubuntu 24.04

Instalador y guía en español para la pantalla del Thermalright Peerless
Assassin 120 Vision Max (`87ad:70db`). El controlador incluido es
[trvisionmaxd](https://github.com/strauticus/trvisionmaxd), un proyecto
independiente de Thermalright.

## Requisitos e instalación

Se requiere Ubuntu 24.04 con systemd, conexión a Internet y una cuenta con
permisos de administrador. Descarga o clona este repositorio y revisa
`instalar.sh` y los archivos de `controlador/debian/`. Desde la carpeta del
proyecto y tu cuenta normal (no desde una sesión root), ejecuta:

```sh
sudo sh instalar.sh
```

El instalador obtiene dependencias de los repositorios configurados de Ubuntu,
compila y prueba el controlador como el usuario que invocó `sudo`, instala la
unidad de systemd y la activa al arrancar. No uses `curl | sudo sh` ni ejecutes
una copia cuyo contenido no hayas revisado. El instalador se detiene si
encuentra una instalación previa.

El servicio corre como el usuario de sistema `trvisionmaxd`, sin shell ni
capacidades Linux, y con restricciones de systemd. La regla USB permite el
acceso al servicio y también al usuario conectado en la sesión gráfica mediante
`uaccess`; no conectes el equipo a una sesión local que no consideres confiable.

## Uso y diagnóstico

Selecciona un tema desde **Pantalla Vision Max** o ejecuta
`sudo trvisionmaxd --pick`. Consulta el estado y los registros con:

```sh
systemctl status trvisionmaxd
journalctl -u trvisionmaxd -b
lsusb -d 87ad:70db
```

La guía completa de temas y funcionamiento está en [LEEME.md](LEEME.md).

## Licencias y publicación

Los archivos propios de este proyecto —incluidos `instalar.sh`, los documentos
de la raíz y `.github/`— se publican bajo GPL-3.0-only; consulta
[`LICENSE`](LICENSE). El controlador independiente bajo `controlador/` conserva
su licencia MIT, copyright y avisos originales en
[`controlador/LICENSE`](controlador/LICENSE). La GPL de este repositorio no
reemplaza ni amplía la licencia MIT del controlador, y la licencia MIT no se
aplica a los archivos propios del proyecto. Los demás avisos y licencias de
terceros dentro de `controlador/` también se conservan y siguen aplicando a
sus respectivos materiales.

Revisa los archivos que vas a publicar, no incluyas credenciales, archivos de
configuración personal ni artefactos compilados y habilita la protección de
ramas y el escaneo de secretos en GitHub. Los pasos para publicarlo en GitHub
están en
[LEEME.md](LEEME.md#publicar-el-proyecto-en-github).
