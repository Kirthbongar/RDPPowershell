# RDP Launcher

A lightweight connection manager for Windows admins, written in PowerShell with a WPF interface. Keep one list of your servers and open each one the right way:

- **Windows servers** open in Remote Desktop (`mstsc`)
- **Linux servers** open in PuTTY (SSH), with WinSCP for files
- **Web-managed devices** (ESXi, iDRAC, iLO, switches, printers...) open in your default browser

Everything is in a single `.ps1` file: no installer, no modules to install, and no passwords stored.

> Current version: **2.8**

---

## Features

### Connecting
- Connect by **DNS name or IP address** (toggle), by double-click, Enter or the Connect button
- **Quick connect:** type a server name or any address (`host`, `ssh user@host`, `https://host`) in the search box and press Enter. You can save unknown addresses to the list afterwards
- **Multi-select:** Ctrl/Shift+click several servers and connect to all of them, each with its own settings
- **Per-server options:** custom port, admin session (`/admin`), RD Gateway, your own username, SSH key file, SSH jump host (bastion), and display mode (full screen, all monitors or a window size)
- Launches `mstsc` with command-line switches instead of `.rdp` files, so it works where Group Policy blocks unsigned `.rdp` files
- **Web pages:** any server can also have a web page, so one entry covers an ESXi host by SSH *and* its web client
- **Management controllers:** store a server's iDRAC / iLO / XClarity / IPMI address with it, with "Open iDRAC" and "SSH to iDRAC" tools
- **Tray icon** with Favorites and Recent menus, and a **global hotkey** (default `Ctrl+Alt+R`) that brings up quick connect from any program

### Admin tools (Windows servers)
- C$ share, PowerShell remote session, ping -t and port test
- **Services** and **Event log** windows over PowerShell remoting (WinRM), with no extra RPC firewall rules needed. Classic MMC tools are optional
- **Server info:** OS, uptime, memory, CPU and disk space
- **Shadow** a user's Remote Desktop session (view or control)
- **Health overview:** uptime, pending reboot, low disk space, Automatic services not running and last update, flagged OK / Attention

### Certificates
- Background TLS certificate expiry checks on each server's https page and any extra ports (e.g. 636 for LDAPS)
- A colour-coded **CERT** column and a "Certificate expiring soon" filter
- Certificates window covering port checks, certificates **installed** on Windows servers, and certificates issued by your **AD CS** certificate authority (with a "renewed" flag). Exports to CSV

### Finding and organising servers
- Import from **CSV**, **Remote Desktop Connection Manager (.rdg)** or **Active Directory**
- **Discover devices:** network scan (with device-type recognition), DNS zone, DHCP reservations/leases and vCenter VM inventory, reviewed before import
- **DNS check:** compares saved names and IPs with DNS (forward and reverse) and can fix the saved values
- Search across all fields, plus filters for name, DNS, IP, group and type
- **Favorites**, a "Recent (last 7 days)" view, and a collapsible **Groups** view
- Movable, resizable and hideable columns. The layout is remembered
- **Bulk edit** several servers at once
- Duplicate protection on save and on every import

### Team use
- Keep **one server list on a shared folder**. It refreshes by itself when someone else changes it, and changes are merged safely so no one's edits are overwritten
- **Read-only mode** for people who may connect but not edit
- **Daily backups** of the list, with Restore
- A shared **connection record** (`connections.log`) of who connected to what and when
- Optional **self-update** from a master copy on a share

---

## Requirements

