import xml.etree.ElementTree as ET

import pytest
from PySide6.QtCore import QCoreApplication, QUrl

from backend import Backend


@pytest.fixture(scope="module")
def app():
    return QCoreApplication.instance() or QCoreApplication([])


@pytest.fixture
def backend(app):
    return Backend()


def role(model, row, name):
    r = {v.decode(): k for k, v in model.roleNames().items()}[name]
    return model.data(model.index(row), r)


def index_of(model, value):
    return next(i for i, item in enumerate(model._items) if item["value"] == value)


def names(model, field):
    return [role(model, i, field) for i in range(model.rowCount())]


def test_versi_2024_menonaktifkan_publisher_dan_teams(backend):
    backend.applyVersion(4)
    products = backend.productModel
    i_pub, i_teams = names(products, "name").index("Publisher"), names(products, "name").index("Microsoft Teams")
    assert role(products, i_pub, "available") is False
    assert role(products, i_teams, "available") is False


def test_channel_mengikuti_versi(backend):
    backend.applyVersion(0)
    assert len(backend.channels) == 6
    backend.applyVersion(4)
    assert [c["value"] for c in backend.channels] == ["PerpetualVL2024"]


def test_reset_mengembalikan_produk_dan_bahasa(backend):
    backend.applyVersion(4)
    backend.productModel.setData(backend.productModel.index(0), False, backend.productModel.SelectedRole)
    lang = backend.languageModel
    lang.setData(lang.index(index_of(lang, "id-id")), True, lang.SelectedRole)
    assert lang.selectedValues() == ["en-us", "id-id"]

    backend.resetDefaults()

    assert lang.selectedValues() == ["en-us"]
    assert backend.productModel.excludedApps() == ["Lync"]
    assert backend.defaultChannelIndex == 0
    assert backend.defaultArchitectureIndex == 0


def test_export_menulis_xml_valid(backend, tmp_path):
    backend.applyVersion(4)
    backend.productModel.setData(backend.productModel.index(5), False, backend.productModel.SelectedRole)
    hasil = []
    backend.exported.connect(hasil.append)

    target = tmp_path / "conf"
    backend.exportConfig(QUrl.fromLocalFile(str(target)), "ProPlus2024Volume", "64", "PerpetualVL2024")

    assert hasil == [str(tmp_path / "conf.xml")]
    root = ET.parse(tmp_path / "conf.xml").getroot()
    product = root.find("Add/Product")
    assert product.get("ID") == "ProPlus2024Volume"
    assert [e.get("ID") for e in product.findall("ExcludeApp")] == ["Access", "Lync"]
    assert [e.get("ID") for e in product.findall("Language")] == ["en-us"]


def test_export_tanpa_bahasa_memicu_error(backend, tmp_path):
    lang = backend.languageModel
    lang.setData(lang.index(index_of(lang, "en-us")), False, lang.SelectedRole)
    pesan = []
    backend.errorOccurred.connect(pesan.append)

    backend.exportConfig(QUrl.fromLocalFile(str(tmp_path / "x.xml")), "Home2024Retail", "64", "Current")

    assert pesan and "bahasa" in pesan[0]
    assert not (tmp_path / "x.xml").exists()


def test_export_ke_folder_tak_ada_memicu_error(backend, tmp_path):
    pesan = []
    backend.errorOccurred.connect(pesan.append)
    backend.exportConfig(QUrl.fromLocalFile(str(tmp_path / "tidak" / "ada" / "x.xml")), "Home2024Retail", "64", "Current")
    assert pesan and "Gagal menyimpan" in pesan[0]


def test_default_bahasa_adalah_en_us_dan_matchos_tidak_ada(backend):
    lang = backend.languageModel
    assert lang.selectedValues() == ["en-us"]
    assert "MatchOS" not in [item["value"] for item in lang._items]