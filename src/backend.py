import json
import os
import sys
import tempfile
import threading
from pathlib import Path
import markdown

from PySide6.QtCore import (
    QAbstractListModel,
    QModelIndex,
    QObject,
    Property,
    Qt,
    QUrl,
    Signal,
    Slot,
)

import odt
import sysinfo
from paths import resource_root
from xml_builder import build_configuration

class ProductModel(QAbstractListModel):

    NameRole = Qt.UserRole + 1
    IconRole = Qt.UserRole + 2
    AvailableRole = Qt.UserRole + 3
    SelectedRole = Qt.UserRole + 4

    _KEYS = {
        NameRole: "name",
        IconRole: "icon",
        AvailableRole: "available",
        SelectedRole: "selected",
    }

    def __init__(self, products, parent=None):
        super().__init__(parent)
        self._items = [
            {
                "value": p["value"],
                "name": p["name"],
                "icon": p["icon"],
                "available": True,
                "selected": True,
            }
            for p in products
        ]

    def rowCount(self, parent=QModelIndex()):
        return len(self._items)

    def roleNames(self):
        return {
            self.NameRole: b"name",
            self.IconRole: b"icon",
            self.AvailableRole: b"available",
            self.SelectedRole: b"selected",
        }

    def data(self, index, role=Qt.DisplayRole):
        if not index.isValid():
            return None
        key = self._KEYS.get(role)
        return self._items[index.row()][key] if key else None

    def setData(self, index, value, role=Qt.EditRole):
        if role != self.SelectedRole or not index.isValid():
            return False
        item = self._items[index.row()]
        if not item["available"]:
            return False
        item["selected"] = bool(value)
        self.dataChanged.emit(index, index, [role])
        return True

    def applyVersion(self, apps, optional_apps):
        apps, optional_apps = set(apps), set(optional_apps)
        for item in self._items:
            v = item["value"]
            item["available"] = v in apps or v in optional_apps
            item["selected"] = v in apps
        if self._items:
            self.dataChanged.emit(
                self.index(0),
                self.index(len(self._items) - 1),
                [self.AvailableRole, self.SelectedRole],
            )

    def excludedApps(self):
        return [i["value"] for i in self._items if i["available"] and not i["selected"]]

class LanguageModel(QAbstractListModel):

    NameRole = Qt.UserRole + 1
    SelectedRole = Qt.UserRole + 2

    _KEYS = {NameRole: "name", SelectedRole: "selected"}

    def __init__(self, languages, parent=None):
        super().__init__(parent)
        self._items = [
            {
                "value": l["value"],
                "name": l["name"],
                "default": l.get("default", False),
                "selected": l.get("default", False),
            }
            for l in languages
        ]

    def rowCount(self, parent=QModelIndex()):
        return len(self._items)

    def roleNames(self):
        return {self.NameRole: b"name", self.SelectedRole: b"selected"}

    def data(self, index, role=Qt.DisplayRole):
        if not index.isValid():
            return None
        key = self._KEYS.get(role)
        return self._items[index.row()][key] if key else None

    def setData(self, index, value, role=Qt.EditRole):
        if role != self.SelectedRole or not index.isValid():
            return False
        self._items[index.row()]["selected"] = bool(value)
        self.dataChanged.emit(index, index, [role])
        return True

    def selectedValues(self):
        return [i["value"] for i in self._items if i["selected"]]

    def resetDefaults(self):
        for item in self._items:
            item["selected"] = item["default"]
        if self._items:
            self.dataChanged.emit(
                self.index(0), self.index(len(self._items) - 1), [self.SelectedRole]
            )

