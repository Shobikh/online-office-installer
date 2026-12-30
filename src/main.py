import sys
from paths import resource_root

from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtQuickControls2 import QQuickStyle

from backend import Backend

if __name__ == "__main__":
    app = QGuiApplication(sys.argv)
    QQuickStyle.setStyle("Basic")
    engine = QQmlApplicationEngine()

    engine.addImportPath(str(resource_root() / "qml"))

    backend = Backend()
    engine.rootContext().setContextProperty("backend", backend)

    engine.load(str(resource_root() / "qml" / "Main.qml"))
    if not engine.rootObjects():
        sys.exit(-1)
    
    sys.exit(app.exec())