| Requirement | Needed for |
|---|---|
| Windows with **Windows PowerShell 5.1** or **PowerShell 7+** | Everything (WPF is Windows-only) |
| [PuTTY](https://www.putty.org) (`putty.exe`, plus `plink.exe` for jump hosts) | Linux / SSH connections |
| [WinSCP](https://winscp.net) | Opening files on Linux servers (optional) |
| PowerShell remoting (WinRM) enabled on target servers | Services, Event log, Health, server certificate stores |
| A domain-joined PC | Active Directory import and CA reading |
| DnsServer / DhcpServer modules on those servers | DNS zone and DHCP discovery |

PuTTY and WinSCP are found automatically (on the PATH, in Program Files, or next to the script). If they can't be found, the app asks you to browse to them once.

---

## Getting started

1. Download `RDP-Launcher.ps1`.
2. Run it:

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\RDP-Launcher.ps1
   ```

   The console window hides itself once the GUI opens.

3. On first run, two example servers are created. Edit or remove them, then add your own with **+ Add server** (`Ctrl+N`) or **Import...**.

**Tip:** make a desktop shortcut with the command above as its Target.

### Command-line switches

| Switch | What it does |
|---|---|
| `-ShowConsole` | Keeps the PowerShell console visible so errors are printed there |
| `-DebugLog` | Writes extra DEBUG lines to `RDPLauncher.log` (exact command lines, each status check result, and so on) |

> **Running elevated?** An elevated session doesn't see your mapped drive letters, so launch the script by its full UNC path (`\\server\share\...\RDP-Launcher.ps1`).

---

## Passwords and security

**The script never saves a password.**

- Only usernames, preferences and file paths are saved. Nothing in any settings file is a password.
- Remote Desktop is always started with `/prompt`, so Windows asks for your password every time.
- The script **deletes every saved Remote Desktop password** (all `TERMSRV/...` entries in Windows Credential Manager, plus saved RD Gateway passwords) at start-up, before each connection, once a minute while it's open, and when it closes. Note that this removes *all* saved RDP passwords for your Windows account, including ones saved outside this app.
- PuTTY and WinSCP ask for the password themselves. `-pw` is never used.
- Windows tools that use another account ask through Windows' own prompts (`runas /netonly`, `net use`, `Get-Credential`). Credentials are held in memory only for that action, never logged or written to disk. `/savecred` is never used.
- RDCMan imports ignore any saved credentials in the `.rdg` file.

**Things to be aware of:**

- **SSH transcripts are on by default.** Everything shown in the PuTTY window is saved to `Documents\RDP Launcher SSH Logs` (kept 90 days by default). Typed passwords aren't shown on screen, so they aren't recorded, but anything that *is* shown (e.g. `cat` of a config file containing secrets) is. Treat these logs as sensitive, or turn them off in the SSH options.
- **vCenter discovery** sends your vCenter username and password with Basic authentication over HTTPS. Only tick "Accept vCenter's certificate even if this PC does not trust it" on a network you trust.
- **Network scan** looks like a port scan to security tools (EDR, IDS, firewalls). The app asks for confirmation first and scans at most 4,096 addresses. Make sure scanning is allowed on your network.
- **Self-update** replaces the script with the master copy from the "Update from" location. Restrict write access to that location, and consider [code signing](#updates-and-code-signing).
- The app makes no internet connections of its own and sends no telemetry.

---

## Where files are kept

| File | Default location | Movable? |
|---|---|---|
| `servers.json` (server list) | `%APPDATA%\RDPLauncher` | Yes (Settings) |
| `Backups\servers_<date>.json` | Next to `servers.json` | With the list |
| `connections.log` (connection record) | Next to `servers.json` | With the list |
| `RDPLauncher.log` (activity and errors, rotates at 1 MB) | `%APPDATA%\RDPLauncher` | Yes (Settings) |
| SSH transcripts `<host>_<date>_SSH.log` / `.txt` | `Documents\RDP Launcher SSH Logs` | Yes (Settings) |
| `settings.json` (usernames, preferences, layout) | `%APPDATA%\RDPLauncher` | No |
| `personal.json` (favorites, your usernames and key file paths per server) | `%APPDATA%\RDPLauncher` | No |
| `history.json` (your "last connected" times) | `%APPDATA%\RDPLauncher` | No |
| `error.log` (only if the app fails to start) | `%APPDATA%\RDPLauncher` | No |

Folder paths in Settings can use environment variables, e.g. `\\server\logs\%USERNAME%`.

---

## Sharing one server list with a team

1. Open **Settings** and set the **Server list folder** to a shared folder (e.g. `\\server\share\RDP Launcher`).
2. Give people who maintain the list **Modify** permission on that folder, and people who only connect **Read** permission.

How it stays safe:
- Each change is applied to the latest copy on disk under a lock file, so two people editing at once both keep their changes.
- If someone else changed the server you're editing, you're shown both versions and choose.
- "Last connected", favorites and your own usernames are stored in *your* profile, so connecting never writes to the shared file.
- Users without write access get **read-only mode** automatically.

---

## CSV import / export format

Columns (the same layout **Export CSV** writes):

```
Name, DNS, IP, Group, Notes, Type, Port, Admin, WebEnabled, WebScheme, WebPort, WebPath,
Gateway, JumpHost, CertPorts, MgmtType, MgmtAddress, MgmtPort
```

- **Type:** `RDP` / `Windows` (default), `SSH` / `Linux` / `PuTTY`, or `Web` / `URL` / `Browser`
- Alternative column names are accepted: `DisplayName`/`Server` for Name, `DNSName`/`Hostname`/`FQDN` for DNS, `IPAddress`/`Address` for IP, `Protocol` for Type
- A `URL` (or `WebUrl`) column with a full link (e.g. `https://esxi01.contoso.local/ui`) fills in the web page fields automatically
- Rows with no DNS name and no IP are skipped

---

## Keyboard shortcuts

| Shortcut | Action |
|---|---|
| `Enter` / double-click | Connect to the selected server(s) |
| `Enter` in the search box | Quick connect |
| `Ctrl+Enter` | Open the selected server's web page |
| `Ctrl+Alt+R` (any program) | Bring up quick connect (changeable in Settings) |
| `Ctrl+F` | Search |
| `Ctrl+N` | Add server |
| `F2` | Edit selected server (bulk edit with several selected) |
| `Delete` | Remove selected server(s) |
| `Ctrl+D` | Add / remove favorite |
| `Ctrl+R` | Reload the server list |
| `F5` | Check online status of the servers shown |
| `Esc` | Clear the search box or filter you're typing in |
| Right-click a row | Every action for that server |
| Right-click a column header | Show / hide / reset columns |

---

## Updates and code signing

Point **Settings > Update from** at a master copy of `RDP-Launcher.ps1` (e.g. on a team share). At start-up, if the master copy has a higher `$AppVersion`, you're offered the update. Your current copy is kept as `RDP-Launcher.ps1.bak`. Raise `$AppVersion` in the master copy for every change you publish.

If your PCs only run signed scripts, sign the master copy:

```powershell
$cert = Get-ChildItem Cert:\CurrentUser\My -CodeSigningCert | Select-Object -First 1
Set-AuthenticodeSignature -FilePath .\RDP-Launcher.ps1 -Certificate $cert -TimestampServer http://timestamp.digicert.com
```

Any edit breaks the signature, so sign again after every change.

---

## Troubleshooting

- **Nothing happens when I start it:** run it with `-ShowConsole` from a PowerShell window to see errors. Start-up errors are also written to `%APPDATA%\RDPLauncher\error.log`.
- **Something failed while using it:** click **Open log folder** and check `RDPLauncher.log`. Start with `-DebugLog` for more detail.
- **"Your administrator has set policy that prevents the launching of this RDP file":** this app doesn't use `.rdp` files, so make sure you're on version 1.3 or later.
- **Services / Event log / Health can't read a server:** PowerShell remoting (WinRM) must be enabled on it, and your account must be an administrator there.
- **Shadow doesn't work:** the server needs the "Remote Desktop - Shadow" firewall rule, and Group Policy decides whether the user is asked and whether control is allowed.
- **Jump host fails:** the jump host login must use an SSH key (Pageant or the key file), and its host key must already be accepted (connect to it once with PuTTY).
- **Resolve can't find a name from an IP:** the IP has no reverse DNS record and the server doesn't answer NetBIOS. Type the DNS name instead and Resolve will fill in the IP.

---

## Contributing

The script is heavily commented. Start with the **HOW THE SCRIPT IS ORGANISED** and **DESIGN DECISIONS** sections in the help block at the top of the file.

> **Note for editors:** the help block at the top must end with a line containing only `#>`. Don't type that pair anywhere inside the block, or the rest of the file is treated as broken code.

When you change something, add a line to the **VERSION HISTORY** in the script and raise `$AppVersion`.

---

## License

<!-- Add your chosen license here, e.g. MIT, and include a LICENSE file in the repository. -->