class Backend(QObject):
    channelsChanged = Signal()
    exported = Signal(str)
    errorOccurred = Signal(str)
    installLog = Signal(str)
    installFinished = Signal(bool, str)
    installingChanged = Signal()

    def __init__(self, parent=None):
        super().__init__(parent)
        path = resource_root() / "data" / "catalog.json"
        self._catalog = json.loads(path.read_text(encoding="utf-8"))

        self._products = ProductModel(self._catalog["products"], self)
        self._languages = LanguageModel(self._catalog["languages"], self)

        self._version_index = 0
        self._installing = False
        self._thread = None
        self.applyVersion(0)

    @staticmethod
    def _pairs(items):
        return [{"name": i["name"], "value": i["value"]} for i in items]

    @Property(QObject, constant=True)
    def productModel(self):
        return self._products

    @Property(QObject, constant=True)
    def languageModel(self):
        return self._languages

    @Property(list, constant=True)
    def versions(self):
        return self._pairs(self._catalog["versions"])

    @Property(list, constant=True)
    def architectures(self):
        return self._pairs(self._catalog["architectures"])

    @Property(list, notify=channelsChanged)
    def channels(self):
        return self._pairs(self._catalog["versions"][self._version_index]["channels"])

    @Slot(int)
    def applyVersion(self, index):
        self._version_index = index
        v = self._catalog["versions"][index]
        self._products.applyVersion(v["apps"], v.get("optionalApps", []))
        self.channelsChanged.emit()

    @staticmethod
    def _default_index(items):
        for i, item in enumerate(items):
            if item.get("default"):
                return i
        return 0

    @Property(int, constant=True)
    def defaultArchitectureIndex(self):
        return self._default_index(self._catalog["architectures"])

    @Property(int, notify=channelsChanged)
    def defaultChannelIndex(self):
        return self._default_index(self._catalog["versions"][self._version_index]["channels"])

    @Slot()
    def resetDefaults(self):
        self._languages.resetDefaults()
        self.applyVersion(0)

    @Slot(QUrl, str, str, str)
    def exportConfig(self, target, version, architecture, channel):
        try:
            xml = build_configuration(
                version,
                architecture,
                channel,
                self._products.excludedApps(),
                self._languages.selectedValues(),
            )
            path = Path(target.toLocalFile())
            if path.suffix.lower() != ".xml":
                path = path.with_suffix(".xml")
            path.write_text(xml, encoding="utf-8")
        except ValueError as e:
            self.errorOccurred.emit(str(e))
        except OSError as e:
            self.errorOccurred.emit(f"Gagal menyimpan file: {e}")
        else:
            self.exported.emit(str(path))

    @Property(str, constant=True)
    def pcName(self):
        return sysinfo.pc_name()

    @Property(str, constant=True)
    def osName(self):
        return sysinfo.os_name()

    @Property(bool, notify=installingChanged)
    def isInstalling(self):
        return self._installing

    def _set_installing(self, value):
        self._installing = value
        self.installingChanged.emit()

    @Slot(str, str, str)
    def startInstall(self, version, architecture, channel):
        if self._installing:
            return
        dry_run = os.environ.get("OOIT_DRY_RUN") == "1"
        if not dry_run:
            if sys.platform != "win32":
                self.errorOccurred.emit("Instalasi hanya tersedia di Windows.")
                return
            if not sysinfo.is_admin():
                self.errorOccurred.emit("Jalankan aplikasi sebagai administrator untuk memasang Office.")
                return

        workdir = Path(tempfile.mkdtemp(prefix="ooit-"))
        try:
            xml = build_configuration(
                version,
                architecture,
                channel,
                self._products.excludedApps(),
                self._languages.selectedValues(),
                log_dir=workdir / "logs",
            )
        except ValueError as e:
            self.errorOccurred.emit(str(e))
            return

        self._set_installing(True)
        self._thread = threading.Thread(
            target=self._install_worker, args=(xml, workdir, dry_run), daemon=True
        )
        self._thread.start()

    def _install_worker(self, xml, workdir, dry_run):
        try:
            odt.install(xml, workdir, self.installLog.emit, dry_run=dry_run)
        except odt.OdtError as e:
            result = (False, str(e))
        except Exception as e:
            result = (False, f"Kesalahan tak terduga: {e}")
        else:
            result = (True, "Simulasi selesai (dry-run)." if dry_run else "Proses instalasi selesai.")
        self._set_installing(False)
        self.installFinished.emit(*result)

    @Slot(str, result=str)
    def readDoc(self, name):
        allowed = {"about": "resources/docs/about.md",
        "how-to-use": "resources/docs/how-to-use.md",
        "credits": "resources/docs/credits.md",
        "license": "THIRD_PARTY_LICENSES.txt"}

        if allowed[name] == allowed["license"]:
            try:
                return (resource_root() / allowed[name]).read_text(encoding="utf-8")
            except (KeyError, OSError):
                return "THIRD_PARTY_LICENSES.txt not found"
        else:
            try:
                raw_md = resource_root() / allowed[name]
                html_body = markdown.markdown(
                    raw_md.read_text(encoding="utf-8"),
                    extensions=["nl2br", "fenced_code", "tables"]
                )
                return f"""
                <style>
                    p {{ margin-top: 0px; margin-bottom: 10px; }}
                    h1, h2, h3 {{ margin-top: 16px; margin-bottom: 6px; }}
                    ul, ol {{ margin-top: 4px; margin-bottom: 10px; }}
                    li {{ margin-bottom: 4px; }}
                </style>
                {html_body}
                """
            except (KeyError, OSError):
                return f"(File {name} not found)"

    @Property(str, constant=True)
    def appVersion(self):
        return f"0.1.1"