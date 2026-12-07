import QtQuick
import qs.Modules.Plugins
import qs.Common
import qs.DCommon.Widgets

PluginSettings {
    id: root
    pluginId: "whatsappWindow"

    StyledText {
        width: parent.width
        text: "WhatsApp Window"
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Theme.fontWeightMedium
        color: Theme.surfaceText
    }

    StyledText {
        width: parent.width
        text: "WhatsApp Web en una ventana normal: sale en el dock y en la lista de ventanas, y el contador de no leidos se dibuja en el boton de la barra. La sesion queda guardada en ~/.local/share/whatsapp-window."
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
        wrapMode: Text.WordWrap
    }

    ToggleSetting {
        settingKey: "openAtLogin"
        label: "Abrir al iniciar sesion"
        description: "La ventana aparece sola unos segundos despues de entrar al escritorio."
        defaultValue: true
    }

    ToggleSetting {
        settingKey: "allowMicrophone"
        label: "Permitir microfono"
        description: "Necesario para notas de voz y llamadas de WhatsApp Web."
        defaultValue: true
    }

    ToggleSetting {
        settingKey: "allowCamera"
        label: "Permitir camara"
        description: "Solo para videollamadas. Apagado por omision."
        defaultValue: false
    }

    StyledText {
        width: parent.width
        text: "Si el boton no hace nada, abre una terminal y corre: python3 " + Quickshell.env("HOME") + "/.config/dms/plugins/whatsappWindow/helper/whatsapp.py send '{\"cmd\":\"toggle\"}'"
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceVariantText
        wrapMode: Text.WordWrap
    }
}
