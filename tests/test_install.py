import sys

import pytest
from PySide6.QtCore import QCoreApplication, Qt, QUrl

import sysinfo
from backend import Backend

DIRECT = Qt.DirectConnection


@pytest.fixture(scope="module")
def app():
    return QCoreApplication.instance() or QCoreApplication([])


@pytest.fixture
def backend(app):
    return Backend()


def pantau(backend):
    errors, logs, done = [], [], []
    backend.errorOccurred.connect(errors.append, DIRECT)
    backend.installLog.connect(logs.append, DIRECT)
    backend.installFinished.connect(lambda ok, msg: done.append((ok, msg)), DIRECT)
    return errors, logs, done


def test_ditolak_di_non_windows(backend, monkeypatch):
    monkeypatch.delenv("OOIT_DRY_RUN", raising=False)
    monkeypatch.setattr(sys, "platform", "linux")
    errors, logs, done = pantau(backend)
    backend.startInstall("O365ProPlusRetail", "64", "Current")
    assert errors == ["Instalasi hanya tersedia di Windows."]
    assert not backend.isInstalling and not logs and not done


def test_ditolak_tanpa_hak_admin(backend, monkeypatch):
    monkeypatch.delenv("OOIT_DRY_RUN", raising=False)
    monkeypatch.setattr(sys, "platform", "win32")
    monkeypatch.setattr(sysinfo, "is_admin", lambda: False)
    errors, _, done = pantau(backend)
    backend.startInstall("O365ProPlusRetail", "64", "Current")
    assert errors and "administrator" in errors[0]
    assert not done


def test_dry_run_menjalankan_seluruh_alur(backend, monkeypatch):
    monkeypatch.setenv("OOIT_DRY_RUN", "1")
    errors, logs, done = pantau(backend)
    backend.startInstall("O365ProPlusRetail", "64", "Current")
    backend._thread.join(5)
    assert not errors
    assert any("[dry-run]" in l for l in logs)
    assert done == [(True, "Simulasi selesai (dry-run).")]
    assert backend.isInstalling is False


def test_tanpa_bahasa_tidak_memulai_thread(backend, monkeypatch):
    monkeypatch.setenv("OOIT_DRY_RUN", "1")
    lang = backend.languageModel
    lang.setData(lang.index(0), False, lang.SelectedRole)
    errors, _, done = pantau(backend)
    backend.startInstall("O365ProPlusRetail", "64", "Current")
    assert errors and "bahasa" in errors[0]
    assert not done and backend.isInstalling is False


def test_konfigurasi_install_memuat_logging_tapi_export_tidak(backend, monkeypatch, tmp_path):
    monkeypatch.setenv("OOIT_DRY_RUN", "1")
    _, logs, _ = pantau(backend)
    backend.startInstall("O365ProPlusRetail", "64", "Current")
    backend._thread.join(5)
    config_line = next(l for l in logs if l.startswith("Konfigurasi ditulis ke"))
    xml = open(config_line.split(" ke ", 1)[1], encoding="utf-8").read()
    assert "<Logging" in xml

    backend.exportConfig(QUrl.fromLocalFile(str(tmp_path / "c.xml")), "O365ProPlusRetail", "64", "Current")
    assert "<Logging" not in (tmp_path / "c.xml").read_text(encoding="utf-8")