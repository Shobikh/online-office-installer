import json
from pathlib import Path

from PySide6.QtCore import (
    QAbstractListModel,
    QModelIndex,
    QObject,
    Property,
    Qt,
    Signal,
    Slot,
)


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
            {"value": l["value"], "name": l["name"], "selected": l.get("default", False)}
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


class Backend(QObject):
    channelsChanged = Signal()

    def __init__(self, parent=None):
        super().__init__(parent)
        path = Path(__file__).parent.parent / "data" / "catalog.json"
        self._catalog = json.loads(path.read_text(encoding="utf-8"))

        self._products = ProductModel(self._catalog["products"], self)
        self._languages = LanguageModel(self._catalog["languages"], self)

        self._version_index = 0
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