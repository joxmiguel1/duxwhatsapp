import QtQuick
import qs.Common

// Comprueba lo que la ventana necesita: Python con Qt WebEngine (la ventana es
// QtWebEngine, no layer-shell, asi que aqui no hace falta layer-shell-qt).
QtObject {
    function check(done) {
        const probe = "import sys\n"
            + "from PyQt6.QtWebEngineQuick import QtWebEngineQuick\n"
            + "sys.exit(0)\n";
        Proc.runCommand("whatsappWindow.depCheck", ["python3", "-c", probe], (stdout, exitCode) => {
            if (exitCode === 0) {
                done(null);
                return;
            }
            done({
                title: "WhatsApp Window necesita PyQt6 WebEngine",
                details: "Instala la dependencia y vuelve a activar el plugin.\n\n"
                    + "Arch:    sudo pacman -S python-pyqt6-webengine\n"
                    + "Fedora:  sudo dnf install python3-pyqt6-webengine\n"
                    + "Debian:  sudo apt install python3-pyqt6.qtwebengine"
            });
        });
    }
}
