import xml.etree.ElementTree as ET

import pytest

from xml_builder import build_configuration


def parse(xml_text):
    return ET.fromstring(xml_text)


def test_struktur_dasar():
    xml = build_configuration("ProPlus2024Volume", "64", "PerpetualVL2024", [], ["en-us"])
    root = parse(xml)
    add = root.find("Add")
    assert add.get("OfficeClientEdition") == "64"
    assert add.get("Channel") == "PerpetualVL2024"
    assert add.find("Product").get("ID") == "ProPlus2024Volume"


def test_exclude_app_dan_bahasa_berurutan():
    xml = build_configuration(
        "O365ProPlusRetail", "32", "Current",
        excluded_apps=["Access", "Teams"],
        languages=["MatchOS", "id-id"],
    )
    product = parse(xml).find("Add/Product")
    assert [e.get("ID") for e in product.findall("Language")] == ["MatchOS", "id-id"]
    assert [e.get("ID") for e in product.findall("ExcludeApp")] == ["Access", "Teams"]


def test_tanpa_exclude_tidak_ada_elemen_exclude():
    xml = build_configuration("Home2024Retail", "64", "Current", [], ["en-us"])
    assert parse(xml).find("Add/Product/ExcludeApp") is None


def test_eula_tidak_diterima_otomatis():
    xml = build_configuration("Home2024Retail", "64", "Current", [], ["en-us"])
    assert parse(xml).find("Display").get("AcceptEULA") == "FALSE"


def test_tanpa_bahasa_ditolak():
    with pytest.raises(ValueError, match="bahasa"):
        build_configuration("Home2024Retail", "64", "Current", [], [])


@pytest.mark.parametrize("args", [("", "64", "Current"), ("X", "", "Current"), ("X", "64", "")])
def test_field_wajib_kosong_ditolak(args):
    with pytest.raises(ValueError):
        build_configuration(*args, [], ["en-us"])


def test_logging_hanya_ada_bila_log_dir_diberikan():
    tanpa = build_configuration("Home2024Retail", "64", "Current", [], ["en-us"])
    assert parse(tanpa).find("Logging") is None

    dengan = build_configuration("Home2024Retail", "64", "Current", [], ["en-us"], log_dir="C:/tmp/logs")
    logging = parse(dengan).find("Logging")
    assert logging.get("Level") == "Standard"
    assert logging.get("Path") == "C:/tmp/logs"