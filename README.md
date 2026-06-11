# OVPN Profiler

OVPN Profiler is a native Windows desktop application (built with PowerShell WinForms) that automatically reads OpenVPN profile templates, prompts the user for credentials, and generates a personalized `.ovpn` file ready for import.

## Features

- **Native Windows GUI**: Built entirely with PowerShell and Windows Forms. No installation required.
- **Smart Parsing**: Automatically scans the `profiles/` directory for organizations and `.ovpn` files.
- **Import Key Auto-Fill**: Intelligently extracts the import key from the profile's filename (e.g., `Org_User_123456`) and pre-fills the input field.
- **Credential Injection**: Injects the provided username and password directly into the `<auth-user-pass>` block of the OpenVPN profile.
- **One-Click Generation**: Saves the newly generated profile to the `Output/` directory and opens it automatically.

## Directory Structure

To use the tool, you need to set up the following directory structure in the same folder as the script or executable:

```text
.
├── OVPN-Profiler.ps1  (or .exe)
├── Output/            (Generated profiles will be saved here)
└── profiles/
    ├── Organization1/
    │   └── Org1_Template_112233.ovpn
    └── Organization2/
        └── Org2_Template_445566.ovpn
```

## How to Run the Script

If you want to run the application from the source code, simply execute the script using PowerShell:

1. Right-click the `OVPN-Profiler.ps1` file.
2. Select **Run with PowerShell**.

Alternatively, run it from a PowerShell terminal:
```powershell
.\OVPN-Profiler.ps1
```

## How to Compile into an Executable (.exe)

You can easily compile this PowerShell script into a standalone Windows executable (`.exe`) using the `ps2exe` module. This hides the console window and provides a seamless desktop experience.

### Compilation Steps:

1. Open PowerShell as Administrator.
2. Install the `ps2exe` module (only needs to be done once):
   ```powershell
   Install-Module ps2exe -Scope CurrentUser -Force
   ```
3. Compile the script:
   ```powershell
   Invoke-ps2exe .\OVPN-Profiler.ps1 .\OVPN-Profiler.exe -noConsole
   ```
4. You can now distribute the generated `OVPN-Profiler.exe` file. Ensure the `profiles/` folder is placed alongside it.

## License

This project is provided as-is under the MIT License.
