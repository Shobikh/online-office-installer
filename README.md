<h1 align="center">Online Office Installer</h1>

<p align="center">
    <img src="docs/images/main-window.png" alt="Main Window" width=1000>
    <img src="docs/images/main-window-2.png" alt="Main Window 2" width=1000>
    <img src="docs/images/help-n-doc.png" alt="Help Doc Page" width=1000>
</p>

<p align="center">
    <p align="center">
	<a href="https://github.com/shobikh/online-office-installer/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/shobikh/online-office-installer/ci.yml?branch=main&label=CI&style=flat-square" alt="CI"></a>
	<img src="https://img.shields.io/badge/python-3.10%2B-blue?style=flat-square" alt="python">
	<img src="https://img.shields.io/badge/status-beta-orange?style=flat-square" alt="beta">
	<a href="https://github.com/shobikh/online-office-installer/releases"><img src="https://img.shields.io/github/v/release/shobikh/online-office-installer?include_prereleases&style=flat-square" alt="release"></a>
	<a href="https://github.com/Shobikh/online-office-installer/blob/main/LICENSE"><img src="https://img.shields.io/github/license/shobikh/online-office-installer?style=flat-square" alt="LICENSE"></a>
	<img src="https://img.shields.io/badge/platform-Windows%2010%20%7C%2011-blue?style=flat-square" alt="platform">
</p>

A simple graphical interface for the Microsoft **Office Deployment Tool (ODT)**.

**Status: beta (v0.1.0).** Please read Known limitations before using it.

> **DISCLAIMER**
> 
> This project is **not affiliated with, endorsed by, or sponsored by Microsoft Corporation**. Microsoft, Microsoft 365, Microsoft Office, and Office Deployment Tool are products and trademarks of Microsoft Corporation.

---
## Features
- Choose the Office version (Microsoft 365, Office LTSC and Retail 2019-2024), architecture, and channel. The channel list follows the selected version.
- Apps that are not available for the selected version are disabled automatically.
- Choose one or more languages.
- Install Office
- **Export Config to XML** (this will save the configuration without installing anything)
- Help & Documentation (About, How to Use, Credits, and License).
---
## Known limitations
- **If Office is already installed, apps you leave unchecked will be REMOVED.** ODT treats a configuration as the desired end state. Keep checked every app you want to keep.
- The language and architecture (32/64-bit) must match the installed Office, otherwise the installation can fail.
- Project and Visio are only available as separate version choices. They cannot yet be added alongside Office.
- There is no in-app installation log yet. Installation progress is shown in Microsoft's own window.
- The application is not code-signed, so Windows SmartScreen may show a warning.

Fixes for these are planned for the next release.

