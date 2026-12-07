# WhatsApp Window — plugin para DMS (Dux Shell)

**English:** WhatsApp Web as a real window in DMS — dock and window list, unread badge in the bar, notifications in the DMS notification center, opens at login. Install with `dms plugins install whatsappWindow` (needs `python-pyqt6-webengine`).

WhatsApp Web como **ventana normal del compositor** dentro de DankMaterialShell:
sale en el dock y en la lista de ventanas, se tilea como cualquier app, muestra
el **contador de no leídos** en el botón de la barra, manda las notificaciones al
centro de DMS y se abre sola al iniciar sesión.

![Ventana de WhatsApp con el encabezado de DMS](docs/screenshot.png)

Probado en CachyOS + niri 26.04 + dux-shell 2.1.2 (quickshell 0.3.2).

## Por qué un plugin y no un navegador

El plugin original *Web Popups* dibuja las web apps como paneles `LayerShell`
pegados a la barra. Un layer surface no es una ventana: el compositor no lo
lista, el dock nunca lo ve y no se puede tilar. Este plugin es un fork que usa
la misma idea (QtWebEngine, sesión persistente, permisos por sitio) pero
presenta la app como **toplevel normal**, sin tocar ningún otro plugin.

## Instalar

Dependencias (Arch): `python-pyqt6-webengine`. El resto ya viene con DMS.
El `startupCheck` del plugin avisa si falta algo.

Con el plugin ya en el registro:

```sh
dms plugins install whatsappWindow
```

Desde el repo, a mano:

```sh
git clone https://github.com/joxmiguel1/dms-whatsapp-window ~/.config/dms/plugins/whatsappWindow
dms ipc call plugin-scan scan
dms ipc call plugins enable whatsappWindow
```

Después agrega el widget: **Ajustes → Bar widgets** (o Dock → widgets) y elige
*WhatsApp Window*. Al entrar al escritorio, la ventana se abre sola y solo hay
que escanear el QR la primera vez.

## Ajustes

**Ajustes → Plugins → WhatsApp Window**

| Ajuste | Qué hace |
|---|---|
| Abrir al iniciar sesión | La ventana aparece sola unos segundos después de entrar (una vez por sesión) |
| Permitir micrófono | Notas de voz y llamadas |
| Permitir cámara | Videollamadas (apagado por omisión) |

El botón de la barra: clic izquierdo abre/cierra, clic derecho recarga la página.
El número rojo es el contador de no leídos, leído del título de la página
(`(3) WhatsApp`), que es lo único que existe en Linux: Chromium nunca reporta
no leídos al shell y el dock de DMS no dibuja badges en los iconos de apps.

## Cómo funciona

```
WhatsAppWidget.qml     botón de barra: icono + badge, manda comandos al helper
WhatsApp.qml           la ventana (QtWebEngine + encabezado) que crea el helper
WhatsAppSettings.qml   página de ajustes
StartupCheck.qml       comprueba PyQt6 WebEngine antes de activar
helper/whatsapp.py     daemon: una instancia, perfil persistente, título ->
                       no leídos, notificaciones al centro de DMS, .desktop
                       propio para que el compositor tenga nombre e icono
assets/                icono vectorial + PNG para el botón y la ventana
```

- Sesión y cookies: `~/.local/share/whatsapp-window`
- Caché: `~/.cache/whatsapp-window`
- Socket, estado y log: `$XDG_RUNTIME_DIR/whatsapp-window/`
- Errores del helper: `$XDG_RUNTIME_DIR/whatsapp-window/daemon.log`

Si el botón deja de responder, un daemon nuevo lo arregla:

```sh
python3 ~/.config/dms/plugins/whatsappWindow/helper/whatsapp.py send '{"cmd":"quit"}'
python3 ~/.config/dms/plugins/whatsappWindow/helper/whatsapp.py send '{"cmd":"toggle"}'
```

## Limitaciones conocidas

- Traer al frente una ventana ya abierta usa `niri msg`; en Hyprland/Sway el clic
  simplemente vuelve a pedir foco (la ventana sigue abriendo bien, solo no la
  enfoca desde la barra).
- El badge de no leídos sale del título de la página: WhatsApp lo pone cuando hay
  mensajes sin leer, pero si tienes la conversación abierta y enfocada puede
  quedarse en cero, igual que en el navegador.
- Llamadas de video dependen de WebEngine: funcionan cámara y micrófono, no la
  compartición de pantalla.

## Publicarlo en el registro de plugins

`registry/whatsappWindow.json` ya tiene la entrada con el formato del registro:
cópialo a `plugins/<tu-usuario>-whatsapp-window.json` en un fork de
[duxlabs-dev/dux-plugin-registry](https://github.com/duxlabs-dev/dux-plugin-registry)
y abre el PR (ahí piden escribir el texto del PR uno mismo y declarar el uso de IA).

## Licencia y crédito

GPL-3.0-or-later. La ventana y el helper derivan de
[dms-web-popups](https://github.com/etidona/dms-web-popups) de *etidona*; el
icono es el glifo de [Simple Icons](https://simpleicons.org) (CC0) sobre el
verde de la marca.
