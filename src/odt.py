import re
import subprocess
import urllib.error
import urllib.request
from pathlib import Path

SETUP_URL = "https://officecdn.microsoft.com/pr/wsus/setup.exe"
_PUBLISHER = re.compile(r"(^|,\s*)CN=Microsoft Corporation(,|$)")
_NO_WINDOW = getattr(subprocess, "CREATE_NO_WINDOW", 0)

class OdtError(Exception):
    """Kegagalan yang pesannya aman ditampilkan langsung ke pengguna."""


def download(url, dest, progress=None, timeout=30, opener=urllib.request.urlopen):
    request = urllib.request.Request(url, headers={"User-Agent": "OfficeOnlineInstaller"})
    try:
        with opener(request, timeout=timeout) as resp, open(dest, "wb") as out:
            total = int(resp.headers.get("Content-Length") or 0) or None
            done = 0
            while True:
                chunk = resp.read(64 * 1024)
                if not chunk:
                    break
                out.write(chunk)
                done += len(chunk)
                if progress:
                    progress(done, total)
    except OSError as e:
        raise OdtError(f"Gagal mengunduh setup.exe. Periksa koneksi internet. ({e})") from e


def _powershell(cmd):
    result = subprocess.run(
        cmd,
        capture_output=True,
        text=True,
        timeout=60,
        creationflags=_NO_WINDOW,
        stdin=subprocess.DEVNULL,
    )
    return result.stdout


def check_signature(path, runner=None):
    runner = runner or _powershell
    quoted = str(path).replace("'", "''")
    script = (
        f"$s = Get-AuthenticodeSignature -LiteralPath '{quoted}'; "
        "$s.Status; $s.SignerCertificate.Subject"
    )
    try:
        output = runner(["powershell", "-NoProfile", "-NonInteractive", "-Command", script])
    except (OSError, subprocess.SubprocessError) as e:
        raise OdtError(f"Tidak bisa memeriksa tanda tangan digital: {e}") from e

    lines = [line.strip() for line in output.splitlines() if line.strip()]
    status = lines[0] if lines else ""
    subject = lines[1] if len(lines) > 1 else ""
    if status != "Valid":
        raise OdtError(
            f"Tanda tangan digital setup.exe tidak valid (status: {status or 'tidak diketahui'}). "
            "Instalasi dibatalkan."
        )
    if not _PUBLISHER.search(subject):
        raise OdtError("setup.exe tidak ditandatangani oleh Microsoft Corporation. Instalasi dibatalkan.")


def _run_quiet(cmd):
    return subprocess.run(
        cmd,
        creationflags=_NO_WINDOW,
        stdin=subprocess.DEVNULL,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    ).returncode


def run_configure(setup_path, config_path, runner=None):
    runner = runner or _run_quiet
    return runner([str(setup_path), "/configure", str(config_path)])


def install(config_xml, workdir, log, *, dry_run=False,
            download_fn=download, verify_fn=check_signature, run_fn=run_configure):
    workdir = Path(workdir)
    workdir.mkdir(parents=True, exist_ok=True)
    config_path = workdir / "configuration.xml"
    config_path.write_text(config_xml, encoding="utf-8")
    setup_path = workdir / "setup.exe"
    log(f"Konfigurasi ditulis ke {config_path}")

    if dry_run:
        log(f"[dry-run] Akan mengunduh {SETUP_URL}")
        log(f"[dry-run] Akan menjalankan: setup.exe /configure {config_path}")
        return

    log("Mengunduh setup.exe dari Microsoft ...")
    last = [0]

    def on_progress(done, total):
        if not total:
            return
        step = done * 100 // total // 25 * 25
        if step > last[0]:
            last[0] = step
            log(f"  {step}%")

    download_fn(SETUP_URL, setup_path, progress=on_progress)

    with open(setup_path, "rb") as f:
        if f.read(2) != b"MZ":
            raise OdtError("File yang diunduh bukan program Windows yang valid.")

    log("Memeriksa tanda tangan digital ...")
    verify_fn(setup_path)
    log("Tanda tangan valid (Microsoft Corporation).")

    log("Menjalankan setup.exe /configure (ikuti jendela instalasi Microsoft) ...")
    code = run_fn(setup_path, config_path)
    if code != 0:
        raise OdtError(
            f"setup.exe selesai dengan kode {code}. Instalasi mungkin dibatalkan atau gagal. "
            f"Log ODT ada di {workdir / 'logs'}."
        )
    log("setup.exe selesai tanpa error.")