import functools
import http.server
import threading
from pathlib import Path

import pytest

import odt
from odt import OdtError

EXE = b"MZ" + b"x" * 200_000


@pytest.fixture
def server(tmp_path):
    (tmp_path / "setup.exe").write_bytes(EXE)
    handler = functools.partial(http.server.SimpleHTTPRequestHandler, directory=str(tmp_path))
    handler.log_message = lambda *a, **k: None
    httpd = http.server.ThreadingHTTPServer(("127.0.0.1", 0), handler)
    threading.Thread(target=httpd.serve_forever, daemon=True).start()
    yield f"http://127.0.0.1:{httpd.server_port}/setup.exe"
    httpd.shutdown()


def test_download_menulis_file_dan_melapor_progres(server, tmp_path):
    dest = tmp_path / "out.exe"
    laporan = []
    odt.download(server, dest, progress=lambda done, total: laporan.append((done, total)))
    assert dest.read_bytes() == EXE
    assert laporan[-1] == (len(EXE), len(EXE))
    assert [d for d, _ in laporan] == sorted(d for d, _ in laporan)


def test_download_gagal_menjadi_odt_error(tmp_path):
    with pytest.raises(OdtError, match="Gagal mengunduh"):
        odt.download("http://127.0.0.1:1/setup.exe", tmp_path / "x.exe", timeout=2)


def test_download_404_menjadi_odt_error(server, tmp_path):
    with pytest.raises(OdtError, match="Gagal mengunduh"):
        odt.download(server.replace("setup.exe", "tidak-ada.exe"), tmp_path / "x.exe")


def runner_dengan(output):
    return lambda cmd: output


def test_tanda_tangan_valid_microsoft_diterima():
    out = "Valid\nCN=Microsoft Corporation, O=Microsoft Corporation, L=Redmond, S=Washington, C=US\n"
    odt.check_signature("setup.exe", runner_dengan(out))


@pytest.mark.parametrize("out, pesan", [
    ("NotSigned\n\n", "tidak valid"),
    ("HashMismatch\nCN=Microsoft Corporation\n", "tidak valid"),
    ("", "tidak valid"),
    ("Valid\nCN=Penerbit Lain, O=Penerbit Lain\n", "bukan.*Microsoft|tidak ditandatangani oleh Microsoft"),
    ("Valid\nCN=Microsoft Corporation Palsu, O=X\n", "tidak ditandatangani oleh Microsoft"),
])
def test_tanda_tangan_buruk_ditolak(out, pesan):
    with pytest.raises(OdtError, match=pesan):
        odt.check_signature("setup.exe", runner_dengan(out))


def test_powershell_tidak_ada_menjadi_odt_error():
    def runner(cmd):
        raise FileNotFoundError("powershell")
    with pytest.raises(OdtError, match="tanda tangan"):
        odt.check_signature("setup.exe", runner)


def test_path_dengan_kutip_di_escape():
    dilihat = []
    odt.check_signature("C:/a'b/setup.exe", lambda cmd: dilihat.append(cmd[-1]) or "Valid\nCN=Microsoft Corporation\n")
    assert "a''b" in dilihat[0]


def test_run_configure_menyusun_perintah():
    dilihat = []
    code = odt.run_configure("S/setup.exe", "S/configuration.xml", runner=lambda c: dilihat.append(c) or 0)
    assert code == 0
    assert dilihat == [["S/setup.exe", "/configure", "S/configuration.xml"]]


def fakes(calls, exe=b"MZ-palsu", exit_code=0, verify_error=None):
    def dl(url, dest, progress=None):
        calls.append("download")
        Path(dest).write_bytes(exe)
        if progress:
            progress(1, 4); progress(2, 4); progress(4, 4)

    def verify(path):
        calls.append("verify")
        if verify_error:
            raise verify_error

    def run(setup, config):
        calls.append("run")
        return exit_code

    return dict(download_fn=dl, verify_fn=verify, run_fn=run)


def test_install_urutan_langkah(tmp_path):
    calls, logs = [], []
    odt.install("<Configuration/>", tmp_path, logs.append, **fakes(calls))
    assert calls == ["download", "verify", "run"]
    assert (tmp_path / "configuration.xml").read_text() == "<Configuration/>"
    assert any("25%" in l for l in logs) and any("100%" in l for l in logs)


def test_install_berhenti_bila_tanda_tangan_buruk(tmp_path):
    calls = []
    with pytest.raises(OdtError, match="tanda tangan"):
        odt.install("<c/>", tmp_path, lambda m: None, **fakes(calls, verify_error=OdtError("tanda tangan buruk")))
    assert "run" not in calls


def test_install_menolak_file_bukan_exe(tmp_path):
    calls = []
    with pytest.raises(OdtError, match="bukan program Windows"):
        odt.install("<c/>", tmp_path, lambda m: None, **fakes(calls, exe=b"<html>error</html>"))
    assert calls == ["download"]


def test_install_kode_keluar_nonzero_menjadi_error(tmp_path):
    with pytest.raises(OdtError, match="kode 1603"):
        odt.install("<c/>", tmp_path, lambda m: None, **fakes([], exit_code=1603))


def test_dry_run_tidak_mengunduh_atau_menjalankan(tmp_path):
    calls, logs = [], []
    odt.install("<c/>", tmp_path, logs.append, dry_run=True, **fakes(calls))
    assert calls == []
    assert any("[dry-run]" in l for l in logs)
    assert (tmp_path / "configuration.xml").exists()