---
## Requirements
- Windows 10 or 11, 64-bit (tested on Windows 11)
- Administrator rights. The app requests them automatically on launch because installing Office requires them.
- An internet connection
---
## Download and use
1. Download `OfficeOnlineInstaller.exe` and `SHA256SUMS.txt` from the [Releases](https://github.com/shobikh/online-office-installer/releases) page.
2. Verify the file in PowerShell and compare the result with `SHA256SUMS.txt`:
    
    ```powershell
    Get-FileHash .\OfficeOnlineInstaller.exe -Algorithm SHA256
    ```
    
3. Run `OfficeOnlineInstaller.exe`. If SmartScreen appears, choose **More info**, then **Run anyway**. Approve the UAC prompt.
4. Choose the **Office Version**, **Architecture**, and **Installation Channel**.
5. Turn off the apps you do not want, and tick at least one language.
6. Click **Install Office**, or **Export Config to XML** to only save the configuration.

### If the installation fails

- The error message is shown in the result dialog.
- ODT logs are saved in `%TEMP%\ooit-xxxxxxxx\logs` (pick the most recent `ooit-` folder).
- Make sure the language and architecture match the Office that is already installed.
---
## How it works and security
The app does **not** bundle any Microsoft files. When you click Install:

1. Your choices are written as a `configuration.xml` in a temporary folder.
2. `setup.exe` is downloaded from Microsoft's servers (`officecdn.microsoft.com`).
3. Its Authenticode digital signature is checked. The file is only run if the signature is valid and issued to `Microsoft Corporation`.
4. `setup.exe /configure` is run.
---
## Running from source
Requires Python 3.10 or newer. Clone the repository first:

```bash
git clone https://github.com/shobikh/online-office-installer.git
cd online-office-installer
```

Then choose one of the two options.

### Using uv (recommended)

[uv](https://docs.astral.sh/uv/) installs the exact versions pinned in `uv.lock`.

```bash
uv sync
uv run python src/main.py
```

### Using venv and pip

Linux/macOS:

```bash
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
python src/main.py
```

Windows (PowerShell):

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
python src\main.py
```

If PowerShell refuses to run the activation script, run `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` once. On Windows, use `py -m venv .venv` if `python` is not recognized.

`requirements.txt` lists the runtime dependencies only and is generated from `uv.lock`, so do not edit it by hand (see Contributing notes).

### Notes

The interface, the catalog, and Export work on any operating system. **Install only works on Windows.** To try the Install flow without downloading or running `setup.exe` (for example on Linux), set `OOIT_DRY_RUN=1` before starting the app:

```bash
OOIT_DRY_RUN=1 uv run python src/main.py
```

```powershell
$env:OOIT_DRY_RUN = "1"; uv run python src/main.py
```

With second option, use `python` instead of `uv run python` inside the activated venv.

Automated tests:

```bash
uv run pytest                  # option A
pip install pytest && pytest   # option B
```

On a headless machine, prefix the command with `QT_QPA_PLATFORM=offscreen`.

---
## Building the `.exe`
Releases are built automatically by GitHub Actions (`.github/workflows/build.yml`, Windows runner) whenever a `v*` tag is pushed. A `.exe` cannot be built from Linux.

A local build on Windows uses the same command as the workflow. _Note: this local build path has not been tested by the maintainer; the CI build is what is tested._

```powershell
uv sync --group build
uv run pyinstaller --noconfirm --onefile --windowed --uac-admin `
  --name OfficeOnlineInstaller --paths src `
  --add-data "qml;qml" --add-data "data;data" --add-data "resources;resources" `
  --add-data "THIRD_PARTY_LICENSES.txt;." `
  src/main.py
```

The result is at `dist\OfficeOnlineInstaller.exe`. To see startup errors, build without `--windowed`.

---
## Project structure
---
```text
.  
├── data  
│   └── catalog.json  
├── LICENSE  
├── pyproject.toml  
├── qml  
│   ├── components  
│   ├── Main.qml  
│   ├── MainWindow.ui.qml  
│   └── views  
├── README.md  
├── requirements.txt  
├── resources  
│   ├── assets  
│   └── docs  
├── src  
│   ├── backend.py  
│   ├── main.py  
│   ├── odt.py  
│   ├── paths.py  
│   ├── sysinfo.py  
│   └── xml_builder.py  
├── tests  
│   ├── test_backend.py  
│   ├── test_install.py  
│   ├── test_odt.py  
│   ├── test_sysinfo.py  
│   └── test_xml_builder.py  
├── THIRD_PARTY_LICENSES.txt  
└── uv.lock
```
---
## Contributing notes
- Add dependencies with `uv add` (use `--group build` for build tools and `--dev` for test tools), and commit `pyproject.toml` and `uv.lock` together.
- After changing runtime dependencies, regenerate `requirements.txt`:
    
    ```bash
    uv export --no-dev --no-hashes --no-emit-project -o requirements.txt
    ```
    
- If you add a runtime dependency, also update `THIRD_PARTY_LICENSES.txt`.
---
## License and Attribution
The source code is licensed under the MIT License. Third-party licenses (Qt/PySide6 under LGPL-3.0, Python, PyInstaller, and others) and the Icons8 icon attribution are in THIRD_PARTY_LICENSES.txt, which can also be read in the app under **Help & Documentation**.

---
## Issues and feedback
Report bugs or suggest features in [Issues](https://github.com/shobikh/online-office-installer/issues). Please include your Office version, operating system, and the error message.
