#### Requirements

- Windows 10 or 11 (tested on Windows 11)
- Administrator rights (the app asks for them when it starts)
- An internet connection

#### Install Office

1. Choose the **Office Version**, **Architecture**, and **Installation Channel**.
2. Turn off the apps you do not want. Apps that are unavailable for the chosen version are disabled.
3. Tick at least one language.
4. Click **Install Office**.

The app downloads Microsoft's setup.exe, checks its digital signature, and starts the installation.

#### Important if Office is already installed

- Apps you leave unchecked are **removed**. Keep checked every app you want to keep.
- Choose the **same language** and **architecture (32-bit or 64-bit)** as the installed Office. A mismatch can make the installation fail.
- A Click-to-Run installation cannot coexist with an MSI-based Office of the same version.

#### Export only

**Export Config to XML** saves a configuration.xml file without installing anything.

#### Troubleshooting

- ODT's own logs are in the folder shown in the error message.
- Windows SmartScreen may warn about this app because it is not code-signed. Choose **More info**, then **Run anyway**, if you downloaded it from this project's release page.