# Pantalla Vision Max para Ubuntu 24.04

Controla la pantalla del Thermalright Peerless Assassin 120 Vision Max
(`87ad:70db`). Incluye el controlador independiente
[trvisionmaxd 1.0.0](https://github.com/strauticus/trvisionmaxd), publicado
bajo licencia MIT. Los archivos propios de este proyecto se ofrecen bajo
GPL-3.0-only, según [`LICENSE`](LICENSE). El contenido de terceros dentro de
`controlador/` conserva sus licencias originales. No es software oficial de
Thermalright.

## Instalación

Extrae el archivo, abre una terminal en esta carpeta y ejecuta:

```sh
sudo sh instalar.sh
```

Requiere Ubuntu 24.04, systemd, conexión a Internet y permisos de administrador.
Antes de ejecutar el instalador, revisa `instalar.sh` y los archivos de
`controlador/debian/`. No ejecutes el instalador desde un origen que no
consideres confiable ni uses `curl | sudo sh`. Descarga dependencias de los
repositorios configurados de Ubuntu; compila y prueba el controlador como el
usuario que invocó `sudo`, y configura un servicio de sistema que se inicia al
arrancar, incluso antes de entrar al escritorio. Ejecuta el comando desde tu
cuenta normal, no desde una sesión root. El programa espera a que se conecte la
pantalla. El instalador se detiene si detecta rutas de una instalación
existente.

## Modificar la pantalla

Abre **Pantalla Vision Max** en el menú de aplicaciones, o ejecuta:

```sh
sudo trvisionmaxd --pick
```

El selector muestra una vista previa en la pantalla: usa las flechas y pulsa
Enter para guardar, o Esc para cancelar. Ofrece nueve temas, con fondos fijos
o animados y datos del equipo. El selector original está en inglés.

El servicio corre con la cuenta de sistema `trvisionmaxd`, que no tiene shell
de inicio de sesión ni capacidades Linux, y la unidad systemd limita sus
permisos. La regla USB también concede acceso al usuario activo en la sesión
gráfica (`uaccess`) para permitir el selector; evita sesiones locales de
usuarios no confiables mientras la pantalla esté conectada.

Para personalizar una imagen o las lecturas, copia un tema y edita su archivo:

```sh
sudo cp -r /usr/share/trvisionmaxd/themes/ridges /etc/trvisionmaxd/themes/mio
sudoedit /etc/trvisionmaxd/themes/mio/theme.txt
sudo trvisionmaxd --pick
```

Consulta `controlador/docs/theme-format.md` para usar imágenes, vídeos y
widgets. Después de editar el tema seleccionado, aplica los cambios con
`sudo systemctl restart trvisionmaxd`.

## Diagnóstico

```sh
lsusb -d 87ad:70db
systemctl status trvisionmaxd
journalctl -u trvisionmaxd -b
```

La pantalla debe estar conectada a un puerto USB interno de la placa. Los
sensores disponibles dependen del hardware. No está garantizada la
compatibilidad con otros modelos de pantalla. Evita ejecutar otro controlador
de la pantalla al mismo tiempo.

Para detener o volver a iniciar el servicio:

```sh
sudo systemctl stop trvisionmaxd
sudo systemctl start trvisionmaxd
sudo systemctl enable trvisionmaxd   # iniciar automáticamente al arrancar
sudo systemctl disable trvisionmaxd  # no iniciar automáticamente
```

## Publicar el proyecto en GitHub

Antes de subirlo:

1. Revisa los archivos que vas a publicar y confirma que no haya contraseñas,
   tokens, datos personales, configuraciones locales ni binarios compilados.
   `.gitignore` excluye los binarios generados por `make`.
2. Conserva `controlador/LICENSE` y el aviso de que `trvisionmaxd` es un
   proyecto independiente. La licencia GPL-3.0-only de [`LICENSE`](LICENSE) se
   aplica a los archivos propios de este proyecto; no reemplaza ni amplía la
   licencia MIT ni otros avisos que conserva el controlador y sus materiales
   de terceros bajo `controlador/`.
3. Crea un repositorio en GitHub. Si ya existe un repositorio local, omite
   `git init`; sustituye `USUARIO` y `REPOSITORIO` por los valores reales.

Desde esta carpeta, inicializa y publica la rama principal:

```sh
git init -b main
git add .gitignore .github README.md LEEME.md SECURITY.md instalar.sh \
  vision-max.desktop controlador
git status --short
git diff --cached --check
git diff --cached --stat
git commit -m "Preparar Vision Max para Ubuntu 24.04"
git remote add origin https://github.com/USUARIO/REPOSITORIO.git
git push -u origin main
```

`git status` y `git diff --cached` permiten revisar exactamente qué se va a
publicar; no continúes si aparece un secreto o contenido que no tengas derecho
a distribuir. En GitHub, habilita la protección de la rama principal y el
escaneo de secretos. El flujo de CI de este repositorio compila el controlador,
ejecuta sus pruebas sin hardware y valida la sintaxis del instalador.
