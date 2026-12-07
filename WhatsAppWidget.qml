import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common
import qs.Services
import qs.DCommon.Widgets
import qs.Modules.Plugins

// Boton de barra: abre/enfoca la ventana de WhatsApp y muestra el contador de
// no leidos que el helper lee del titulo de la pagina.
PluginComponent {
    id: root

    readonly property string helperPath: decodeURIComponent(Qt.resolvedUrl("helper/whatsapp.py").toString().replace(/^file:\/\//, ""))
    readonly property string statePath: Quickshell.env("XDG_RUNTIME_DIR") + "/whatsapp-window/state.json"
    readonly property string iconSource: Qt.resolvedUrl("assets/whatsapp.svg")

    // Estado que publica el helper: { "whatsapp": { unread, favicon, audible, muted } }
    property var appState: ({})
    readonly property var entry: appState["whatsapp"] ?? null
    readonly property int unread: entry?.unread ?? 0
    readonly property bool muted: !!entry?.muted

    function spec() {
        return {
            id: "whatsapp",
            name: "WhatsApp",
            url: "https://web.whatsapp.com",
            size: "large",
            keepAlive: true,
            allowMicrophone: pluginData.allowMicrophone ?? true,
            allowCamera: pluginData.allowCamera ?? false,
            muted: muted,
            openAtLogin: pluginData.openAtLogin ?? true
        };
    }

    // "#aarrggbb", la forma que QML entiende para colores.
    function colorString(c) {
        const hex = v => Math.round(v * 255).toString(16).padStart(2, "0");
        return "#" + hex(c.a) + hex(c.r) + hex(c.g) + hex(c.b);
    }

    // Paleta y medidas del shell para que la ventana se vea como el resto.
    function themeSpec() {
        return {
            bg: colorString(Theme.surfaceContainer),
            fg: colorString(Theme.surfaceText),
            accent: colorString(Theme.primary),
            border: colorString(Theme.outlineVariant),
            radius: Theme.cornerRadius,
            font: Theme.fontFamily,
            fontSize: Theme.fontSizeMedium,
            iconSize: Theme.iconSizeMedium,
            iconSizeSmall: Theme.iconSizeSmall,
            spacingXXS: Theme.spacingXXS,
            spacingXS: Theme.spacingXS,
            spacingS: Theme.spacingS,
            spacingM: Theme.spacingM,
            outlineWidth: Theme.outlineWidth,
            iconFont: Quickshell.shellDir + "/DCommon/assets/fonts/material-design-icons/variablefont/MaterialSymbolsRounded[FILL,GRAD,opsz,wght].ttf"
        };
    }

    function send(message) {
        message.app = message.app ?? spec();
        message.theme = themeSpec();
        Quickshell.execDetached(["python3", helperPath, "send", JSON.stringify(message)]);
    }

    // ---- boton -------------------------------------------------------------

    horizontalBarPill: Component {
        Row {
            spacing: Theme.spacingXS

            Item {
                width: 20
                height: 20
                anchors.verticalCenter: parent.verticalCenter

                Image {
                    anchors.fill: parent
                    source: root.iconSource
                    sourceSize.width: 48
                    sourceSize.height: 48
                    smooth: true
                    fillMode: Image.PreserveAspectFit
                }

                Rectangle {
                    visible: root.unread > 0
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.rightMargin: -4
                    anchors.topMargin: -3
                    height: 14
                    width: Math.max(14, badgeText.implicitWidth + 6)
                    radius: height / 2
                    color: Theme.error

                    StyledText {
                        id: badgeText
                        anchors.centerIn: parent
                        text: root.unread > 99 ? "99+" : String(root.unread)
                        color: Theme.onError
                        font.pixelSize: 9
                        font.weight: Font.DemiBold
                    }
                }
            }

            DIcon {
                visible: root.muted
                name: "volume_off"
                size: 14
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.surfaceVariantText
            }
        }
    }

    verticalBarPill: Component {
        Item {
            width: 20
            height: 20

            Image {
                anchors.fill: parent
                source: root.iconSource
                sourceSize.width: 48
                sourceSize.height: 48
                smooth: true
                fillMode: Image.PreserveAspectFit
            }

            Rectangle {
                visible: root.unread > 0
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.rightMargin: -3
                anchors.topMargin: -3
                height: 13
                width: Math.max(13, badgeTextV.implicitWidth + 5)
                radius: height / 2
                color: Theme.error

                StyledText {
                    id: badgeTextV
                    anchors.centerIn: parent
                    text: root.unread > 99 ? "99+" : String(root.unread)
                    color: Theme.onError
                    font.pixelSize: 9
                    font.weight: Font.DemiBold
                }
            }
        }
    }

    pillClickAction: () => root.send({ cmd: "toggle" })
    pillRightClickAction: () => root.send({ cmd: "reload" })

    // ---- ciclo de vida -----------------------------------------------------

    // Carga la pagina en segundo plano al iniciar sesion: asi el badge y las
    // notificaciones funcionan antes de abrir la ventana por primera vez.
    Timer {
        interval: 3000
        running: true
        repeat: false
        onTriggered: root.send({ cmd: "register" })
    }

    // Abre la ventana sola (una vez por sesion; el helper lo decide).
    Timer {
        interval: 12000
        running: true
        repeat: false
        onTriggered: root.send({ cmd: "autostart" })
    }

    FileView {
        path: root.statePath
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                root.appState = JSON.parse(text()) || {};
            } catch (e) {
                root.appState = {};
            }
        }
        onLoadFailed: root.appState = ({})
    }
}
