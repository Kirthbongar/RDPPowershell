<#
.SYNOPSIS
    RDP Launcher - a lightweight connection manager with a clean WPF interface. Opens Windows
    servers in Remote Desktop (mstsc), Linux servers in PuTTY (SSH), and web pages (such as
    an ESXi host's web client) in the default browser.

.DESCRIPTION
    - Keeps a list of servers with a display name, DNS name, IP address, group, notes, type
      (Windows / Linux / Web only), optional custom port and optional web page.
    - Connect by DNS name or by IP address (toggle), with a double-click, the Connect button or Enter.
    - Remembers your usernames only (one for Windows, one for SSH). Your password is NEVER
      saved by this script: Windows or PuTTY asks you for it every time you connect.
    - Launches mstsc directly with command-line switches (no .rdp files), so it works where
      Group Policy blocks unsigned .rdp files.
    - Always clears any password Windows has cached for the server before connecting,
      so you are prompted for your password every time.
    - Per-server "admin session" option (mstsc /admin) for RDS session hosts, with a
      quick on/off switch on the connect panel.
    - Linux servers: mark a server as "Linux (SSH)" and Connect opens PuTTY instead of
      Remote Desktop, with a separate SSH username and an optional custom port.
    - SSH session logs: PuTTY saves a transcript of every SSH session (on by default) as
      <host>_<date>_SSH.log, for config backups and a record of what was done.
    - Web pages: any server can also have a web page (protocol, port, path), so one entry
      covers e.g. an ESXi host by SSH AND its web client. "Web only" entries are for devices
      managed only through a browser. Open it with Ctrl+Enter, the "Open web page" button,
      the link in the side panel or the right-click menu.
    - Right-click menu on every server: connect, open web page, open files with WinSCP
      (Linux), favorite, Windows tools (C$ share, Computer Management, Services, Event
      Viewer, PowerShell remote session), ping -t, test a port, copy web link / DNS name /
      IP address, edit, remove.
    - The same tools as buttons in a TOOLS section of the right-hand panel, showing only
      the ones that apply to the selected server's type.
    - Certificate expiry tracking: the TLS certificate on each server's https web page and
      on any extra ports you list (e.g. 636 for LDAPS) is checked in the background. A CERT
      column shows the days left in colour, a "Certificate expiring soon" filter finds the
      urgent ones, and the Certificates window lists them all with a CSV export.
    - Server info: uptime, OS, memory, CPU and disk space of a Windows server, read in the
      background and shown in the side panel.
    - Shadow a session: pick a user's Remote Desktop session on a Windows server and view
      or control it (mstsc /shadow).
    - Windows tools ask for an account and password every time (Settings), so they work
      with your admin account even when you are signed in with another one. The passwords
      are never saved.
    - Certificates installed on Windows servers (their certificate stores) and
      certificates issued by your AD CS certificate authority, with a "renewed" flag, in
      the same Certificates window as the port checks.
    - DNS check: compares every server's saved DNS name and IP with DNS (forward and
      reverse records) and can update the saved values from DNS.
    - Per-server display (full screen, all monitors or a window size), personal to you.
    - Services and Event log windows for Windows servers over PowerShell remoting (no
      extra firewall rules): list / search services and start, stop or restart them;
      read and search event logs with level, time, ID and source filters, CSV export.
      The classic MMC tools (which need RPC firewall rules) are optional in Settings.
    - Management controllers (iDRAC, iLO, XClarity, IPMI): a second address per server,
      with an MGMT column coloured by the status check, "Open iDRAC" / "SSH to iDRAC"
      tools, and its certificate included in the certificate check.
    - Health overview: uptime, pending reboot, low disk space, Automatic services not
      running and last update of every Windows server, flagged OK / Attention, over
      PowerShell remoting.
    - Discover devices (Import... menu): network scan of address ranges with device type
      recognition (Windows, Linux/SSH, iDRAC/iLO/XClarity, ESXi, vCenter, Proxmox, storage,
      printers, UPS/PDU, network gear), DNS zone, DHCP reservations/leases and vCenter VM
      inventory; review, then import, with management controllers attached to their
      servers.
    - Favorites (star, Ctrl+D) pinned to the top, plus "* Favorites" and "Recent (last 7
      days)" entries in the Group drop-down. Favorites are personal.
    - Several servers at once: Ctrl+click / Shift+click, then Connect (each opens with its
      own settings) or Remove.
    - Quick connect: type a server (or any address: "host", "ssh user@host",
      "https://host") in the search box and press Enter. Unknown addresses can be saved
      to the list afterwards.
    - Per-server options: your own username for that server (personal), RD Gateway
      (Windows), SSH key file (personal) and jump host / bastion (Linux).
    - Duplicate protection: saving a server, or any import, warns if another server
      already has the same name, DNS name or IP address.
    - Import from CSV, Remote Desktop Connection Manager (.rdg) files or Active Directory.
    - Server list with a NOTES column and a horizontal scroll bar for when the columns are
      wider than the window (the NAME column stays in place while scrolling sideways).
    - Search box (all fields) plus a filter bar: type-to-filter boxes for Name, DNS name and
      IP address, and drop-down lists for Group and Type. All of them combine.
    - Shared server lists: the list can live on a shared folder and be edited by several
      people. The list refreshes by itself when someone else changes it (and with the
      Refresh button / Ctrl+R), each change is applied to the latest copy on disk so no
      one's edits are overwritten, and "Last connected" is personal so connecting never
      writes to the shared file.
    - Read-only mode for people who may use but not change a shared list, daily automatic
      backups of the list with a Restore button, and a shared connection record
      (connections.log) of who connected to what and when.
    - Online status check (TCP port test) that runs in the background, by itself every few
      minutes and on demand (F5), with the time of the last check in the status bar.
    - SSH transcripts tidied automatically: old ones deleted after a set number of days,
      and a plain-text .txt copy without terminal codes. CSV export.
    - Bulk edit: select several servers and Edit changes group, type, port, admin,
      gateway, jump host, certificate ports, notes, favorite or your username on all of
      them at once.
    - Groups view: the "Groups" switch shows the list under collapsible group headings
      (remembered, with Expand all / Collapse all on the column header menu).
    - Tray icon with Favorites and Recent menus (connect straight from the tray), minimize
      to tray, and a global hotkey (default Ctrl+Alt+R) that brings up quick connect from
      any program.
    - Columns can be moved (drag the header) and shown or hidden (right-click a header).
      The window position and size, column order, widths, hidden columns and sort order
      are remembered.
    - Optional self-update from a master copy of the script on a share.
    - Activity and error log (RDPLauncher.log) with an "Open log folder" button, and a
      -DebugLog switch for extra troubleshooting detail.
    - Resolve button (add/edit dialog): DNS name -> IP, or IP -> DNS name. If there is no
      reverse DNS record for the IP, it tries "ping -a" and then NetBIOS to find the name
      (this cannot succeed if the server is not in reverse DNS and does not answer
      NetBIOS; then type the DNS name instead).

    Where files are kept (the first three folders can be changed in the Settings window;
    the locations shown are the defaults):
      Server list        %APPDATA%\RDPLauncher\servers.json
                         (plus servers.json.unreadable-<date-time> only if servers.json could
                         not be read, servers.json.bak-<date-time> when a list in a new
                         folder was replaced from Settings, and for a moment during each
                         save servers.json.lock and servers.json.tmp - see "Sharing one
                         server list")
                         Next to it: Backups\servers_<yyyy-MM-dd>.json (daily backups) and
                         Backups\servers_before-restore_<date-time>.json (made by Restore),
                         and connections.log (+ connections.log.1) - the connection record.
      Application log    %APPDATA%\RDPLauncher\RDPLauncher.log  (activity, warnings, errors)
                         %APPDATA%\RDPLauncher\RDPLauncher.log.1 (previous log, once it passes 1 MB)
      SSH transcripts    Documents\RDP Launcher SSH Logs\<host>_<date>_SSH.log
                         and <host>_<date>_SSH.txt (plain-text copy)
    Always in %APPDATA%\RDPLauncher (cannot be moved):
      settings.json      usernames, preferences, PuTTY / WinSCP locations, the Settings
                         window choices and the window layout - no password
      history.json       your personal "Last connected" time for each server
      personal.json      your favorites, and your own username / SSH key file (the file
                         path only) for particular servers - no password
      error.log          only created if the app fails to start
    After a self-update, the previous version of the script is kept next to it as
    RDP-Launcher.ps1.bak.

.EXAMPLE
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\RDP-Launcher.ps1

    Starts the launcher. The console window hides itself once the GUI opens.

.EXAMPLE
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\RDP-Launcher.ps1 -ShowConsole

    Starts the launcher and keeps the console visible, which is useful for troubleshooting
    because any PowerShell errors will be printed there.

.EXAMPLE
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\RDP-Launcher.ps1 -DebugLog

    Starts the launcher with extra DEBUG lines in RDPLauncher.log (exact command lines,
    Resolve steps, each status-check result, settings loaded). To use it from the desktop
    shortcut, add -DebugLog to the end of the shortcut's Target, then remove it again when
    finished troubleshooting.

.NOTES
    Requires Windows PowerShell 5.1 or PowerShell 7+ on Windows (WPF is Windows-only).

    NOTE FOR EDITORS: this help block must end with a line containing only the characters
    hash and greater-than. Never type that pair anywhere inside this block, or the block
    ends early and the rest of the text becomes broken code (this happened once, in 1.7).

    Keyboard shortcuts:
        Enter / double-click   Connect to the selected server(s) (main connection)
        Enter in search box    Quick connect (the match, or the typed address)
        Ctrl+Enter             Open the selected server's web page
        Ctrl/Shift+click       Select several servers
        Ctrl+Alt+R             From ANY program: bring up RDP Launcher, ready for quick
                               connect (the hotkey can be changed or turned off in Settings)
        F2 with several        Bulk edit the selected servers
        Drag a column header   Move that column
        Right-click a header   Show / hide columns, or reset them
        Right-click            Menu with every action for that server
        Ctrl+F                 Search
        Ctrl+D                 Add / remove the selected server(s) as favorites
        Ctrl+R                 Reload the server list now (it also reloads by itself)
        Ctrl+N                 Add server
        F2                     Edit selected server
        Delete                 Remove selected server(s)
        F5                     Check online status (servers shown)
        Esc                    Clear the search box or text filter you are typing in

    ---------------------------------------------------------------------------------------
    HOW THE SCRIPT IS ORGANISED (read this first if you need to change something)
    ---------------------------------------------------------------------------------------
    The file runs top to bottom in this order:

      1. Start-up checks     Catch start-up errors (trap), make sure we are on an STA thread
                             (WPF requirement), load the WPF assemblies and hide the console.
      2. Paths, logging      Where files live (fixed $AppDir, plus the movable server list
         and state           and log; the log folder choice is read early here), the logging
                             functions (Write-Log, Format-ErrorDetail) and the first log
                             lines of the session,
                             the in-memory list of servers, and the fixed entries for the
                             Group/Type filter drop-downs.
      3. Data helpers        Functions that create server objects, work out ports and web
                             links (Get-Port, Get-WebPort, Get-WebUrl), read/write the server
                             list file (Read-ServerFile, Write-ServerFile, Import-Servers), the
                             personal history (Import-History, Set-LastConnected), personal
                             data (Import-PersonalData, Switch-Favorite), backups
                             (Save-DailyBackup, Restore-ServerBackup), the connection record
                             (Write-ConnectionRecord), read-only mode (Update-ReadOnlyState),
                             settings, saved-password clean-up (Clear-SavedRdpPasswords), test
                             whether a server is reachable, and find duplicate servers
                             (Find-DuplicateServers and its helpers).
      4. XAML (UI markup)    The look and layout of the windows, written in XAML (the same
                             markup language Visual Studio uses for WPF apps). There is a
                             shared style block (buttons, text boxes, drop-downs, scroll bars),
                             the main window, the add/edit dialog, the Settings window, the
                             Active Directory import window, the Certificates window, the
                             Shadow window and the bulk edit window.
      5. Dialog logic        Show-ServerDialog: opens the add/edit window and validates input;
                             Update-DialogWeb / Split-PastedUrl handle its web page section.
                             Show-SettingsWindow / Save-SettingsWindow: the Settings window.
      6. Main window logic   Invoke-Safely (catches and logs errors in nearly every event handler,
                             and marks the app busy so refresh waits), safe saving and refresh
                             (Update-ServerFile, Enter/Exit-ServerFileLock, Set-ServerList,
                             Sync-ServerList),
                             then the functions behind each button: searching, filtering and
                             sorting the list (Update-Grid, Set-GridSort and helpers),
                             connecting (Connect-Selected / Connect-Server for RDP,
                             Invoke-QuickConnect, Find-Putty + Connect-Ssh for SSH with the
                             session-log and jump-host helpers, Open-WebPage for web pages),
                             the folder helpers used by Settings (Get-ConfiguredFolder,
                             Move-ServerList, Set-LogFolderInUse, Test-FolderWritable),
                             WinSCP and the Windows tools of the right-click menu,
                             adding/editing/removing servers, the background status check
                             (Start-StatusCheck), SSH transcript housekeeping, the update
                             check, imports (CSV, .rdg, Active Directory - all through
                             Add-ImportedServers), CSV export, the window layout, background
                             work (Start-BackgroundWork), certificate checks and the
                             Certificates window (Start-CertCheck, Show-CertReport), Server
                             info (Get-ServerInfo), Shadow (Show-ShadowWindow), bulk edit
                             (Edit-ServersBulk), the Groups view (Set-GroupExpansion), the
                             tray icon and global hotkey (Set-TrayIcon, Set-GlobalHotkey)
                             and the column menu (Update-ColumnMenu).
      7. Event wiring        Connects buttons, keys and clicks to the functions above, nearly
                             all through Invoke-Safely; the timers (automatic refresh,
                             saved-password clean-up, status checks, background work,
                             certificate checks); and a safety net for WPF's own errors.
      8. Start-up            Loads saved data into the window, starts the tray icon, hotkey
                             and timers, shows the window and runs it (Dispatcher.Run)
                             until it is closed.

    ---------------------------------------------------------------------------------------
    DESIGN DECISIONS (why things are done the way they are)
    ---------------------------------------------------------------------------------------
    * No passwords, ever.
        The script never asks for, stores or passes a password. For Windows servers, mstsc
        is started with /prompt so it ALWAYS shows the Windows sign-in prompt, even where
        Group Policy would otherwise sign in silently with the current account (single
        sign-on).
        Windows' own sign-in prompt has a "Remember me" box that the script cannot remove
        without Group Policy (deliberately not touched). So instead the launcher deletes
        EVERY saved Remote Desktop password (all TERMSRV/... entries in Credential Manager)
        at start-up, right before every Remote Desktop connection, once a minute while it
        is open, and when it closes (Clear-SavedRdpPasswords). A ticked "Remember me" is
        therefore undone within a minute while the launcher is open, or at the next start.
        Passwords saved for an RD Gateway used in the list are removed the same way.
        This covers the Windows account the launcher runs as (the same account Remote
        Desktop uses when started from it). Other kinds of saved credentials are never
        touched. PuTTY cannot save passwords at all; browsers may offer to save web logins,
        which the script cannot control. For Linux servers, PuTTY and WinSCP ask for the
        password themselves (see "Linux servers open in PuTTY" below). The Windows tools
        (TOOLS buttons and right-click menu) ask for an account and password every time,
        as described below, and keep nothing. Imports never read passwords (RDCMan saved credentials are
        ignored). personal.json and settings.json hold usernames and file paths only.
        Windows tools with another account (Settings "Ask for an account and password when
        opening Windows tools", on by default): Computer Management, Services and Event
        Viewer start through Windows' "runas /netonly", and the C$ share through
        "net use ... /persistent:no"; in both cases WINDOWS asks for the password and this
        app never sees it (/savecred is never used). The PowerShell session asks inside
        its own window. Server info, Shadow, server certificate stores and the CA view ask
        with the standard Windows credential box; the answer is held in memory for that one
        action and dropped - never logged, never written to a file.

    * No .rdp files.
        An earlier version wrote a temporary .rdp file and opened it. Our Group Policy
        ("Allow .rdp files from unknown publishers" = Disabled) blocks unsigned .rdp files
        with the message "Your administrator has set policy that prevents the launching of
        this RDP file". Starting mstsc.exe with command-line switches (/v, /admin, /f, /w,
        /h, /multimon, /g, /prompt) is treated like opening Remote Desktop by hand, which the policy
        allows. The trade-off: settings such as clipboard/drive redirection come from the
        user's own Default.rdp (set them in mstsc > Show Options > Save).

    * Username pre-fill through the registry.
        Because there is no .rdp file to carry the username, the script writes it to
        HKCU\Software\Microsoft\Terminal Server Client\Servers\<server>\UsernameHint.
        This is the exact value mstsc itself uses to remember "last username used for this
        server". It only ever contains the username.

    * Per-user data.
        settings.json (and so the folder choices), history.json and personal.json are
        stored under %APPDATA%, and the username pre-fill under HKCU, of whoever runs the
        script. If the script is started
        with "Run as administrator" using a separate admin account, the settings, usernames
        and (unless a shared folder is chosen in Settings) the server list belong to that
        admin account's profile.

    * Linux servers open in PuTTY.
        Each server has a main Type: RDP (Windows), SSH (Linux) or WEB (Web only, see "One
        entry, several ways in" below). For SSH servers the script
        runs:  putty.exe -ssh [user@]<server> -P <port> [-i <key file>]
        PuTTY asks for the password itself (or uses a key: the server's key file, or one
        loaded in Pageant). The script never passes -pw, so no password is ever on a
        command line or saved anywhere.
        A separate "SSH username" is kept because Linux logins (e.g. "mray" or "root")
        are usually not the same as the Windows DOMAIN\user login. A server can also have
        its own username (Add/Edit dialog), which wins over the default.
        Jump host (bastion): PuTTY is told to connect through plink.exe on the jump host
        (-proxycmd, see Get-JumpProxyCommand). Because plink runs without a window, the
        jump host login must use an SSH key (Pageant or the key file) and its host key
        must already be accepted (connect to it once with PuTTY). WinSCP uses the same
        username, key file and jump host (its own tunnel settings).
        PuTTY is found automatically (saved path, PATH, Program Files, or next to this
        script). If it cannot be found the user is asked to browse to putty.exe once and
        the location is remembered in settings.json.

    * SSH session logs (transcripts).
        For config backups and a record of what was done, PuTTY is started with
        -sessionlog "<file>" -logappend, so everything shown in the PuTTY window is also
        written to a file. File name: <host>_<yyyy-MM-dd>_SSH.log, where <host> is the DNS
        name (or the IP if there is none). One file per server per day: later sessions the
        same day are appended, each starting with PuTTY's own date/time header line, so
        PuTTY never has to ask whether to overwrite. Default folder: "RDP Launcher SSH Logs"
        in Documents (which follows folder redirection, so it is backed up with Documents);
        it can be changed with "Change folder..." in the SSH options or in Settings. On by default; the check box in the SSH
        options turns it off for all SSH servers.
        Passwords typed at login or sudo prompts are not shown on screen, so they are not
        recorded. Anything that IS shown is recorded, so treat these logs as sensitive.
        If the folder is not available (e.g. a share is offline), the user is asked whether
        to connect without a log rather than silently losing the transcript.
        Note: these PuTTY transcripts are separate from RDPLauncher.log, which only records
        that a connection was made and to which log file.
        Housekeeping (Settings): transcripts older than a set number of days (default 90,
        0 = keep forever) are deleted at start-up, and when PuTTY closes a plain-text copy
        (.txt) without the terminal's colour/cursor codes is saved next to the .log (on by
        default). The .log itself is never changed.

    * Search and filters work together.
        The search box (in the toolbar, next to Check status) looks in the name, DNS name,
        IP, group, notes and web path. The filter bar above the list narrows by one field at a time:
        Name, DNS name and IP are "contains" text filters (so "10.0.1." shows a subnet);
        Group and Type are drop-downs because they have a small, fixed set of values.
        A server is shown only if it passes the search AND every filter. "Clear" resets
        them all. Filters are not saved; the app always opens showing every server.
        The Group drop-down also has "* Favorites" and "Recent (last 7 days)" (servers
        you connected to in the last week). Favorites always stay at the top of the list.
        Clicking a column header sorts by it (A-Z, then Z-A, then back to the default
        order); unlike the filters, the sort is remembered.
        Check status only tests the servers currently shown, so filtering first lets you
        check one group or just the Linux servers.

    * Layout.
        Everyday actions (Add, Edit, Remove, search, Refresh, Check status) are in the toolbar above
        the list. Rarely used buttons (Settings, Open log folder, Import..., Export CSV) are
        in the top-right of the header.
        Every list column, including NOTES, has a fixed width, so a horizontal scroll bar
        appears along the bottom of the list when the columns do not all fit, instead of
        every column being squeezed. On a wide/maximised window everything fits and the bar
        is hidden because there is nothing to scroll. Columns can be resized by dragging
        their header edges, moved by dragging a header, and shown or hidden by
        right-clicking any header (the status dot, star and NAME stay first; NAME is always
        shown). The widths, order, hidden columns, the window's position and size and the
        sort are saved when the app closes (Save-WindowLayout). (In 1.6 NOTES stretched to fill all spare space; that made it
        take up half the list and meant the list never needed to scroll, so it was changed.)

    * Resolve tries hard without reverse DNS records (but cannot always succeed).
        Looking up a name from an IP normally needs a reverse (PTR) record, which many
        networks do not have, so it failed with "No such host is known". Resolve-NameFromIp tries reverse DNS, then runs "ping -a" itself and reads
        the name from ping's output, then tries NetBIOS (nbtstat -A), and finally expands
        a short name to the full DNS name. Using ping directly means the script gets the
        same answer the user sees from ping on that PC, whichever of Windows' fallback
        methods (NetBIOS, LLMNR, DNS cache) produced it. Those fallbacks vary between PCs.
        LIMITATION: if the IP has no reverse DNS record AND the server does not answer
        NetBIOS/LLMNR (so "ping -a <ip>" shows no name either), there is no way to find the
        name from the IP. On our network that is the case for servers that are only in the
        forward lookup zone. Type the DNS name instead; Resolve then fills in the IP.

    * Logging and troubleshooting.
        RDPLauncher.log (by default in %APPDATA%\RDPLauncher, or the folder chosen in
        Settings; opened with the "Open log folder" button)
        records, one line each with date and time:
          INFO   session start (version, user, PC, PowerShell version) and close;
                 each save of the server list (what changed) and each reload after
                 someone else changed it;
                 saved Remote Desktop passwords that were removed (server names only);
                 connections (server, address, RDP/SSH, admin session, gateway or jump
                 host, username), the SSH transcript file used, web pages and WinSCP
                 opened, Windows tools started, port tests;
                 add/edit/remove; imports (CSV, .rdg, Active Directory, with skipped
                 entries) and CSV export; manual status-check summaries (with the offline
                 servers) and servers that went offline or came back during automatic
                 checks; certificate check summaries; Server info requests; shadow
                 sessions (server, session, user, view or control); Windows tools (with the
                 account name used - never a password); server certificate store and CA
                 reads; DNS checks and DNS fixes; Services and Event log windows opened,
                 every service start / stop / restart and its result, event log reads;
                 management controller pages and SSH; health checks (summary); device
                 discovery (source, ranges, results, imports, controllers attached);
                 restores; old SSH
                 transcripts deleted; settings saved; updates; where PuTTY / WinSCP were
                 found; read-only mode.
          WARN   things that failed but did not stop the app: clearing the saved Windows
                 password, pre-filling the username, reading settings.json, hiding the
                 console, PuTTY not found, the SSH transcript folder not being available,
                 a saved Remote Desktop password that could not be removed, a jump host or
                 key file that cannot be used, backups or transcript copies that failed,
                 expired or soon-expiring certificates, Server info that could not be read.
                 Also every duplicate-server warning and edit conflict (with the user's
                 choice), and stale lock files that had to be removed.
          ERROR  anything the user was shown an error for, plus any unexpected error in a
                 button/key action (caught by Invoke-Safely) or inside WPF itself, always
                 with the script line where it happened.
          DEBUG  only with -DebugLog: exact mstsc/PuTTY/WinSCP command lines, cmdkey results,
                 username pre-fill, each Resolve step, each server's status-check result,
                 settings loaded, saves, copied text, pasted links that were split, and
                 CSV rows skipped or flagged as duplicates.
        Passwords are never logged (the script never has one). Usernames, server names and
        addresses are logged, because they are what is needed to troubleshoot.
        Separate from this personal log, connections.log next to the server list is a
        shared record of connections (see "Sharing one server list").
        When the log passes 1 MB it is renamed to RDPLauncher.log.1 (replacing the older
        one) and a new log starts, so at most about 2 MB is kept.
        error.log is separate and only used by the start-up error catcher (trap), because
        it must work even before the logging functions exist.

    * One entry, several ways in (web pages).
        A server's Type is its MAIN connection (Windows/RDP, Linux/SSH, or Web only) and is
        what Connect, double-click and Enter do. Separately, an RDP or SSH server can also
        have a web page, so an ESXi host is ONE entry: Enter opens PuTTY, Ctrl+Enter opens
        its web client, and the list shows "SSH WEB". This avoids keeping two entries (and
        two IPs/names to update) for the same machine.
        The link is not stored as text; it is built from protocol + DNS name or IP + port +
        path (Get-WebUrl), so it follows the "Connect using" choice and any change to the
        server's address. A complete link can be pasted into the PATH box (or a CSV URL
        column) and is split into those parts automatically.
        Opening uses the default browser (Start-Process with the link), so the browser's own
        saved logins, bookmarks and certificate trust are used. The script never sees the
        web page's password. Devices with self-signed certificates (ESXi, iDRAC, iLO) will
        show the browser's certificate warning until that certificate is trusted on the PC.

    * Duplicate protection warns, it does not block.
        When a server is saved (add or edit), Find-DuplicateServers compares its name, DNS
        name and IP address with every other server. Names ignore upper/lower case; a short
        DNS name and the full name that starts with it ("server01" and
        "server01.contoso.local") count as the same; IPs are compared as real addresses.
        If anything matches, a warning lists the matching servers and why. "No" (the
        default, so pressing Enter is safe) goes back to the dialog; "Yes" saves anyway.
        It is a warning rather than a hard block because a few duplicates are legitimate,
        for example two web pages on the same IP with different ports.
        When editing, only fields that were changed are checked, so a duplicate that was
        knowingly saved does not warn again every time its notes are edited.
        Every import (CSV, .rdg, Active Directory) checks each entry against the existing
        list and the entries before it, then asks once: import them anyway, skip them, or
        cancel the import (Add-ImportedServers).
        Warnings and the choice made are written to the log.

    * Choosing where files are kept (Settings window).
        The server list, the application log and the SSH transcripts can each be moved to
        any folder, including a network share (\\server\share\...). %USERNAME% and other
        environment variables are expanded, e.g. \\server\logs\%USERNAME%.
        Before anything changes, each folder is created if needed and tested by writing a
        small temporary file (Test-FolderWritable), so typos and missing permissions are
        caught. Moving the server list saves the current list in the new folder; if a list
        already exists there (e.g. a team list) the user chooses to switch to it or replace
        it (a .bak copy is kept). Old files are never deleted.
        One server list can be shared by several people: see "Sharing one server list".
        settings.json cannot move: it is where the folder choices are stored, so the app
        must find it first; it also keeps usernames personal when the server list is shared.
        If a chosen folder is unavailable at start-up (share offline), the default folder is
        used for that session, the user is told, and the setting is kept for next time.

    * Sharing one server list (several people, one servers.json on a share).
        Each copy of the app keeps the list in memory. Simply writing that copy back to the
        file would wipe out anything other people changed since it was loaded, so:
        1. "Last connected" is personal. It is stored in each user's own history.json
           ($AppDir), not in servers.json, so CONNECTING NEVER WRITES THE SHARED FILE.
           That also means people with read-only access to the share can connect normally.
        2. Every change is applied to the latest file, one change at a time
           (Update-ServerFile): take a lock file (servers.json.lock) so only one person
           saves at a time, re-read servers.json, make just that one change (add / edit /
           remove / import, finding servers by their permanent Id), write it via a
           temporary file (servers.json.tmp, so readers never see a half-written file),
           release the lock, show the result. Two people adding servers at the same time
           both keep their servers.
        3. Editing the same server: if someone else changed (or removed) that server while
           it was open in the Edit dialog, the user is shown that and decides whether to
           save their version anyway or keep the other one. Nothing is overwritten silently.
        4. Automatic refresh: every 10 seconds the app checks whether servers.json changed
           (last-modified time and size only - very cheap) and reloads it if so, keeping
           the selection, search, filters and status dots. It waits while the user is in
           the middle of something (a dialog or question is open). Refresh / Ctrl+R reloads
           immediately.
        Server Ids: each server has a permanent Id (a GUID) saved in servers.json. Lists
        from before 1.18 are given Ids automatically the first time they are loaded by
        someone with write access.
        Permissions: give the people who maintain the list Modify on the shared folder;
        people who only connect need Read. Without write access the app runs in READ-ONLY
        mode (Update-ReadOnlyState): a READ-ONLY tag is shown and Add / Edit / Remove /
        Import are greyed out, while connecting works normally.
        Personal vs shared: everything that belongs to one person - "last connected",
        favorites, your own username and SSH key file per server - lives in that person's
        %APPDATA% (history.json, personal.json), keyed by the server's Id. Only the server
        details everyone needs (names, addresses, type, ports, web page, admin flag, RD
        Gateway, jump host, notes) are in the shared servers.json.
        Backups: before the first change of each day, the list as it was is copied to the
        Backups folder next to it (Save-DailyBackup); the number of days kept is set in
        Settings (default 30). Settings > Restore a backup... puts one back (the current
        list is copied first, so a restore can be undone too).
        Connection record: each connection adds a line to connections.log next to the
        list - date, Windows user, PC, type, server, address (never a password) - so a team
        can see who connected to what. It can be turned off in Settings; people with
        read-only access cannot write it.

    * Status checks run in the background.
        Each check is a TCP connection to the server's main port with a 1.5 second limit
        (then its other address is tried). Up to 32 run at once, started without waiting
        (TcpClient.BeginConnect) and collected by a 200 ms timer, so the window never
        freezes even with hundreds of servers (Start-StatusCheck). F5 / Check status
        checks the servers shown; the automatic check (default every 5 minutes, and once
        at start-up; Settings, 0 = off) checks all of them quietly.

    * Slow work runs in the background.
        Anything that waits on a server for more than a moment - certificate checks, Server
        info, listing sessions for Shadow - runs in background PowerShell runspaces
        (Start-BackgroundWork, up to 16 at once), so the window never freezes. That work
        cannot touch the window; it returns plain data, and a timer hands the result back
        to the window's thread. (The status check uses its own non-blocking connections,
        see "Status checks run in the background".)

    * Certificate expiry.
        For each server, the certificate on its https web page port and on every port in
        "Check certificates on ports" (Add/Edit, e.g. 636 for LDAPS, 3269, 8443) is read
        with a TLS handshake - the same first step a browser takes. The certificate is
        read, not trusted, so self-signed and already-expired certificates are reported
        too; nothing else is sent. The DNS name is sent as the requested name (SNI), so
        servers hosting several sites return the right certificate.
        When: at start-up, every 6 hours (Settings, "Check certificates automatically
        every ... hours"), straight after a server is added or edited, and with "Check
        now" in the Certificates window.
        Shown: the CERT column (soonest expiry per server: red = expired or 7 days or
        less, amber = within the warning days, default 30, green = fine, grey = could not
        be read; hover for each port), the side panel, the "Certificate expiring soon"
        Type filter, and the Certificates window (all certificates, soonest first, with
        subject, issuer, alternative names and problems; Export CSV). Each check logs a
        summary, and expired or soon-expiring certificates are logged as WARN.
        Results are kept only while the app runs (they are re-checked at start-up).

    * Server info and Shadow (Windows servers).
        Server info reads Win32_OperatingSystem, Win32_ComputerSystem, Win32_Processor and
        Win32_LogicalDisk over CIM with the account you enter (or your Windows account if
        "Ask for an account" is off): PowerShell remoting (WinRM) first, then classic WMI
        (DCOM). It only reads; the account must be an administrator on the server.
        Shadow lists the sessions with quser (on the server through PowerShell remoting
        with the account you enter, or "quser /server:<server>" with your own) and starts
        mstsc /v:<server> /shadow:<id> /prompt [/control] [/noConsentPrompt]. /prompt
        asks for your password as for every connection, and saved passwords are cleared
        first. Whether the user is asked, and whether control is allowed, is decided by
        Group Policy ("Set rules for remote control of Remote Desktop Services user
        sessions"); the server needs the "Remote Desktop - Shadow" firewall rule.
        Every shadow is logged and recorded in connections.log (type SHADOW).

    * Bulk edit changes only what you tick.
        With several servers selected, Edit opens one window where each field has a
        "change this" box. Only ticked fields are changed, on the LATEST copy of the list in
        one safe save, so anything else - including other people's changes - is kept.
        Type rules are the same as for a single edit (admin and RD Gateway only on Windows
        servers, jump host only on Linux; changing the type clears options that no longer
        apply). Favorite and "your username" are personal and go to personal.json.

    * Groups view.
        The list can be shown grouped by Group with collapsible headings (WPF grouping on
        the list's view: GroupDescriptions by GroupLabel). The search, filters and column
        sort still apply, inside each group. It is off by default; the switch and the
        collapsed groups are remembered. Group headings are created by WPF, so after each
        rebuild Set-GroupExpansion finds them and collapses the remembered ones.

    * Tray icon and global hotkey.
        The tray icon (Windows Forms NotifyIcon - WPF has none) opens the window, and its
        menu connects to favorites and recent servers directly. Minimizing hides the window
        to the tray (Settings). The global hotkey uses Windows' RegisterHotKey through a
        tiny C# helper compiled at start-up (Initialize-HotKeyType), because PowerShell
        cannot receive the window message Windows sends. If another program already owns
        the key combination, the app says so and runs without a hotkey.
        To be able to hide the window, the app runs it with Show() and Dispatcher.Run()
        rather than ShowDialog() (a ShowDialog window cannot be hidden without ending it).

    * Certificates beyond the ports.
        "Server certs" (TOOLS / right-click) and "Read server stores..." (Certificates
        window) read the certificates installed in a Windows server's Personal, Remote
        Desktop and Web Hosting stores through PowerShell remoting (Read-ServerCertStores).
        "Read CA..." finds the enterprise CAs in Active Directory and reads, with certutil,
        the issued certificates expiring within 60 days (Settings), flagging ones that have
        a newer certificate with the same name and template as renewed
        (Read-CaCertificates). All three sources share the Certificates window, its filters
        (source, search, hide renewed) and its CSV export. Store and CA results are kept for
        the session; the CERT column in the server list still shows the port checks.

    * Services and Event log without opening firewall holes.
        The classic MMC tools (Computer Management, Services console, Event Viewer) reach
        the server over RPC and need extra inbound firewall rules on every server. The
        Services and Event log windows use PowerShell remoting (WinRM) instead - the same
        channel as Server info and the certificate stores - so nothing extra has to be
        opened. The classic tools are hidden unless Settings "Also show the classic MMC
        tools" is on. Both windows ask for an account once when they open, keep it in
        memory only until they close, and log every service start/stop/restart.

    * Management controllers.
        A physical server's iDRAC / iLO / XClarity / IPMI address is stored with the server
        (MgmtType, MgmtAddress, MgmtPort - shared) rather than as a separate entry, so the
        server and its out-of-band controller stay together. The status check also tries
        the controller's web port (MGMT column), the certificate check includes its web
        page, and "Open iDRAC" / "SSH to iDRAC" reach it even when the OS is down. The
        controller's own login is used; nothing is saved.

    * Health overview.
        One background read per Windows server over PowerShell remoting (Invoke-Command,
        same channel as Services and Event log): OS and last boot, pending reboot (CBS,
        Windows Update, pending file renames, computer rename), disks, Automatic services
        not running, newest update (Get-HotFix). Get-HealthVerdict applies the thresholds
        from Settings (disk %, uptime days, update age, services to ignore - many Windows
        services are Automatic but stop by design). Results are kept for the session and
        shown in the Health window and the side panel. Nothing is changed on the servers.

    * Discover devices.
        Four sources feed one review list: a network scan (TCP connects to 10 common ports,
        optional ping, reverse DNS, and one "GET /" on a web port to read the certificate,
        page title and Server header - how appliances identify themselves), a DNS zone and
        DHCP (read on those servers over PowerShell remoting with their own modules), and
        vCenter's REST API (VM names, guest host names, IPs and OS family from VMware
        Tools). Types are guessed (Get-DeviceGuess) and can be changed; devices already in
        the list are marked; controllers named after a server (server01-idrac) are attached
        to it as its management controller. Import goes through Add-ImportedServers.
        A network scan is visible to security tools (it looks like a port scan); the app
        asks for confirmation first and only scans the ranges you type (at most 4,096
        addresses). The vCenter password is held in memory only for the read; a small
        compiled helper (Initialize-HttpHelper) accepts vCenter's own certificate for those
        requests only, when that option is ticked.

    * DNS check.
        Asks DNS only (Resolve-DnsName -DnsOnly) for each server's name and the reverse
        (PTR) record of its IP, and reports: name not found, saved IP not in DNS, no IP
        saved, no reverse record (why Resolve by IP fails), reverse record pointing
        elsewhere. "Use DNS for selected" saves DNS's answer as the IP (or the reverse name
        as the DNS name) in one safe save. DNS itself is never changed.

    * Imports.
        CSV, Remote Desktop Connection Manager (.rdg) and Active Directory imports all end
        in the same place (Add-ImportedServers): duplicate check, one question, one safe
        save. The AD import only reads computer accounts with your own Windows account; it
        changes nothing in AD and imports no IP addresses (use Resolve later if needed).

    * Updates and code signing.
        If Settings > "Update from" points at a master copy of the script (e.g. on the team
        share), each start compares its $AppVersion with this copy and offers to update:
        the running file is copied to .bak, replaced by the master copy, and the app
        restarts. Raise $AppVersion in the master copy for every change you publish.
        Code signing (optional, if your PCs must only run signed scripts): sign the master
        copy with your company's code-signing certificate, for example
            $cert = Get-ChildItem Cert:\CurrentUser\My -CodeSigningCert | Select-Object -First 1
            Set-AuthenticodeSignature -FilePath .\RDP-Launcher.ps1 -Certificate $cert -TimestampServer http://timestamp.digicert.com
        Any later edit to the file breaks the signature, so sign again after every change.
        The self-update copies the file unchanged, so the signature is kept.

    * Mapped drives and elevation.
        An elevated (Run as administrator) PowerShell session does not see the normal
        user's mapped drive letters. Launch the script by its full UNC path
        (\\server\share\...\RDP-Launcher.ps1) rather than a drive letter when elevated.

    ---------------------------------------------------------------------------------------
    VERSION HISTORY
    ---------------------------------------------------------------------------------------
      1.0  Initial version: server list, DNS/IP toggle, saved username, status check, CSV.
      1.1  Added per-server admin session (/admin) option and MODE column.
      1.2  Removed the "Always ask for my password" checkbox; clearing cached credentials
           is now always on.
      1.3  Switched from temporary .rdp files to mstsc command-line switches to work with
           the Group Policy that blocks unsigned .rdp files. Username is pre-filled via
           the UsernameHint registry value instead.
      1.4  Added detailed comments throughout.
      1.5  Added Linux (SSH) servers that open in PuTTY, a TYPE column with RDP/SSH badges
           (replaces the MODE column), an optional custom port per server, and a separate
           SSH username. Status check now tests each server's own port.
      1.6  Added a filter bar (Name, DNS name, IP text filters; Group and Type drop-downs;
           Clear button). Moved the search box next to Check status and Import/Export CSV
           to the header. Added a NOTES column (one-line preview, full text on hover),
           fixed column widths with a horizontal scroll bar, a frozen NAME column, and
           dark-themed drop-downs and scroll bars. Esc now clears any text filter.
      1.7  NOTES column changed from stretching to a fixed 260 px width, so it no longer takes
           over the list and the horizontal scroll bar appears whenever the columns do not
           fit. Scroll bars made slightly thicker (12 px) so they are easier to see and grab.
      1.8  Added a start-up error catcher (trap): if the app fails while starting, the error
           is shown in a message box and written to %APPDATA%\RDPLauncher\error.log, instead
           of the app silently not opening when launched from the hidden desktop shortcut.
           Fixed the missing end marker of this comment block (accidentally deleted in
           1.7), which made PowerShell treat the whole file as a comment so nothing ran.
           (See NOTE FOR EDITORS near the top of this block.)
      1.9  Fixed typed text being cut off in the Name / DNS name / IP filter boxes. They had
           a fixed 32 px height that was too small for the text once the box padding was
           added; they now size themselves like the search box, and the Group/Type
           drop-downs and Clear button stretch to the same height.
      1.10 Resolve (IP -> name) now falls back to NetBIOS when there is no reverse DNS
           record, like "ping -a", then looks up the full DNS name. Clearer messages for
           failed lookups, a grey note explaining how a name was found, and "Looking up..."
           while it works. No changes needed on the DNS servers.
      1.11 The NetBIOS-only fallback in 1.10 still failed on some PCs where "ping -a" works.
           Resolve now runs "ping -a" itself and reads the name from its output before
           trying NetBIOS. The error message lists which methods were tried.
      1.12 Added logging: RDPLauncher.log with INFO/WARN/ERROR lines and 1 MB rotation, a
           -DebugLog switch for DEBUG detail, an "Open log folder" button, WARN lines for
           steps that used to fail silently, and Invoke-Safely around every event handler
           so unexpected errors are logged and shown instead of lost. CSV export now
           reports failures (for example when the file is open in Excel), and Check status
           always re-enables its button even if something fails part-way.
      1.13 Added web pages. Any server can have a web page (https/http, port, path) in
           addition to RDP or SSH, and a new "Web only" type opens straight in the browser.
           Purple WEB badge, "Web only" and "Has a web page" type filters, a WEB PAGE section
           in the side panel (clickable link, Open web page, Copy link), Ctrl+Enter, live
           link preview and paste-a-whole-link in the dialog, URL/web columns in CSV import
           and export, and a right-click menu on every server (connect, open web page, copy
           web link / DNS name / IP, edit, remove). Web visits are logged like connections.
      1.14 Added duplicate protection. Saving a server warns if another server has the same
           name, DNS name (including short name vs full name) or IP address, with the option
           to go back or save anyway. CSV import checks rows against the list and each other
           and asks once whether to import, skip or cancel the duplicates. Both are logged.
      1.15 Notes and comments audit: fixed outdated or unclear comments throughout. Also: if
           servers.json cannot be read, a copy is now saved as
           servers.json.unreadable-<date-time> before starting with an empty list, so the
           next save cannot wipe out the original.
      1.16 Added SSH session logs: PuTTY saves a transcript of each SSH session to
           <host>_<yyyy-MM-dd>_SSH.log (one file per server per day, later sessions appended)
           in "RDP Launcher SSH Logs" in Documents or a chosen folder. SESSION LOG section in
           the SSH options with an on/off check box, "Change folder..." and "Open folder".
           If the folder is unavailable, asks before connecting without a log.
      1.17 Added a Settings window (header button) to choose where the server list, the
           application log and the SSH session logs are kept, with Browse / Default / Open
           per folder, %USERNAME%-style variables, a write test before saving, safe moving
           of the server list (switch to or replace an existing list, with a backup), the
           log continuing in the new folder, and a fallback to the default folder for the
           session if a chosen folder is unavailable at start-up.
      1.18 Safe shared server lists: automatic refresh every 10 seconds when servers.json
           changes (plus Refresh button and Ctrl+R); "Last connected" moved to a personal
           history.json so connecting never writes servers.json; every add / edit / remove /
           import is applied to the latest file under a lock file and written via a
           temporary file; edit conflicts and servers removed by someone else are detected
           and the user decides; each server has a permanent Id.
      1.19 Remote Desktop is now started with /prompt, so Windows always asks for the
           password. Before, a host could connect without asking when Windows signed in
           automatically with the account running the app (single sign-on via Group Policy)
           or with a saved credential stored under a different name than the one cleared.
      1.20 Saved Remote Desktop passwords are now removed for ALL servers (every TERMSRV/
           entry in Credential Manager), not only the one being connected to: at start-up,
           before every Remote Desktop connection, once a minute and when closing. Removals
           are logged (server names only) and shown in the status bar. No Group Policy or
           setting is involved.
      2.0  Large feature release:
           - Favorites (star column, Ctrl+D, pinned to the top), "* Favorites" and "Recent
             (last 7 days)" group filters; multi-select connect and remove; quick connect
             from the search box (Enter), including addresses not in the list.
           - Per-server options: your own username and SSH key file (personal, in
             personal.json), RD Gateway (/g:), SSH jump host via plink; WinSCP (SFTP).
           - Right-click Windows tools (C$ share, Computer Management, Services, Event
             Viewer, PowerShell remote session), ping -t and Test a port.
           - Background status check with automatic interval and "Last checked" time.
           - Read-only mode, daily backups with Restore, shared connection record
             (connections.log), Import... menu with RDCMan .rdg and Active Directory.
           - SSH transcript retention and plain-text .txt copies.
           - Window position/size, column widths and sort remembered.
           - Settings window: backups, connection record, transcript days and copies, status
             check interval, update source; now scrolls on small screens. The Add/Edit
             dialog also scrolls and shows only the options for the chosen type.
           - Optional self-update from a master copy; code-signing notes.
           - Saved RD Gateway passwords are removed with the Remote Desktop ones.
      2.0.1 Fixed two errors in 2.0:
           - "Save settings" failed with "The type System.Windows.ResourceDictionary is not
             supported for serialization". Cause: the start-up code used a variable named
             $set, which PowerShell treats as the same variable as $Set (the Settings
             window's data, because names ignore upper/lower case), so opening Settings put
             the window itself into the settings. Renamed to $startSettings, and
             Save-Settings now only ever writes plain values.
           - "Status check: Argument types do not match": the status check was changed to
             plain hashtables and simple "x = x + 1" counters. That was not the real cause;
             see 2.0.2.
      2.0.2 The status check and the SSH transcript copies still failed with "Argument types
           do not match" (the log showed it). The real cause: Windows PowerShell 5.1 fails
           when @(...) is put around one of this script's List objects ($state.Servers,
           $state.PuttySessions and the status check's list of attempts). Those places now
           use the list's own .ToArray(). Every other @(...) in the script is around normal
           arrays or other collections, which work. Error lines in the log now also show the
           .NET method where an error happened, to make problems like this easier to find.
      2.1  Added a TOOLS section to the right-hand panel with buttons for the right-click
           tools (Favorite, C$ share, Computer Management, Services, Event Viewer,
           PowerShell, WinSCP, Ping -t, Test port). Only the buttons for the selected
           server's type are shown. The right-click menu keeps the same entries.
           Search box: typed text now starts at the left edge of the box. The magnifying
           glass moved out of the box to its left; before, a 30 px left padding made the
           text start part-way across.
           Spelling changed to "favorite" throughout (US English). The star column is wider
           so the star is no longer squashed, and its header shows a star with a tooltip.
           Favorites saved by 2.0 to 2.1 (under the old spelling) are still read.
      2.2  Certificate expiry tracking: "Check certificates on ports" per server, background
           certificate checks (start-up, every 6 hours, after add/edit, Check now), a CERT
           column, a "Certificate expiring soon" filter, a Certificates window with CSV
           export, warning days and check interval in Settings, CertPorts in CSV import and
           export. Server info (uptime, OS, memory, CPU, disks) in the side panel. Shadow a
           session (view or control) with a session picker. Both are TOOLS buttons and
           right-click entries for Windows servers. New shared background-work helper so
           slow work never freezes the window. The table styles moved to the shared style
           block so the Certificates window matches the server list.
      2.3  Columns of the server list can be moved by dragging their header and shown or
           hidden from a right-click menu on any header (with "Reset columns"). The status
           dot, star and NAME stay first and NAME cannot be hidden. Column widths, order
           and hidden columns are saved by column name, not position.
      2.4  Bulk edit (several servers selected + Edit/F2): change group, type, port, admin,
           RD Gateway, jump host, certificate ports, notes (add or replace), favorite or
           your username on all of them in one save. Groups view: a "Groups" switch shows
           the list under collapsible group headings, remembered, with Expand all /
           Collapse all on the column menu. Tray icon (open, quick connect, Favorites and
           Recent menus that connect directly, exit) and minimize to tray. Global hotkey
           (default Ctrl+Alt+R) that brings up quick connect from any program. Settings
           for the tray and hotkey. The app now runs its window with Show() and
           Dispatcher.Run() instead of ShowDialog(), so it can hide to the tray.
      2.5  Windows tools ask for an account and password every time (new setting, on by
           default): Computer Management, Services and Event Viewer through runas /netonly,
           the C$ share through net use /persistent:no, PowerShell with Get-Credential, and
           Server info / Shadow / certificate reading with the Windows credential box. No
           password is ever saved. Certificates: "Server certs" reads a server's installed
           certificates; the Certificates window can read every Windows server's stores
           and the AD CS certificate authority (issued certificates expiring soon, renewed
           ones flagged), with Source / search / hide-renewed filters. DNS check window
           with "Use DNS for selected". Per-server display (full screen, all monitors or a
           window size) in Add/Edit and bulk edit, personal to you.
      2.5.1 Certificates window made fast with thousands of certificates: rows are built
           once per data change and filters only filter them; the search waits for a pause
           in typing; bursts of results are batched into one refresh; the table draws only
           the visible rows. Before, every key press and every server's result rebuilt the
           whole list, which made the window unusable after reading all server stores.
      2.6  Services window (list, filter, search; start / stop / restart with confirmation,
           logged) and Event log window (log, level, period, event ID and source filters;
           search; full message; CSV export), both over PowerShell remoting so no RPC
           firewall rules are needed, asking for an account once per window (never saved).
           The TOOLS Services and Event log buttons and menu entries open them. The classic
           MMC tools (Computer Management, Services console, Event Viewer) are now hidden
           unless the new Settings option "Also show the classic MMC tools" is on.
      2.7  Management controllers: optional iDRAC / iLO / XClarity / IPMI type, address and
           port per server (Add/Edit, CSV), an MGMT column coloured by the status check,
           "Open <type>" and "SSH to <type>" tools and right-click entries, the controller's
           certificate in the certificate checks, and a "Has a management controller"
           filter. Health overview window: uptime, pending reboot, low disk space,
           Automatic services not running and last update of every Windows server (or the
           ones shown), OK / Attention / could not read, filters, CSV export, double-click
           to select the server; thresholds and ignored services in Settings; the side
           panel shows each server's health line.
      2.8  Discover devices (Import... menu): network scan of address ranges (TCP ports 22,
           23, 80, 443, 636, 3389, 5985, 8006, 8443, 9100, optional ping, reverse DNS, web
           certificate / title / Server header) with device type recognition; DNS zone,
           DHCP reservations / leases and vCenter VM inventory as quieter sources, with
           optional type detection; review list (already in list, type, detected, found
           in) with "Set type" and group; import of selected devices, attaching iDRAC / iLO
           / XClarity / IPMI controllers to their servers by name. Telnet-only and unknown
           devices are listed but not imported by default.
#>

# [CmdletBinding()] turns this script into an "advanced script" so it supports the common
# parameters (-Verbose, -Debug, etc.). Our own parameters are -ShowConsole and -DebugLog.
[CmdletBinding()]
param(
    # When set, the PowerShell console window stays visible behind the GUI.
    # Useful for troubleshooting because errors are written to the console.
    [switch]$ShowConsole,

    # When set, extra DEBUG lines are written to the log file (RDPLauncher.log): the exact
    # mstsc/PuTTY/WinSCP command lines, each Resolve step, each status-check result and the
    # settings that were loaded. Leave it off for everyday use; turn it on to troubleshoot.
    [switch]$DebugLog
)

# The version shown in the log file. Keep in step with the VERSION HISTORY above.
$AppVersion = '2.8'

# =========================================================================================
# 1. START-UP CHECKS
# =========================================================================================

# -----------------------------------------------------------------------------------------
# Start-up error catcher
# The desktop shortcut starts PowerShell hidden, and this script hides its own console too,
# so an error while the app is starting (for example a problem in the XAML, or an unreadable
# file) would otherwise vanish without a trace and it would look like "nothing happens".
# A "trap" block runs whenever a terminating error is not handled by a try/catch anywhere
# in the script's main code. It:
#   1. builds a message with the error text, the inner error (WPF/XAML errors keep the
#      useful detail there, including the XAML line and position), and the script line,
#   2. appends it with a timestamp to %APPDATA%\RDPLauncher\error.log, and also to the
#      main log (RDPLauncher.log) if the logging function has been set up by then,
#   3. shows it in a message box,
#   4. stops the script (exit 1).
# error.log is kept separate from the main log on purpose: it is written without needing
# any other part of the script, so it works even if the failure happens before logging
# is ready.
# Errors inside button/key handlers are not caught here; Invoke-Safely (section 6) logs
# those.
# A PowerShell syntax error in the file cannot be caught by any code in the file, because
# the script never starts; run it with -ShowConsole from a PowerShell window to see those.
# -----------------------------------------------------------------------------------------
trap {
    $err = $_
    $msg = "RDP Launcher could not start.`n`n$($err.Exception.Message)"
    if ($err.Exception.InnerException) { $msg += "`n`nDetail: $($err.Exception.InnerException.Message)" }
    if ($err.InvocationInfo -and $err.InvocationInfo.ScriptLineNumber) {
        $msg += "`n`nScript line $($err.InvocationInfo.ScriptLineNumber): $($err.InvocationInfo.Line.Trim())"
    }
    try {
        $logDir = Join-Path $env:APPDATA 'RDPLauncher'
        if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir -Force | Out-Null }
        Add-Content -Path (Join-Path $logDir 'error.log') -Value ("[{0}]`r`n{1}`r`n" -f (Get-Date), $msg)
    } catch { }
    # Also write to the main log, but only if Write-Log has already been defined.
    if (Get-Command Write-Log -ErrorAction SilentlyContinue) { Write-Log ERROR ($msg -replace "`n+", ' | ') }
    try {
        Add-Type -AssemblyName PresentationFramework
        [System.Windows.MessageBox]::Show($msg, 'RDP Launcher', 'OK', 'Error') | Out-Null
    } catch {
        Write-Host $msg -ForegroundColor Red
    }
    exit 1
}

# -----------------------------------------------------------------------------------------
# WPF (the UI framework used here) must run on a "single-threaded apartment" (STA) thread.
# Windows PowerShell 5.1 already runs in STA by default, but some hosts (older PowerShell
# Core builds, some editors) use MTA. If we are not in STA, start a fresh copy of the same
# PowerShell executable with -STA, pass the same script and switches, then exit this copy.
# -----------------------------------------------------------------------------------------
if ([System.Threading.Thread]::CurrentThread.ApartmentState -ne 'STA') {
    # Path of the PowerShell executable currently running us (powershell.exe or pwsh.exe),
    # so the relaunch uses the same version the user started.
    $exe = (Get-Process -Id $PID).Path

    # $PSCommandPath is the full path of this script file. It is wrapped in quotes because
    # paths such as "My Documents" contain spaces.
    $relaunchArgs = @('-NoProfile', '-STA', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"")
    if ($ShowConsole) { $relaunchArgs += '-ShowConsole' }
    if ($DebugLog)    { $relaunchArgs += '-DebugLog' }

    Start-Process -FilePath $exe -ArgumentList $relaunchArgs
    return
}

# Load the .NET assemblies that make up WPF. Without these, the [System.Windows.*] types
# used below (windows, message boxes, XAML reader) are not available.
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

# -----------------------------------------------------------------------------------------
# Hide the console window so only the GUI is visible (unless -ShowConsole was used).
# PowerShell has no built-in command for this, so we call two Windows API functions:
#   GetConsoleWindow() - returns a handle to the console window of this process
#   ShowWindow(h, 0)   - 0 = SW_HIDE, hides that window
# Add-Type compiles this small C# snippet once per PowerShell session.
# Note: if Windows Terminal is the default console host, hiding may not work; that is
# harmless, the window just stays visible. A failure here does not stop the app; it is
# remembered in $StartupNotes and written to the log once logging is set up (section 2),
# because the log file is not ready yet at this point.
# -----------------------------------------------------------------------------------------
$StartupNotes = @()
if (-not $ShowConsole) {
    try {
        Add-Type -Namespace RdpLauncher -Name Native -MemberDefinition @'
[DllImport("kernel32.dll")] public static extern IntPtr GetConsoleWindow();
[DllImport("user32.dll")]   public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
'@ -ErrorAction Stop
        $hwnd = [RdpLauncher.Native]::GetConsoleWindow()
        if ($hwnd -ne [IntPtr]::Zero) { [void][RdpLauncher.Native]::ShowWindow($hwnd, 0) }
    } catch {
        $StartupNotes += "Could not hide the console window: $($_.Exception.Message)"
    }
}

# =========================================================================================
# 2. PATHS, LOGGING AND STATE
# =========================================================================================

# $AppDir is the app's FIXED home: the current user's roaming AppData folder, e.g.
# C:\Users\<name>\AppData\Roaming\RDPLauncher. Roaming means it follows the user between
# PCs if roaming profiles / folder redirection are in use.
#
# What always stays in $AppDir (cannot be moved):
#   settings.json  It records where everything else is (see the Settings window), so the
#                  app must be able to find it before it knows any other location. It also
#                  holds personal things (usernames), which should not move to a shared
#                  folder along with a shared server list.
#   error.log      Written by the start-up error catcher, which must work even when
#                  settings.json cannot be read.
#   history.json   Your own "last connected" time for each server. It is personal, so it
#                  stays here even when the server list is on a shared folder (connecting
#                  must never write to a shared list; see Set-LastConnected).
#   personal.json  Your favorites, and your own username and SSH key file for particular
#                  servers. Personal for the same reason (see Import-PersonalData).
#
# What can be moved in the Settings window (each defaults to the location shown):
#   servers.json        the server list          default: $AppDir
#   RDPLauncher.log     the application log      default: $AppDir
#   <host>_<date>_SSH.log  SSH transcripts       default: Documents\RDP Launcher SSH Logs
# The chosen folders are stored in settings.json as DataFolder, LogFolder and SshLogFolder
# (blank = use the default). Get-ConfiguredFolder works out the folder actually in use.
$AppDir       = Join-Path $env:APPDATA 'RDPLauncher'
$SettingsFile = Join-Path $AppDir 'settings.json'   # always here - see above
$HistoryFile  = Join-Path $AppDir 'history.json'    # personal "last connected" times (always here)
$PersonalFile = Join-Path $AppDir 'personal.json'   # personal favorites, usernames, key files (always here)
if (-not (Test-Path $AppDir)) { New-Item -ItemType Directory -Path $AppDir -Force | Out-Null }

# The server list file. This starting value is the default location; it is changed to the
# chosen folder during start-up (section 8) and when the folder is changed in Settings.
$ServersFile  = Join-Path $AppDir 'servers.json'

# The application log. Logging starts before the rest of the settings are loaded (so the
# start of the session is recorded), so the chosen log folder is read from settings.json
# straight away here. If that folder cannot be used (for example a network share is
# offline), the default folder is used for this session and a warning is logged.
$LogMaxBytes  = 1MB
$LogFolderInUse = $AppDir
try {
    if (Test-Path -LiteralPath $SettingsFile) {
        $earlyLogFolder = ([string](Get-Content -LiteralPath $SettingsFile -Raw | ConvertFrom-Json).LogFolder).Trim()
        if ($earlyLogFolder) {
            try {
                if (-not (Test-Path -LiteralPath $earlyLogFolder)) {
                    New-Item -ItemType Directory -Path $earlyLogFolder -Force -ErrorAction Stop | Out-Null
                }
                $LogFolderInUse = $earlyLogFolder
            } catch {
                $StartupNotes += "The application log folder '$earlyLogFolder' is not available, so this session logs to $AppDir instead: $($_.Exception.Message)"
            }
        }
    }
} catch { }   # unreadable settings.json: Import-Settings reports that later
$LogFile      = Join-Path $LogFolderInUse 'RDPLauncher.log'   # activity and error log (see Write-Log)
$LogBackup    = Join-Path $LogFolderInUse 'RDPLauncher.log.1'

# -----------------------------------------------------------------------------------------
# Write-Log
# Adds one line to RDPLauncher.log, for example:
#   2026-12-03 15:52:10 [INFO ] Connect RDP: File Server -> fs01.contoso.local as CONTOSO\jdoe (admin session: False)
#
# Levels:
#   INFO   Everyday activity: start/stop, connections, web pages opened, add/edit/remove,
#          import/export, status-check summaries, choices made at duplicate warnings.
#          Always written.
#   WARN   Something failed but the app carried on (for example the saved Windows password
#          could not be cleared, or settings.json could not be read). Always written.
#   ERROR  Something failed and the user was told (or an unexpected error in a button or
#          key action). Always written, with the script line where it happened.
#   DEBUG  Extra detail for troubleshooting. Only written when the script is started with
#          -DebugLog.
#
# Size control: before writing, if the log is bigger than $LogMaxBytes (1 MB) it is renamed
# to RDPLauncher.log.1 (replacing any older backup) and a new log is started. So at most
# about 2 MB of logs are ever kept.
#
# Writing the log must never break the app, so any failure to write is ignored.
# Passwords are never logged; the script never has one (see DESIGN DECISIONS).
# [System.IO.File]::AppendAllText is used instead of Add-Content because it is faster and
# writes plain UTF-8 without the byte-order mark Windows PowerShell 5.1 would add.
# -----------------------------------------------------------------------------------------
function Write-Log {
    param(
        [ValidateSet('INFO', 'WARN', 'ERROR', 'DEBUG')][string]$Level,
        [string]$Message
    )
    if ($Level -eq 'DEBUG' -and -not $DebugLog) { return }
    try {
        if ((Test-Path -LiteralPath $LogFile) -and (Get-Item -LiteralPath $LogFile).Length -gt $LogMaxBytes) {
            Move-Item -LiteralPath $LogFile -Destination $LogBackup -Force
        }
        $line = '{0} [{1,-5}] {2}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Level, $Message
        [System.IO.File]::AppendAllText($LogFile, $line + [Environment]::NewLine)
    } catch { }
}

# -----------------------------------------------------------------------------------------
# Format-ErrorDetail
# Turns a PowerShell error record into one line for the log: the message, the inner .NET
# message if there is one (it often holds the real reason), the script line number and
# code where it happened, and the first line of the .NET stack trace.
# -----------------------------------------------------------------------------------------
function Format-ErrorDetail($ErrorRecord) {
    $text = $ErrorRecord.Exception.Message
    if ($ErrorRecord.Exception.InnerException) { $text += " | Inner: $($ErrorRecord.Exception.InnerException.Message)" }
    if ($ErrorRecord.InvocationInfo -and $ErrorRecord.InvocationInfo.ScriptLineNumber) {
        $text += " | Line $($ErrorRecord.InvocationInfo.ScriptLineNumber): $($ErrorRecord.InvocationInfo.Line.Trim())"
    }
    # The innermost .NET method that failed (the first line of the .NET stack trace). For
    # errors that come from inside PowerShell or .NET rather than from this script, this
    # shows where they really happened.
    $stack = [string]$ErrorRecord.Exception.StackTrace
    if ($stack) { $text += " | .NET: $((($stack -split "`n")[0]).Trim())" }
    return $text
}

# First lines of every session: who, where and which version, so a log sent in for help
# shows what it came from. Then anything that went wrong before logging was ready.
Write-Log INFO ("==== RDP Launcher {0} started | user {1}\{2} | PC {3} | PowerShell {4} | debug logging {5}" -f
    $AppVersion, $env:USERDOMAIN, $env:USERNAME, $env:COMPUTERNAME, $PSVersionTable.PSVersion, $(if ($DebugLog) { 'ON' } else { 'off' }))
Write-Log DEBUG "Script path: $PSCommandPath"
foreach ($note in $StartupNotes) { Write-Log WARN $note }

# $state holds everything the app keeps in memory while it runs.
# A hashtable is used (rather than separate variables) because event handlers can read
# and change its contents without needing $script: scope prefixes.
#   Servers  - a .NET List of server objects (see New-ServerObject). A List is used instead
#              of a PowerShell array because it supports Add/Remove without copying.
#   Settings - the current user preferences (see Import-Settings / Save-Settings).
#   History / FileStamp / Busy / MissingIds - see the notes next to them below.
#   Suppress - set to $true while the code itself is changing several filter controls at
#              once (e.g. "Clear" filters, or refilling the Group list). Each of those changes
#              would normally trigger Update-Grid; while Suppress is $true the change handlers
#              skip it, and the code calls Update-Grid once at the end instead.
$state = @{
    Servers   = New-Object System.Collections.Generic.List[object]
    Settings  = $null
    Suppress  = $false
    History   = @{}      # personal "last connected" times, by server Id (see Import-History)
    FileStamp = ''       # last-modified time + size of servers.json when last read or written
                         # by this app; the refresh timer compares against it (Get-FileStamp)
    Busy      = 0        # above 0 while the user is in the middle of an action (a button,
                         # dialog or message box); automatic refresh waits until it is 0
    MissingIds = 0       # how many servers in the file had no Id when last read
    ReadOnly  = $false   # $true when this user cannot write to the server list folder
                         # (see Update-ReadOnlyState): editing is switched off, connecting works
    Personal  = @{ Favorites = @{}; Usernames = @{}; KeyFiles = @{}; Displays = @{} }
                         # personal per-server data from personal.json (see Import-PersonalData)
    Sort      = $null    # the column sort chosen by clicking a header: @{ Path; Direction }
    Check     = $null    # a status check in progress (see Start-StatusCheck)
    LastCheck = $null    # when the last status check finished
    LastCheckSummary = '' # e.g. "38 of 40 reachable" (shown by Update-LastCheckText)
    PuttySessions = New-Object System.Collections.Generic.List[object]
                         # PuTTY windows started with a session log, for the clean .txt copy
    Jobs      = New-Object System.Collections.Generic.List[object]
                         # background work in progress (see Start-BackgroundWork)
    CertCheck = $null    # a certificate check in progress (see Start-CertCheck)
    CertResults = @{}    # last certificate results, by server Id: a list of one result per port
    LastCertCheck = $null # when the last certificate check finished
    ServerInfo = @{}     # "Server info" results, by server Id (see Get-ServerInfo)
    StoreCerts = @{}     # installed certificates read from Windows servers, by Id (Read-ServerCertStores)
    StoreScan  = $null   # a server certificate store read in progress
    CaCerts    = $null   # certificates read from the CA(s) (Read-CaCertificates)
    CaScan     = $null   # a CA read in progress
    Health     = @{}     # health results of Windows servers, by Id (Start-HealthCheck)
    HealthScan = $null   # a health check in progress
    CollapsedGroups = @{} # names of the collapsed groups in the Groups view (see Set-GroupExpansion)
    LastWindowState = 'Normal' # Normal or Maximized: what to go back to when restoring from the tray
    TrayTipShown = $false # the "still running in the tray" balloon is shown once per session
}

# Fixed entries for the filter drop-downs.
#   $AllGroups / $AllTypes are the "no filter" first entries.
#   $NoGroup appears in the Group list only when some servers have no group, and selects them.
#   $TypeFilters is the full list for the Type drop-down; the matching logic is in
#   Test-TypeFilter, so the two must be kept in step if entries are added or renamed.
$AllGroups   = 'All groups'
$NoGroup     = '(No group)'
# Special entries at the top of the Group drop-down (see Update-GroupFilter). Plain ASCII
# on purpose (no star character), because the script file is read as ANSI by PowerShell 5.1.
$FavoritesGroup = '* Favorites'
$RecentGroup     = 'Recent (last 7 days)'
$AllTypes    = 'All types'
$TypeFilters = @($AllTypes, 'Windows (RDP)', 'Windows - admin session', 'Linux (SSH)', 'Web only', 'Has a web page',
                 'Certificate expiring soon', 'Has a management controller')

# $Dlg holds the add/edit dialog's window, controls, result and the server being edited
# (Editing) while that dialog is open.
# It is defined at script level (not inside Show-ServerDialog) so that the dialog's button
# click handlers can always reach it. See the note in Show-ServerDialog.
$Dlg = @{}

# $Set holds the Settings window and its controls while it is open (same idea as $Dlg).
$Set = @{}

# $Ad holds the Active Directory import window, its controls and the computers found by
# the last Preview (Found) while it is open (same idea; see Import-FromAd).
$Ad = @{}

# $Cert holds the Certificates window and its controls (see Show-CertReport); $Sh holds the
# Shadow window, its controls, the server and address, and its "list sessions" code (see
# Show-ShadowWindow).
$Cert = @{}
$Sh = @{}
# $Bulk holds the bulk edit window, its controls and the chosen changes (see Edit-ServersBulk).
$Bulk = @{}
# $Dns holds the DNS check window, its controls and its results while it is open (see
# Show-DnsCheck).
$Dns = @{}
# $Svc and $Evt hold the Services and Event log windows, their controls, the server, the
# credential entered for it (in memory only while the window is open) and the loaded
# rows (see Show-ServicesWindow, Show-EventLogWindow).
$Svc = @{}
$Evt = @{}
# $Hlt holds the Health window, its controls, its timers and the rows shown (see
# Show-HealthWindow). The results themselves are in $state.Health.
$Hlt = @{}
# $Disc holds the Discover devices window, its controls, the rows found and the state of
# the search in progress (see Show-DiscoverWindow).
$Disc = @{}

# Colours for the status dot in the first column of the server list.
# The keys are the status text shown in the dot's tooltip.
# Colours of the CERT column text (see Set-CertDisplay); also used by the DNS check,
# Services and Event log windows.
$CertColors = @{
    Expired = '#F87171'   # red: expired or 7 days or less
    Warn    = '#FBBF24'   # amber: within the warning days
    Good    = '#4ADE80'   # green
    Error   = '#8C95A6'   # grey: no certificate could be read
    Info    = '#B4BCC8'   # light grey: information events (Event log window)
    Text    = '#E6E9EF'   # normal text (e.g. new devices in the Discover devices window)
}
$StatusColors = @{
    'Not checked' = '#6B7280'   # grey
    'Checking...' = '#F59E0B'   # amber
    'Online'      = '#22C55E'   # green
    'Offline'     = '#EF4444'   # red
}

# =========================================================================================
# 3. DATA HELPERS
# =========================================================================================

# -----------------------------------------------------------------------------------------
# ConvertTo-Bool
# Turns values such as $true, "True", "yes", "Y", "1" or "x" into a real [bool].
# Needed because the Admin and WebEnabled flags can come from JSON (real true/false) or from
# a CSV file that someone typed by hand (text such as "Yes"). Anything unrecognised becomes
# $false.
# -----------------------------------------------------------------------------------------
function ConvertTo-Bool($Value) {
    if ($Value -is [bool]) { return $Value }
    return ([string]$Value).Trim() -match '^(true|yes|y|1|x)$'
}

# -----------------------------------------------------------------------------------------
# ConvertTo-Protocol
# Normalises the server type to exactly 'RDP', 'SSH' or 'WEB'. Accepts friendly values typed
# in a CSV:  SSH / Linux / PuTTY -> 'SSH';  Web / URL / HTTP / HTTPS / Browser -> 'WEB'.
# Anything else (including blank) means 'RDP', so server lists saved by older versions
# (which had no Type) load as Windows servers.
# -----------------------------------------------------------------------------------------
function ConvertTo-Protocol($Value) {
    $v = ([string]$Value).Trim()
    if ($v -match '^(ssh|linux|putty)$')              { return 'SSH' }
    if ($v -match '^(web|url|http|https|browser)$')   { return 'WEB' }
    return 'RDP'
}

# -----------------------------------------------------------------------------------------
# New-ServerObject
# Creates one server entry. Every server in the app is built by this function so they all
# have exactly the same properties, which the server list (DataGrid) binds to by name.
#
#   Saved to servers.json (shared):
#     Id, Name, DNS, IP, Group, Notes, Admin, Type, Port,
#     WebEnabled, WebScheme, WebPort, WebPath, Gateway, JumpHost, CertPorts,
#     MgmtType, MgmtAddress, MgmtPort
#   Saved per user in history.json (NOT in servers.json - see Set-LastConnected):
#     LastConnected
#   Saved per user in personal.json (NOT in servers.json - see Import-PersonalData):
#     IsFavorite, MyUsername, KeyFile, Display
#   Runtime only, never saved:
#     IsRdp, IsSsh, IsWeb, HasWeb, NotesPreview, NotesTip, GroupLabel, Status, StatusColor,
#     CertText, CertColor, CertTip, CertSort (certificate check, see Set-CertDisplay),
#     MgmtStatus, MgmtText, MgmtColor, MgmtTip (management controller, see Set-MgmtStatus)
#
# Id is a permanent unique code (a GUID) for each server. It never changes, even when the
# server is renamed, so it is how a server is found again after the list is re-read from
# disk (safe saving, edit conflicts, refresh, personal history). Servers from older lists
# without an Id get one when the list is loaded (see Import-Servers).
#
# Type is the server's MAIN way of connecting (what Connect, double-click and Enter do):
#   'RDP'  Windows - opens Remote Desktop
#   'SSH'  Linux   - opens PuTTY
#   'WEB'  Web only - opens the web page in the default browser
# Port is the port for the main connection; blank means the default (3389 for RDP, 22 for
# SSH). For WEB servers the web port is used instead; see Get-Port.
# Admin is always $false for SSH and WEB servers because /admin is a Remote Desktop option.
# Gateway (RD Gateway, passed to mstsc as /g:) applies to RDP servers; JumpHost (connect
# through another SSH server first) applies to SSH servers. Both are optional.
# CertPorts: extra TCP ports, comma-separated, whose TLS certificate is checked for expiry
# (e.g. 636 for LDAPS, 8443), on top of the web page's port. Optional, any type.
# MgmtType / MgmtAddress / MgmtPort: the server's out-of-band management controller (Dell
# iDRAC, HPE iLO, Lenovo XClarity, IPMI/BMC...), reachable even when the operating system
# is down. Optional, any type; the port is its web page's port (blank = 443).
#
# Web page (optional for RDP and SSH servers, always on for WEB servers). One entry can
# therefore be reached two ways, e.g. an ESXi host by SSH (main) and by its web page.
#   WebEnabled  $true if this server has a web page.
#   WebScheme   'https' (default) or 'http'.
#   WebPort     blank means the default for the scheme (443 for https, 80 for http).
#   WebPath     the part after the address, e.g. /ui for ESXi. Blank opens the start page.
# The web address itself is not stored; Get-WebUrl builds it from these parts and the DNS
# name or IP (whichever "Connect using" picks), so changing a server's IP or DNS name
# automatically changes its web link too.
#
# The runtime-only "display" properties (IsRdp, IsSsh, IsWeb, HasWeb, NotesPreview,
# NotesTip) are worked out from the saved ones by Update-ServerDerived; see that function
# for why they exist.
#
# Values are cast to [string] so that $null from older/partial files becomes "" and the
# grid never has to deal with missing values.
# -----------------------------------------------------------------------------------------
function New-ServerObject {
    param($Name, $DNS, $IP, $Group, $Notes, $LastConnected, $Admin = $false, $Type = 'RDP', $Port = '',
          $WebEnabled = $false, $WebScheme = 'https', $WebPort = '', $WebPath = '', $Id = '',
          $Gateway = '', $JumpHost = '', $CertPorts = '', $MgmtType = '', $MgmtAddress = '', $MgmtPort = '')
    $proto = ConvertTo-Protocol $Type
    $server = [pscustomobject]@{
        Id            = $(if (([string]$Id).Trim()) { ([string]$Id).Trim() } else { [guid]::NewGuid().ToString() })
        Name          = [string]$Name
        DNS           = [string]$DNS
        IP            = [string]$IP
        Group         = [string]$Group
        Notes         = [string]$Notes
        LastConnected = [string]$LastConnected
        Admin         = $(if ($proto -eq 'RDP') { ConvertTo-Bool $Admin } else { $false })
        Type          = $proto
        Port          = ([string]$Port).Trim()
        # A Web-only server always has a web page.
        WebEnabled    = $(if ($proto -eq 'WEB') { $true } else { ConvertTo-Bool $WebEnabled })
        WebScheme     = $(if (([string]$WebScheme).Trim() -eq 'http') { 'http' } else { 'https' })
        WebPort       = ([string]$WebPort).Trim()
        WebPath       = ([string]$WebPath).Trim()
        Gateway       = ([string]$Gateway).Trim()    # RD Gateway for this server (RDP only)
        JumpHost      = ([string]$JumpHost).Trim()   # SSH jump host, [user@]host[:port] (SSH only)
        CertPorts     = ([string]$CertPorts).Trim()  # extra TLS ports whose certificate is checked, e.g. "636, 8443"
        MgmtType      = ([string]$MgmtType).Trim()     # management controller: iDRAC, iLO, XClarity, IPMI / BMC, Other
        MgmtAddress   = ([string]$MgmtAddress).Trim()  # its DNS name or IP ('' = none)
        MgmtPort      = ([string]$MgmtPort).Trim()     # its web port ('' = 443)
        IsFavorite    = $false   # personal - filled in by Merge-PersonalData
        MyUsername    = ''       # personal - this user's own username for this server
        KeyFile       = ''       # personal - this user's SSH private key file for this server
        Display       = ''       # personal - this user's display choice for this server (see Get-DisplayText)
        IsRdp         = $false   # these are filled in by Update-ServerDerived below
        IsSsh         = $false
        IsWeb         = $false
        HasWeb        = $false
        NotesPreview  = ''
        NotesTip      = $null
        GroupLabel    = ''       # the group's name, or "(No group)" - used by the Groups view
        Status        = 'Not checked'
        StatusColor   = $StatusColors['Not checked']
        CertText      = ''       # certificate column - filled in by Set-CertDisplay
        CertColor     = 'Transparent'
        CertTip       = $null
        CertSort      = 999999   # days left of the soonest-expiring certificate (for sorting)
        MgmtStatus    = ''       # management controller reachability - filled in by Set-MgmtStatus
        MgmtText      = ''
        MgmtColor     = 'Transparent'
        MgmtTip       = $null
    }
    Update-ServerDerived $server
    Set-MgmtStatus $server ''   # the MGMT column starts as "not checked" (grey)
    return $server
}

# -----------------------------------------------------------------------------------------
# Update-ServerDerived
# Recalculates a server's runtime-only display properties from its saved properties.
# Called when a server is created and again after it is edited, so they never go stale.
#   IsRdp / IsSsh / IsWeb
#                  True/false copies of Type. The server list shows an RDP, SSH or WEB badge,
#                  and WPF can only show/hide something based on a true/false value (through
#                  the B2V converter in the XAML).
#   HasWeb         $true if the server has a web page (Web-only servers, or RDP/SSH servers
#                  with WebEnabled). Drives the WEB badge, the web section of the panel, the
#                  "Open web page" menu entry and the "Has a web page" filter.
#   NotesPreview   The notes on a single line (line breaks replaced with " | "), because the
#                  rows in the list have a fixed height and multi-line text would be cut off.
#   NotesTip       The full notes, shown as a tooltip when hovering the NOTES cell. It is
#                  $null (not "") when there are no notes, so no empty tooltip pops up.
#   GroupLabel     The group name, or "(No group)" when it is blank: the heading of each
#                  group in the Groups view (see Set-GridSort).
# -----------------------------------------------------------------------------------------
function Update-ServerDerived($Server) {
    $Server.IsRdp        = ($Server.Type -eq 'RDP')
    $Server.IsSsh        = ($Server.Type -eq 'SSH')
    $Server.IsWeb        = ($Server.Type -eq 'WEB')
    $Server.HasWeb       = ($Server.IsWeb -or [bool]$Server.WebEnabled)
    $Server.NotesPreview = (([string]$Server.Notes) -replace '\s*\r?\n\s*', ' | ').Trim()
    $Server.NotesTip     = $(if ([string]::IsNullOrWhiteSpace($Server.Notes)) { $null } else { $Server.Notes })
    $Server.GroupLabel   = $(if (([string]$Server.Group).Trim()) { ([string]$Server.Group).Trim() } else { $NoGroup })
}

# -----------------------------------------------------------------------------------------
# Get-Port
# Returns the TCP port of a server's MAIN connection (used by Connect and Check status):
#   RDP / SSH: its own Port value if it is a valid number (1-65535), otherwise the
#              standard port (3389 for RDP, 22 for SSH).
#   WEB:       the web port (see Get-WebPort), because the web page IS the main connection.
# -----------------------------------------------------------------------------------------
function Get-Port($Server) {
    if ($Server.IsWeb) { return (Get-WebPort $Server) }
    $p = 0
    if ([int]::TryParse([string]$Server.Port, [ref]$p) -and $p -ge 1 -and $p -le 65535) { return $p }
    if ($Server.IsSsh) { return 22 } else { return 3389 }
}

# -----------------------------------------------------------------------------------------
# Get-WebPort
# Returns the port of a server's web page: its WebPort if it is a valid number (1-65535),
# otherwise 443 for https or 80 for http.
# -----------------------------------------------------------------------------------------
function Get-WebPort($Server) {
    $p = 0
    if ([int]::TryParse([string]$Server.WebPort, [ref]$p) -and $p -ge 1 -and $p -le 65535) { return $p }
    if ($Server.WebScheme -eq 'http') { return 80 } else { return 443 }
}

# The management controller types offered in the Add/Edit dialog.
$MgmtTypes = @('iDRAC', 'iLO', 'XClarity', 'IPMI / BMC', 'Other')

# -----------------------------------------------------------------------------------------
# Management controllers (iDRAC, iLO, XClarity, IPMI / BMC)
#   $MgmtTypes        the choices in the Add/Edit dialog (defined just above).
#   Get-MgmtLabel     the controller's name for buttons and messages ("iDRAC", or
#                     "management" for IPMI / Other).
#   Get-MgmtPort      its web port (blank = 443).
#   Set-MgmtStatus    fills the MGMT column: the label in green (reachable), red (not
#                     reachable), amber (checking) or grey (not checked yet), with a tooltip
#                     giving the address. Empty for servers without a controller.
# -----------------------------------------------------------------------------------------
function Get-MgmtLabel($Server) {
    if ($Server.MgmtType -in @('iDRAC', 'iLO', 'XClarity')) { return $Server.MgmtType }
    return 'management'
}
# (Get-MgmtPort - see the comment block above $MgmtTypes.)
function Get-MgmtPort($Server) {
    if ([string]$Server.MgmtPort) { return [int]$Server.MgmtPort }
    return 443
}
# (Set-MgmtStatus - see the comment block above $MgmtTypes.)
function Set-MgmtStatus($Server, [string]$Status) {
    if (-not $Server.MgmtAddress) { $Server.MgmtStatus = ''; $Server.MgmtText = ''; $Server.MgmtColor = 'Transparent'; $Server.MgmtTip = $null; return }
    if (-not $Status) { $Status = 'Not checked' }
    $Server.MgmtStatus = $Status
    $Server.MgmtText   = $(if ($Server.MgmtType -and $Server.MgmtType -ne 'Other') { ($Server.MgmtType -split ' ')[0] } else { 'Mgmt' })
    $Server.MgmtColor  = $StatusColors[$Status]
    $Server.MgmtTip    = "$($Server.MgmtType) at $($Server.MgmtAddress):$(Get-MgmtPort $Server) - $Status"
}

# -----------------------------------------------------------------------------------------
# Open-MgmtPage / Connect-MgmtSsh  (TOOLS buttons and right-click, servers with a
# management controller)
#   Open-MgmtPage    opens https://<controller>[:port]/ in the default browser. The
#                    controller's own login page asks for its account; nothing is saved.
#                    The remote (virtual) console is started from that page.
#   Connect-MgmtSsh  opens PuTTY to the controller on port 22 (iDRAC racadm, iLO SMASH CLP,
#                    BMC shells). PuTTY asks for the username and password; the session is
#                    logged like any SSH connection.
# Both are recorded in the log and connections.log (type MGMT / MGMT-SSH).
# -----------------------------------------------------------------------------------------
function Open-MgmtPage($Server = (Get-Selected)) {
    if (-not $Server -or -not $Server.MgmtAddress) { return }
    $port = Get-MgmtPort $Server
    $hostPart = $(if ($Server.MgmtAddress.Contains(':')) { "[$($Server.MgmtAddress)]" } else { $Server.MgmtAddress })
    $url = "https://$hostPart" + $(if ($port -ne 443) { ":$port" } else { '' }) + '/'
    Write-Log INFO "Open $(Get-MgmtLabel $Server) page of $($Server.Name): $url"
    Start-Process $url
    Write-ConnectionRecord $Server 'MGMT' $url
    Set-Status "Opened the $(Get-MgmtLabel $Server) page of $($Server.Name)."
}
# (Connect-MgmtSsh - see the comment block above Open-MgmtPage.)
function Connect-MgmtSsh($Server = (Get-Selected)) {
    if (-not $Server -or -not $Server.MgmtAddress) { return }
    $isIp = [bool]($Server.MgmtAddress -as [System.Net.IPAddress])
    $temp = New-ServerObject "$($Server.Name) $(Get-MgmtLabel $Server)" $(if ($isIp) { '' } else { $Server.MgmtAddress }) `
                             $(if ($isIp) { $Server.MgmtAddress } else { '' }) '' '' '' $false 'SSH' '22'
    # AskUser: do not use your SSH username - PuTTY asks for it (BMC accounts are different).
    $temp | Add-Member -NotePropertyName AskUser -NotePropertyValue $true
    $target = $Server.MgmtAddress
    Write-Log INFO "SSH to the $(Get-MgmtLabel $Server) of $($Server.Name): $target"
    if (Connect-Ssh $temp $target) {
        Write-ConnectionRecord $Server 'MGMT-SSH' "${target}:22"
        Set-Status "Opened PuTTY to the $(Get-MgmtLabel $Server) of $($Server.Name)."
    }
}

# -----------------------------------------------------------------------------------------
# Get-WebUrl
# Builds the full web address for a server, e.g. https://esxi01.contoso.local/ui
#   - The host part is the DNS name or IP, following the "Connect using" choice (Get-Target,
#     section 6), so it changes with that choice just like RDP and SSH connections do.
#   - An IPv6 address is wrapped in [ ], as web addresses require.
#   - The port is only added when it is not the default for the scheme (443/80), so normal
#     links stay clean: https://host/ui rather than https://host:443/ui.
#   - A path without a leading "/" gets one added.
# Returns $null if the server has no web page or no address.
# -----------------------------------------------------------------------------------------
function Get-WebUrl($Server) {
    if (-not $Server.HasWeb) { return $null }
    $hostPart = Get-Target $Server
    if (-not $hostPart) { return $null }
    if ($hostPart.Contains(':')) { $hostPart = "[$hostPart]" }
    $scheme   = if ($Server.WebScheme -eq 'http') { 'http' } else { 'https' }
    $port     = Get-WebPort $Server
    $default  = if ($scheme -eq 'http') { 80 } else { 443 }
    $portPart = if ($port -ne $default) { ":$port" } else { '' }
    $path     = [string]$Server.WebPath
    if ($path -and -not $path.StartsWith('/')) { $path = '/' + $path }
    return "${scheme}://$hostPart$portPart$path"
}

# -----------------------------------------------------------------------------------------
# Set-ServerStatus
# Updates a server's status text and the matching dot colour together, so they can never
# get out of step.
# -----------------------------------------------------------------------------------------
function Set-ServerStatus($Server, [string]$Status) {
    $Server.Status      = $Status
    $Server.StatusColor = $StatusColors[$Status]
}

# -----------------------------------------------------------------------------------------
# ConvertTo-PortList / Test-PortList
# Certificate ports are typed as text, e.g. "636, 8443". ConvertTo-PortList turns that into
# a list of numbers (1-65535; anything else is ignored, duplicates removed). Test-PortList
# says whether EVERY part of the text is a valid port, so the Add/Edit dialog can refuse
# a typo instead of silently ignoring it.
# -----------------------------------------------------------------------------------------
function ConvertTo-PortList([string]$Text) {
    $ports = @()
    foreach ($part in ($Text -split '[,; ]+')) {
        $n = 0
        if ([int]::TryParse($part, [ref]$n) -and $n -ge 1 -and $n -le 65535 -and $ports -notcontains $n) { $ports += $n }
    }
    return ,$ports
}
# (Test-PortList - see the comment block above ConvertTo-PortList.)
function Test-PortList([string]$Text) {
    foreach ($part in ($Text.Trim() -split '[,; ]+')) {
        $n = 0
        if (-not [int]::TryParse($part, [ref]$n) -or $n -lt 1 -or $n -gt 65535) { return $false }
    }
    return $true
}

# -----------------------------------------------------------------------------------------
# Get-CertTargets
# The TLS endpoints whose certificate is checked for one server:
#   - the web page's port, if the server has an https web page (Get-WebPort), and
#   - every port in its "Check certificates on ports" field (CertPorts), and
#   - its management controller's web page (iDRAC, iLO... - their certificates expire too).
# Each target has a Label for display ("port 443", "iDRAC port 443").
# Each target has the address to connect to (Get-Target: DNS name or IP, as for
# connecting) and the name to ask for (SNI): the DNS name if there is one, so servers
# that host several sites return the right certificate.
# -----------------------------------------------------------------------------------------
function Get-CertTargets($Server) {
    $ports = @()
    if ($Server.HasWeb -and $Server.WebScheme -ne 'http') { $ports += [int](Get-WebPort $Server) }
    foreach ($p in (ConvertTo-PortList $Server.CertPorts)) { if ($ports -notcontains $p) { $ports += $p } }
    $address = Get-Target $Server
    $targets = @()
    if ($address -and $ports.Count -gt 0) {
        $sni = $(if ($Server.DNS) { $Server.DNS.Trim() } else { $address })
        foreach ($p in $ports) {
            $targets += [pscustomobject]@{ Id = $Server.Id; Name = $Server.Name; Address = $address; Port = $p; Sni = $sni; Label = "port $p" }
        }
    }
    if ($Server.MgmtAddress) {
        $mp = Get-MgmtPort $Server
        $targets += [pscustomobject]@{ Id = $Server.Id; Name = $Server.Name; Address = $Server.MgmtAddress; Port = $mp
                                       Sni = $Server.MgmtAddress; Label = "$(Get-MgmtLabel $Server) port $mp" }
    }
    return ,$targets
}

# Get-CertLabel: where a port-check certificate was read, e.g. "port 443" or
# "iDRAC port 443" (results from before 2.7 have no Label, so "port N" is used).
function Get-CertLabel($Result) {
    if ($Result.PSObject.Properties['Label'] -and $Result.Label) { return [string]$Result.Label }
    return "port $($Result.Port)"
}

# -----------------------------------------------------------------------------------------
# Set-CertDisplay
# Fills a server's CERT column from its certificate results ($Results: one per port, from
# the certificate check). The column shows the soonest expiry:
#   "expired"  red      - already expired
#   "5 d"      red      - 7 days or less
#   "25 d"     amber    - within "warn" days (Settings, default 30)
#   "180 d"    green    - fine
#   "error"    grey     - no certificate could be read on any port (the tooltip says why)
# The tooltip lists every port checked: expiry date, days left, subject (who it is for)
# and issuer, or the problem. A server with nothing to check shows an empty cell.
# -----------------------------------------------------------------------------------------
function Set-CertDisplay($Server, $Results) {
    $Server.CertText = ''; $Server.CertColor = 'Transparent'; $Server.CertTip = $null; $Server.CertSort = 999999
    if (-not $Results) { return }
    $warn = [int]$state.Settings.CertWarnDays
    $lines = @(); $soonest = $null
    foreach ($res in $Results) {
        if ($res.Ok) {
            $days = [int][math]::Floor(($res.NotAfter - (Get-Date)).TotalDays)
            if ($null -eq $soonest -or $days -lt $soonest) { $soonest = $days }
            $lines += ("{0}: expires {1} ({2})`n    {3}`n    issued by {4}" -f (Get-CertLabel $res), $res.NotAfter.ToString('yyyy-MM-dd'),
                       $(if ($days -lt 0) { "EXPIRED $(-$days) days ago" } else { "$days days left" }), $res.Subject, $res.Issuer)
        } else {
            $lines += "$(Get-CertLabel $res): no certificate read - $($res.Error)"
        }
    }
    $Server.CertTip = $lines -join "`n"
    if ($null -eq $soonest) { $Server.CertText = 'error'; $Server.CertColor = $CertColors.Error; $Server.CertSort = 999998; return }
    $Server.CertSort  = $soonest
    $Server.CertText  = $(if ($soonest -lt 0) { 'expired' } else { "$soonest d" })
    $Server.CertColor = $(if ($soonest -le 7) { $CertColors.Expired } elseif ($soonest -le $warn) { $CertColors.Warn } else { $CertColors.Good })
}

# -----------------------------------------------------------------------------------------
# Get-FileStamp
# Returns "last-modified time | size" of a file, or "" if it does not exist. Comparing two
# stamps is a quick way to tell whether a file has changed, without reading it. Used to
# notice when another user (or another copy of the app) has changed the server list.
# -----------------------------------------------------------------------------------------
function Get-FileStamp([string]$Path) {
    try {
        $item = Get-Item -LiteralPath $Path -ErrorAction Stop
        return "$($item.LastWriteTimeUtc.Ticks)|$($item.Length)"
    } catch { return '' }
}

# -----------------------------------------------------------------------------------------
# Read-ServerFile
# Reads servers.json ($ServersFile, or another file given as -Path, e.g. a backup) from disk
# and returns a NEW list of server objects. It does not touch the list on screen. A missing or empty file gives an empty list.
# Throws an error if the file cannot be read or is not valid JSON; callers decide what to do.
# Counts servers without an Id into $state.MissingIds (they get a new Id from
# New-ServerObject; Import-Servers then saves the file once so the Ids become permanent).
# Old files may contain LastConnected; it is passed on so Merge-ConnectionHistory can move
# it into the personal history once.
# "foreach" (rather than the pipeline) is used deliberately: in Windows PowerShell 5.1,
# ConvertFrom-Json returns a JSON array as a single object, and foreach correctly loops
# over its items in both 5.1 and 7. "return ,$list" (with the comma) returns the list as
# one object instead of PowerShell unrolling it item by item.
# The backtick (`) at the end of a line continues the command on the next line.
# -----------------------------------------------------------------------------------------
function Read-ServerFile([string]$Path = $ServersFile) {
    $list = New-Object System.Collections.Generic.List[object]
    $state.MissingIds = 0
    if (-not (Test-Path -LiteralPath $Path)) { return ,$list }
    $raw = [System.IO.File]::ReadAllText($Path)
    if (-not $raw.Trim()) { return ,$list }
    foreach ($d in ($raw | ConvertFrom-Json)) {
        if (-not ([string]$d.Id).Trim()) { $state.MissingIds++ }
        $list.Add((New-ServerObject $d.Name $d.DNS $d.IP $d.Group $d.Notes $d.LastConnected $d.Admin $d.Type $d.Port `
                                    $d.WebEnabled $d.WebScheme $d.WebPort $d.WebPath $d.Id $d.Gateway $d.JumpHost $d.CertPorts `
                                    $d.MgmtType $d.MgmtAddress $d.MgmtPort))
    }
    return ,$list
}

# -----------------------------------------------------------------------------------------
# Write-ServerFile
# Writes a list of servers to servers.json ($ServersFile).
#   - Only the shared, permanent properties are written (Id, name, addresses, type, ports,
#     web page, RD Gateway, jump host, group, notes, admin). LastConnected (history.json)
#     and favorites / own username / key file (personal.json) are personal and are never
#     written here; the runtime-only display properties are never saved.
#   - Before the first change of the day, the current file is copied to the Backups folder
#     (Save-DailyBackup).
#   - The JSON is first written to servers.json.tmp and then moved over servers.json. That
#     way someone reading the file at the same moment sees either the old or the new list,
#     never a half-written one.
#   - -InputObject with @(...) guarantees a JSON array even with 0 or 1 servers.
#   - Afterwards $state.FileStamp is updated, so the refresh timer does not mistake this
#     app's own save for a change made by someone else.
# Normally called only by Update-ServerFile (safe saving) and Save-Servers.
# -----------------------------------------------------------------------------------------
function Write-ServerFile($List) {
    $out  = @($List | Select-Object Id, Name, DNS, IP, Group, Notes, Type, Port, Admin,
                                    WebEnabled, WebScheme, WebPort, WebPath, Gateway, JumpHost, CertPorts,
                                    MgmtType, MgmtAddress, MgmtPort)
    $json = ConvertTo-Json -InputObject $out -Depth 3
    Save-DailyBackup
    $tmp  = "$ServersFile.tmp"
    [System.IO.File]::WriteAllText($tmp, $json, (New-Object System.Text.UTF8Encoding $false))
    Move-Item -LiteralPath $tmp -Destination $ServersFile -Force -ErrorAction Stop
    $state.FileStamp = Get-FileStamp $ServersFile
    Write-Log DEBUG "Wrote $($out.Count) server(s) to $ServersFile"
}

# -----------------------------------------------------------------------------------------
# Save-Servers
# Writes the WHOLE list currently in memory to servers.json, replacing what is there.
# Only used where replacing the whole file is exactly what is wanted: creating the example
# list on first run, and copying the list to a new folder from Settings. Everyday changes
# (add, edit, remove, import) go through Update-ServerFile instead, which re-reads the file
# first so that other people's changes are never overwritten.
# -----------------------------------------------------------------------------------------
function Save-Servers {
    # The lock (Enter-ServerFileLock, section 6) stops this overlapping with someone else's save.
    $lock = Enter-ServerFileLock
    try     { Write-ServerFile $state.Servers }
    finally { Exit-ServerFileLock $lock }
}

# -----------------------------------------------------------------------------------------
# Import-History / Save-History / Merge-ConnectionHistory / Set-LastConnected
# The "Last connected" column is personal: it is kept in history.json in $AppDir (one entry
# per server Id, e.g. "3f2c...": "2026-12-03 16:40"), never in servers.json. This matters
# for a shared server list: connecting to a server must not write to the shared file,
# because that would (a) overwrite changes other people made since this app last read the
# list, and (b) fail for people who only have read access to the shared folder.
#   Import-History           loads history.json into $state.History at start-up.
#   Save-History             writes $state.History back to history.json.
#   Merge-ConnectionHistory  sets a server's LastConnected from the history. If the history
#                            has no entry but the server came from an older servers.json
#                            that still held a LastConnected value, that value is copied
#                            into the history once (so nothing is lost when upgrading).
#   Set-LastConnected        records "now" for a server after a connection or web visit.
# -----------------------------------------------------------------------------------------
function Import-History {
    $state.History = @{}
    if (-not (Test-Path -LiteralPath $HistoryFile)) { return }
    try {
        $data = Get-Content -LiteralPath $HistoryFile -Raw | ConvertFrom-Json
        foreach ($p in $data.PSObject.Properties) { $state.History[$p.Name] = [string]$p.Value }
        Write-Log DEBUG "Loaded connection history for $($state.History.Count) server(s)"
    } catch {
        Write-Log WARN "Could not read $HistoryFile (Last connected times start empty): $(Format-ErrorDetail $_)"
    }
}
# (Save-History - see the comment block above Import-History.)
function Save-History {
    try {
        ConvertTo-Json -InputObject $state.History | Set-Content -LiteralPath $HistoryFile -Encoding UTF8
    } catch {
        Write-Log WARN "Could not save $HistoryFile : $(Format-ErrorDetail $_)"
    }
}
# (Merge-ConnectionHistory - see the comment block above Import-History.)
function Merge-ConnectionHistory($Server) {
    if ($state.History.ContainsKey($Server.Id)) {
        $Server.LastConnected = $state.History[$Server.Id]
    } elseif ($Server.LastConnected) {
        $state.History[$Server.Id] = $Server.LastConnected
        $script:HistoryChanged = $true
    }
}
# (Set-LastConnected - see the comment block above Import-History.)
function Set-LastConnected($Server) {
    $now = (Get-Date).ToString('yyyy-MM-dd HH:mm')
    $state.History[$Server.Id] = $now
    $Server.LastConnected = $now
    Save-History
    $ui.gridServers.Items.Refresh()
}

# -----------------------------------------------------------------------------------------
# Import-PersonalData / Save-PersonalData / Merge-PersonalData / Set-PersonalData /
# Switch-Favorite
# personal.json (always in $AppDir) holds per-server data that belongs to ONE person and so
# must never go into a shared servers.json:
#   Favorites  the Ids of the servers this user starred
#   Usernames   this user's own username for particular servers (overrides the default
#               Windows / SSH username in the side panel for that server)
#   KeyFiles    this user's SSH private key file (.ppk) for particular servers
#   Displays    this user's Remote Desktop display choice for particular servers: 'Full'
#               (full screen), 'Multi' (full screen on all monitors) or 'Window:<w>x<h>'.
#               No entry = use the display settings in the side panel. (Screens differ per
#               person, so this is personal.)
# Everything is keyed by the server's permanent Id, so renaming a server keeps it.
#   Import-PersonalData  loads personal.json into $state.Personal at start-up.
#   Save-PersonalData    writes $state.Personal back to personal.json.
#   Merge-PersonalData   copies the personal values onto a server object (IsFavorite,
#                        MyUsername, KeyFile, Display) - done whenever the list is loaded
#                        or refreshed.
#   Set-PersonalData     stores a server's own username, key file and display (from the
#                        Add/Edit dialog); blank values remove the entry.
#   Switch-Favorite     stars / un-stars servers (right-click menu, TOOLS button, Ctrl+D).
# -----------------------------------------------------------------------------------------
function Import-PersonalData {
    $state.Personal = @{ Favorites = @{}; Usernames = @{}; KeyFiles = @{}; Displays = @{} }
    if (-not (Test-Path -LiteralPath $PersonalFile)) { return }
    try {
        $data = Get-Content -LiteralPath $PersonalFile -Raw | ConvertFrom-Json
        # "Favourites" is the key written by versions 2.0 to 2.1 (British spelling); it is
        # still read so nobody loses their favorites. The next save writes "Favorites".
        foreach ($favId in (@($data.Favorites) + @($data.Favourites))) { if ($favId) { $state.Personal.Favorites[[string]$favId] = $true } }
        foreach ($p in @($data.Usernames.PSObject.Properties)) { if ($p) { $state.Personal.Usernames[$p.Name] = [string]$p.Value } }
        foreach ($p in @($data.KeyFiles.PSObject.Properties))  { if ($p) { $state.Personal.KeyFiles[$p.Name]  = [string]$p.Value } }
        foreach ($p in @($data.Displays.PSObject.Properties))  { if ($p) { $state.Personal.Displays[$p.Name]  = [string]$p.Value } }
    } catch {
        Write-Log WARN "Could not read $PersonalFile (favorites and own usernames start empty): $(Format-ErrorDetail $_)"
    }
}
# (Save-PersonalData - see the comment block above Import-PersonalData.)
function Save-PersonalData {
    try {
        $out = [ordered]@{
            Favorites = @($state.Personal.Favorites.Keys)
            Usernames  = $state.Personal.Usernames
            KeyFiles   = $state.Personal.KeyFiles
            Displays   = $state.Personal.Displays
        }
        ConvertTo-Json -InputObject $out -Depth 3 | Set-Content -LiteralPath $PersonalFile -Encoding UTF8
    } catch {
        Write-Log WARN "Could not save $PersonalFile : $(Format-ErrorDetail $_)"
    }
}
# (Merge-PersonalData - see the comment block above Import-PersonalData.)
function Merge-PersonalData($Server) {
    $Server.IsFavorite = $state.Personal.Favorites.ContainsKey($Server.Id)
    $Server.MyUsername  = [string]$state.Personal.Usernames[$Server.Id]
    $Server.KeyFile     = [string]$state.Personal.KeyFiles[$Server.Id]
    $Server.Display     = [string]$state.Personal.Displays[$Server.Id]
}
# (Set-PersonalData - see the comment block above Import-PersonalData.)
function Set-PersonalData([string]$Id, [string]$Username, [string]$KeyFile, [string]$Display) {
    if ($Username.Trim()) { $state.Personal.Usernames[$Id] = $Username.Trim() } else { $state.Personal.Usernames.Remove($Id) }
    if ($KeyFile.Trim())  { $state.Personal.KeyFiles[$Id]  = $KeyFile.Trim() }  else { $state.Personal.KeyFiles.Remove($Id) }
    if ($Display.Trim())  { $state.Personal.Displays[$Id]  = $Display.Trim() }  else { $state.Personal.Displays.Remove($Id) }
    Save-PersonalData
}

# -----------------------------------------------------------------------------------------
# Test-WindowSize
# $true if $Text is a whole number from $Minimum to 8192 (a usable window width/height).
# -----------------------------------------------------------------------------------------
function Test-WindowSize([string]$Text, [int]$Minimum) {
    $n = 0
    return ([int]::TryParse($Text.Trim(), [ref]$n) -and $n -ge $Minimum -and $n -le 8192)
}

# -----------------------------------------------------------------------------------------
# Get-DisplayText
# A server's own display choice in words, e.g. "full screen", "full screen on all
# monitors", "window 1280 x 800", or '' when it uses the side panel's settings.
# -----------------------------------------------------------------------------------------
function Get-DisplayText([string]$Display) {
    if ($Display -eq 'Full')  { return 'full screen' }
    if ($Display -eq 'Multi') { return 'full screen on all monitors' }
    if ($Display -match '^Window:(\d+)x(\d+)$') { return "window $($Matches[1]) x $($Matches[2])" }
    return ''
}
# (Switch-Favorite - see the comment block above Import-PersonalData.) If any of the given
# servers is not a favorite yet, all of them are starred; otherwise all are un-starred.
function Switch-Favorite($Servers) {
    $list = @($Servers | Where-Object { $_ })
    if ($list.Count -eq 0) { return }
    $makeFavorite = [bool](@($list | Where-Object { -not $_.IsFavorite }).Count)
    foreach ($srv in $list) {
        if ($makeFavorite) { $state.Personal.Favorites[$srv.Id] = $true } else { $state.Personal.Favorites.Remove($srv.Id) }
        $srv.IsFavorite = $makeFavorite
    }
    Save-PersonalData
    Write-Log INFO ("{0} favorites: {1}" -f $(if ($makeFavorite) { 'Added to' } else { 'Removed from' }), (($list | ForEach-Object { $_.Name }) -join ', '))
    Set-Status ("{0} {1} server(s) {2} favorites." -f $(if ($makeFavorite) { 'Added' } else { 'Removed' }), $list.Count, $(if ($makeFavorite) { 'to' } else { 'from' }))
}

# -----------------------------------------------------------------------------------------
# Save-DailyBackup
# Automatic backups of the server list. Called by Write-ServerFile just before the list is
# written. If there is no backup for today yet, the CURRENT servers.json (before this
# change) is copied to  <server list folder>\Backups\servers_<yyyy-MM-dd>.json
# So each day's backup is the list as it was before that day's first change, and a bad
# edit can always be undone by restoring the backup of that day (Settings > Restore a
# backup...). Backups older than BackupDays days (Settings, default 30) are deleted.
# BackupDays = 0 turns backups off. Problems are logged as WARN and never stop the save.
# -----------------------------------------------------------------------------------------
function Save-DailyBackup {
    try {
        $days = [int]$state.Settings.BackupDays
        if ($days -le 0 -or -not (Test-Path -LiteralPath $ServersFile)) { return }
        $folder = Join-Path (Split-Path -Parent $ServersFile) 'Backups'
        if (-not (Test-Path -LiteralPath $folder)) { New-Item -ItemType Directory -Path $folder -Force | Out-Null }
        $today = Join-Path $folder ("servers_{0}.json" -f (Get-Date -Format 'yyyy-MM-dd'))
        if (-not (Test-Path -LiteralPath $today)) {
            Copy-Item -LiteralPath $ServersFile -Destination $today -ErrorAction Stop
            Write-Log INFO "Daily backup of the server list saved: $today"
        }
        $cutoff = (Get-Date).Date.AddDays(-$days)
        Get-ChildItem -LiteralPath $folder -Filter 'servers_*.json' -ErrorAction SilentlyContinue |
            Where-Object { $_.LastWriteTime -lt $cutoff } |
            ForEach-Object {
                Remove-Item -LiteralPath $_.FullName -Force -ErrorAction SilentlyContinue
                Write-Log DEBUG "Old backup removed: $($_.Name)"
            }
    } catch {
        Write-Log WARN "Daily backup of the server list failed: $(Format-ErrorDetail $_)"
    }
}

# -----------------------------------------------------------------------------------------
# Write-ConnectionRecord
# The shared connection record: one line per connection, appended to connections.log in
# the SERVER LIST folder (so with a shared list, the whole team's connections end up in
# one place), for example:
#   2026-12-04 08:30:12 | AD\morgan.ray | PC-0042 | RDP | File Server | fs01.contoso.local | admin
# $Kind is RDP, SSH, WEB or SFTP. Only names, addresses and the connection type are
# written - never passwords.
# Turned on/off with "Record every connection in connections.log" in Settings (on by default). Kept to about 5 MB:
# a bigger file is renamed to connections.log.1 and a new one started.
# Several people may write at the same moment, so a busy file is retried a few times.
# People with read-only access cannot write it; that is expected and only noted in the
# DEBUG log.
# -----------------------------------------------------------------------------------------
function Write-ConnectionRecord($Server, [string]$Kind, [string]$Address, [string]$Extra = '') {
    if (-not $state.Settings.AuditLog) { return }
    $file = Join-Path (Split-Path -Parent $ServersFile) 'connections.log'
    $line = (@((Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), "$env:USERDOMAIN\$env:USERNAME", $env:COMPUTERNAME,
               $Kind, $Server.Name, $Address, $Extra) -join ' | ').TrimEnd(' |')
    for ($try = 1; $try -le 5; $try++) {
        try {
            if ((Test-Path -LiteralPath $file) -and (Get-Item -LiteralPath $file).Length -gt 5MB) {
                Move-Item -LiteralPath $file -Destination "$file.1" -Force -ErrorAction Stop
            }
            [System.IO.File]::AppendAllText($file, $line + [Environment]::NewLine)
            return
        } catch [System.UnauthorizedAccessException] {
            Write-Log DEBUG "Connection record not written (no write access to $file)"
            return
        } catch {
            if ($try -eq 5) { Write-Log DEBUG "Connection record not written: $($_.Exception.Message)"; return }
            Start-Sleep -Milliseconds 150
        }
    }
}

# -----------------------------------------------------------------------------------------
# Update-ReadOnlyState
# Works out whether this user can change the server list: Test-FolderWritable tries to
# write a small temporary file in the server list folder. If that fails (e.g. read-only
# access to a shared folder), $state.ReadOnly is set and Add / Edit / Remove / Import are
# greyed out with a READ-ONLY tag in the toolbar (see Update-Selection), while connecting
# keeps working. Checked at start-up and whenever the server list folder changes; a save
# that fails with "access denied" also switches read-only mode on (Update-ServerFile).
# -----------------------------------------------------------------------------------------
function Update-ReadOnlyState {
    $problem = Test-FolderWritable (Split-Path -Parent $ServersFile)
    $state.ReadOnly = [bool]$problem
    if ($state.ReadOnly) { Write-Log INFO "Server list is read-only for this user: $problem" }
    Update-Selection   # greys out / re-enables the buttons and shows / hides the READ-ONLY tag
}

# -----------------------------------------------------------------------------------------
# Import-Servers
# Loads the server list from servers.json ($ServersFile - the folder chosen in Settings, or
# the default) into $state.Servers, at start-up and when Settings switches to another list.
#   - First run (no file yet): two example servers are created and saved, so the window
#     does not look empty.
#   - Each server gets its personal "last connected" time (Merge-ConnectionHistory).
#   - Servers from an older list without an Id: the file is saved once through
#     Update-ServerFile so every server keeps the same Id from now on. If that save fails
#     (e.g. the user has read-only access to a shared list), the app carries on with
#     temporary Ids and logs a warning.
#   - Unreadable file: a copy is kept as servers.json.unreadable-<date-time> before carrying
#     on with an empty list, because the next save would otherwise overwrite the original.
# -----------------------------------------------------------------------------------------
function Import-Servers {
    $state.Servers.Clear()
    if (Test-Path -LiteralPath $ServersFile) {
        try {
            $state.FileStamp = Get-FileStamp $ServersFile
            $loaded = Read-ServerFile
            $script:HistoryChanged = $false
            foreach ($srv in $loaded) { Merge-ConnectionHistory $srv; Merge-PersonalData $srv; $state.Servers.Add($srv) }
            if ($script:HistoryChanged) { Save-History }
            Write-Log INFO "Loaded $($state.Servers.Count) server(s) from $ServersFile"

            if ($state.MissingIds -gt 0) {
                try {
                    [void](Update-ServerFile -Description "giving $($state.MissingIds) server(s) a permanent Id" -Change { param($list) 'save' })
                } catch {
                    Write-Log WARN "Could not save permanent server Ids (read-only list?): $(Format-ErrorDetail $_)"
                }
            }
        } catch {
            $readError = $_
            Write-Log ERROR "Could not read the server list $ServersFile : $(Format-ErrorDetail $readError)"
            # A corrupt or hand-edited file should not crash the app, so it carries on with an
            # empty list. But a later save could overwrite servers.json and lose everything in
            # it. So the unreadable file is first copied to servers.json.unreadable-<date-time>
            # in the same folder, where it can be repaired (it is plain text) or sent in for help.
            $backupNote = ''
            try {
                $backup = "$ServersFile.unreadable-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
                Copy-Item -LiteralPath $ServersFile -Destination $backup -ErrorAction Stop
                Write-Log WARN "Unreadable server list copied to $backup"
                $backupNote = "`n`nA copy of the file was saved as:`n$backup"
            } catch {
                Write-Log ERROR "Could not copy the unreadable server list: $(Format-ErrorDetail $_)"
                $backupNote = "`n`nWARNING: a backup copy could not be made. Close the app and copy servers.json somewhere safe before adding servers."
            }
            [System.Windows.MessageBox]::Show(
                "Could not read the server list:`n$($readError.Exception.Message)$backupNote`n`nThe app will start with an empty list.",
                'RDP Launcher', 'OK', 'Warning') | Out-Null
        }
    } else {
        # First run: a couple of examples so the layout makes sense. Delete them any time.
        $state.Servers.Add((New-ServerObject 'Domain Controller' 'dc01.contoso.local' '10.0.0.10' 'Examples' 'Example entry - edit or remove me' ''))
        $state.Servers.Add((New-ServerObject 'File Server'       'fs01.contoso.local' '10.0.0.20' 'Examples' '' ''))
        Save-Servers
        Write-Log INFO "First run: no server list found, created $ServersFile with 2 example servers"
    }
}

# -----------------------------------------------------------------------------------------
# Import-Settings
# Loads user preferences from settings.json. Starts from a set of defaults, then overwrites
# each default with the saved value if one exists. This means:
#   - new settings added in a future version get their default automatically, and
#   - old settings that no longer exist (e.g. the removed ClearCachedCreds) are ignored.
# -----------------------------------------------------------------------------------------
function Import-Settings {
    $s = [ordered]@{
        Username         = ''       # e.g. CONTOSO\jdoe - pre-filled in the Windows sign-in box
        SshUsername      = ''       # e.g. mray or root - used for Linux (SSH) servers in PuTTY
        SshLogEnabled    = $true    # $true = PuTTY writes a session transcript (see Get-SshLogPath)
        SshLogFolder     = ''       # where SSH transcripts go; blank = the default
        DataFolder       = ''       # where servers.json is kept; blank = the default ($AppDir)
        LogFolder        = ''       # where RDPLauncher.log is kept; blank = the default ($AppDir)
        PuttyPath        = ''       # full path to putty.exe once found or chosen (see Find-Putty)
        ConnectBy        = 'DNS'    # 'DNS' or 'IP' - which address to use when connecting
        FullScreen       = $true    # $true = full screen, $false = window of Width x Height
        Width            = 1600
        Height           = 900
        MultiMonitor     = $false   # $true = span all monitors (mstsc /multimon)
        WinScpPath       = ''       # full path to WinSCP.exe once found or chosen (see Find-WinScp)
        # --- Set in the Settings window (see Show-SettingsWindow) ---
        BackupDays       = 30       # daily copies of servers.json to keep (0 = no backups)
        AuditLog         = $true    # $true = record connections in connections.log (shared record)
        SshLogDays       = 90       # delete SSH transcripts older than this (0 = keep forever)
        SshCleanCopy     = $true    # $true = also save a plain-text .txt copy of each transcript
        AutoCheckMinutes = 5        # automatic status check interval (0 = off)
        CertWarnDays     = 30       # certificates expiring within this many days are shown amber
        CertCheckHours   = 6        # automatic certificate check interval in hours (0 = only at start-up)
        UpdateSource     = ''       # path of the master copy of this script to update from ('' = off)
        # --- Window layout, saved when the app closes (see Save-WindowLayout) ---
        WindowLeft       = $null
        WindowTop        = $null
        WindowWidth      = $null
        WindowHeight     = $null
        WindowMaximized  = $false
        ColumnWidths     = ''       # widths of the list's columns: key=width, comma-separated (key = SortMemberPath)
        ColumnOrder      = ''       # the columns' keys in the order they are shown
        HiddenColumns    = ''       # keys of the columns the user has hidden
        GroupView        = $false   # $true = show the list in collapsible groups
        CollapsedGroups  = ''       # names of the collapsed groups, separated by |
        TrayIcon         = $true    # $true = show an icon in the notification area (system tray)
        MinimizeToTray   = $true    # $true = minimizing hides the window to the tray icon
        HotKey           = 'Ctrl+Alt+R'  # global hotkey that brings up the window ('' = off)
        AskToolCredentials = $true  # $true = Windows tools ask for an account and password (never saved)
        ShowClassicTools = $false   # $true = also offer the classic MMC tools (need RPC firewall rules)
        CaDays           = 60       # the CA view lists issued certificates expiring within this many days
        HealthDiskPercent = 10      # Health: a disk with less free space than this (%) needs attention
        HealthUptimeDays = 60       # Health: up for longer than this many days needs attention
        HealthPatchDays  = 45       # Health: newest update older than this many days needs attention
        # Health: Automatic services that are normally stopped (comma-separated, * allowed)
        HealthIgnoreServices = 'sppsvc, RemoteRegistry, gupdate*, edgeupdate*, GoogleUpdater*, MapsBroker, tiledatamodelsvc, CDPSvc, CDPUserSvc_*, OneSyncSvc_*, TrustedInstaller, ShellHWDetection, WbioSrvc, sedsvc, wuauserv, BITS, UsoSvc, DoSvc, WaaSMedicSvc, clr_optimization_*, NetTcpPortSharing, MSDTC, stisvc'
        SortPath         = ''       # the column the list was last sorted by ('' = default order)
        SortDirection    = ''       # 'Ascending' or 'Descending'
    }
    if (Test-Path $SettingsFile) {
        try {
            $saved = Get-Content -Path $SettingsFile -Raw | ConvertFrom-Json
            # @($s.Keys) takes a copy of the key list, because changing a hashtable while
            # looping directly over its Keys collection throws an error.
            foreach ($k in @($s.Keys)) { if ($null -ne $saved.$k) { $s[$k] = $saved.$k } }
        } catch {
            # Unreadable settings file: carry on with the defaults, but note it in the log.
            Write-Log WARN "Could not read $SettingsFile, using default settings: $(Format-ErrorDetail $_)"
        }
    }
    $state.Settings = $s
    # One DEBUG line with every setting (usernames and paths only - there is no password).
    Write-Log DEBUG ('Settings: ' + (($s.Keys | ForEach-Object { "$_=$($s[$_])" }) -join '; '))
}

# -----------------------------------------------------------------------------------------
# Save-Settings
# Writes settings.json. It starts from ALL the current settings ($state.Settings - including
# those set in the Settings window, the PuTTY/WinSCP locations and the window layout) and
# then takes the values shown in the connection panel, so no setting is ever lost just
# because it is not on screen. Called before every connection, when a panel option
# changes, from the Settings window, and when the window closes.
# Only the usernames, display preferences, PuTTY location, SSH log on/off and the chosen
# folders are written. There is no password field anywhere.
# -----------------------------------------------------------------------------------------
function Save-Settings {
    # Width/height come from free-text boxes, so parse them safely. Anything that is not a
    # number, or is too small to be useful, falls back to 1600 x 900.
    $w = 0; $h = 0
    [void][int]::TryParse($ui.txtWidth.Text, [ref]$w)
    [void][int]::TryParse($ui.txtHeight.Text, [ref]$h)

    # Start with a copy of every current setting... Only plain values (text, numbers,
    # true/false, empty) are kept: settings.json must never contain anything else, and an
    # object that slipped in by mistake (e.g. a window) would make the save fail.
    $s = [ordered]@{}
    foreach ($k in @($state.Settings.Keys)) {
        $v = $state.Settings[$k]
        if ($null -eq $v -or $v -is [string] -or $v -is [bool] -or $v -is [int] -or $v -is [long] -or $v -is [double] -or $v -is [decimal]) {
            $s[$k] = $v
        } else {
            Write-Log WARN "Setting '$k' was not saved: it holds a $($v.GetType().FullName), not a plain value"
        }
    }
    # ...then take the values shown in the connection panel.
    $s.Username      = $ui.txtUser.Text.Trim()
    $s.SshUsername   = $ui.txtSshUser.Text.Trim()
    $s.SshLogEnabled = [bool]$ui.chkSshLog.IsChecked
    $s.ConnectBy     = $(if ($ui.rbIp.IsChecked) { 'IP' } else { 'DNS' })
    $s.FullScreen    = [bool]$ui.rbFull.IsChecked
    $s.Width         = $(if ($w -ge 640) { $w } else { 1600 })
    $s.Height        = $(if ($h -ge 480) { $h } else { 900 })
    $s.MultiMonitor  = [bool]$ui.chkMulti.IsChecked

    $state.Settings = $s
    ConvertTo-Json -InputObject $s | Set-Content -Path $SettingsFile -Encoding UTF8
}

# -----------------------------------------------------------------------------------------
# Clear-SavedRdpPasswords
# Removes EVERY saved Remote Desktop password from Windows Credential Manager, so no RDP
# password is ever kept on this PC by the account running the launcher.
#
# Why: the Windows sign-in prompt that mstsc shows has a "Remember me" box. If it is
# ticked, Windows saves the password in Credential Manager as a "TERMSRV/<address>" entry
# (sometimes "TERMSRV/*" for all servers). The launcher cannot remove that box (that would
# need Group Policy, which is deliberately not touched), so instead it deletes whatever was
# saved:  when the launcher starts, right before every Remote Desktop connection, once a
# minute while the launcher is open, and when it closes.
#
# How:
#   1. "cmdkey /list" lists the saved credentials. Every line containing
#      "target=TERMSRV/..." is a saved Remote Desktop credential, whatever server it is for.
#      (Only that part of the line is matched, so it works in any Windows language.)
#      Saved passwords for an RD Gateway used by any server in the list (the Gateway
#      field) are included too: Windows saves those under the gateway's own name. The
#      gateway names come from the loaded list, so the very first clean-up at start-up
#      (before the list is read) only covers TERMSRV entries; the next one covers both.
#   2. Each one is deleted with "cmdkey /delete:TERMSRV/<address>".
#   3. The list is read again. Anything still there is retried using the full target name
#      shown by cmdkey (e.g. "LegacyGeneric:target=TERMSRV/server01"); anything that
#      still remains is logged as WARN.
# Removals are logged as INFO (with the server names, never the passwords - cmdkey does not
# show passwords) and shown in the status bar. When nothing was saved, nothing is logged,
# so the once-a-minute check does not fill the log.
#
# Limits: Credential Manager is per Windows account. This cleans the vault of the account
# running the launcher - which is the same account Remote Desktop runs as when started from
# the launcher. Passwords saved while using Remote Desktop directly under a DIFFERENT
# account (e.g. your normal, non-admin account) are in that account's vault and are not
# touched. Other kinds of saved credentials (file shares, web sites) are never touched.
# The username hints (registry UsernameHint) are not passwords and are left alone.
#
# $Reason is a short note for the log, e.g. 'start-up' or 'before connecting'.
# Returns the number of saved passwords removed.
# -----------------------------------------------------------------------------------------
function Clear-SavedRdpPasswords([string]$Reason) {
    $cmdkey = Join-Path $env:SystemRoot 'System32\cmdkey.exe'
    # RD Gateway names used in the server list: a password saved for a gateway is removed
    # too (it is stored under the gateway's own name rather than TERMSRV/...).
    $gateways = @($state.Servers | ForEach-Object { ([string]$_.Gateway).Trim() } | Where-Object { $_ } | Sort-Object -Unique)
    $getEntries = {
        foreach ($line in (& $cmdkey /list 2>&1)) {
            $text = [string]$line
            if (($text -match 'target=(TERMSRV/\S+)') -or
                (($text -match 'target=(\S+)') -and ($gateways -contains $Matches[1]))) {
                $short = $Matches[1]
                $full  = $(if ($text -match '^\s*[^:]+:\s*(\S.*)$') { $Matches[1].Trim() } else { $short })
                [pscustomobject]@{ Short = $short; Full = $full }
            }
        }
    }

    try {
        $entries = @(& $getEntries)
    } catch {
        Write-Log WARN "Could not list saved Remote Desktop passwords ($Reason): $(Format-ErrorDetail $_)"
        return 0
    }
    if ($entries.Count -eq 0) { Write-Log DEBUG "No saved Remote Desktop passwords found ($Reason)"; return 0 }

    foreach ($entry in $entries) {
        $out = & $cmdkey "/delete:$($entry.Short)" 2>&1
        Write-Log DEBUG ("cmdkey /delete:{0} -> {1}" -f $entry.Short, (($out | Out-String).Trim() -replace '\s+', ' '))
    }

    # Check again; retry anything left with its full target name.
    $left = @(& $getEntries)
    foreach ($entry in $left) {
        $out = & $cmdkey "/delete:$($entry.Full)" 2>&1
        Write-Log DEBUG ("cmdkey /delete:{0} -> {1}" -f $entry.Full, (($out | Out-String).Trim() -replace '\s+', ' '))
    }
    $stillThere = @(& $getEntries)

    $removedNames = @($entries | Where-Object { $stillThere.Short -notcontains $_.Short } | ForEach-Object { $_.Short })
    if ($removedNames.Count -gt 0) {
        Write-Log INFO ("Removed {0} saved Remote Desktop password(s) ({1}): {2}" -f $removedNames.Count, $Reason, ($removedNames -join ', '))
        try { Set-Status "Removed $($removedNames.Count) saved Remote Desktop password(s) - passwords are never kept." } catch { }
    }
    if ($stillThere.Count -gt 0) {
        Write-Log WARN ("Could not remove {0} saved Remote Desktop password(s) ({1}): {2}" -f $stillThere.Count, $Reason, (($stillThere | ForEach-Object { $_.Full }) -join ', '))
    }
    return $removedNames.Count
}

# -----------------------------------------------------------------------------------------
# Test-TcpPort
# Returns $true if something answers on the given TCP port within the timeout.
# Used by "Test a port..." in the right-click menu (Test-ServerPort). The status check
# (Start-StatusCheck) uses the same method - a TCP connection to the server's main port:
# 3389 for RDP, 22 for SSH, 443/80 for Web only, or the custom port (see Get-Port) - but
# starts many at once without waiting, so it has its own code. A web page on an RDP/SSH
# server is not tested separately; the status dot shows the main connection.
#
# Why not Test-NetConnection or ping?
#   - Test-NetConnection is slow (several seconds per host when it fails).
#   - Ping (ICMP) is often blocked by firewalls even when RDP/SSH works, and a server can
#     answer ping while RDP/SSH is down. Testing the actual service port is a better signal.
# BeginConnect + WaitOne lets us give up after $TimeoutMs instead of waiting for the
# default TCP timeout (about 20 seconds).
# -----------------------------------------------------------------------------------------
function Test-TcpPort([string]$HostName, [int]$Port, [int]$TimeoutMs = 1200) {
    if ([string]::IsNullOrWhiteSpace($HostName)) { return $false }
    $client = New-Object System.Net.Sockets.TcpClient
    try {
        $ar = $client.BeginConnect($HostName, $Port, $null, $null)
        if ($ar.AsyncWaitHandle.WaitOne($TimeoutMs)) { $client.EndConnect($ar); return $true }
        return $false
    } catch { return $false }       # DNS failure, connection refused, etc.
    finally { $client.Close() }     # always release the socket
}

# -----------------------------------------------------------------------------------------
# Test-SameDnsName
# Returns $true if two DNS names point at the same server name:
#   - exactly the same, ignoring upper/lower case and a trailing dot, or
#   - one is a short name and the other is the full name that starts with it, e.g.
#     "server01" and "server01.contoso.local". These are almost always the same machine,
#     so they are treated as a match (the warning says which form each one uses).
# -----------------------------------------------------------------------------------------
function Test-SameDnsName([string]$A, [string]$B) {
    # Note: PowerShell variable names ignore case, so new names ($first/$second) are used
    # for the cleaned-up values rather than $a/$b, which would be the same as $A/$B.
    $first = $A.Trim().TrimEnd('.'); $second = $B.Trim().TrimEnd('.')
    if (-not $first -or -not $second) { return $false }
    if ($first -eq $second) { return $true }             # -eq ignores case in PowerShell
    if (-not $first.Contains('.')  -and $second.StartsWith("$first.",  [StringComparison]::OrdinalIgnoreCase)) { return $true }
    if (-not $second.Contains('.') -and $first.StartsWith("$second.", [StringComparison]::OrdinalIgnoreCase)) { return $true }
    return $false
}

# -----------------------------------------------------------------------------------------
# Test-SameIp
# Returns $true if two IP addresses are the same. Both are read as real IP addresses first
# when possible, so differently written forms of the same IPv6 address still match.
# -----------------------------------------------------------------------------------------
function Test-SameIp([string]$A, [string]$B) {
    $first = $A.Trim(); $second = $B.Trim()
    if (-not $first -or -not $second) { return $false }
    $parsedFirst = $null; $parsedSecond = $null
    if ([System.Net.IPAddress]::TryParse($first, [ref]$parsedFirst) -and [System.Net.IPAddress]::TryParse($second, [ref]$parsedSecond)) {
        return $parsedFirst.Equals($parsedSecond)
    }
    return ($first -eq $second)
}

# -----------------------------------------------------------------------------------------
# Find-DuplicateServers
# Looks for existing servers that share a name, DNS name or IP address with the details
# given. This is the protection against adding the same server twice.
#   -Name / -DNS / -IP  the details to check. A blank value is not checked.
#   -Exclude            a server to leave out (the one being edited, so it does not match
#                       itself).
#   -In                 the servers to search; defaults to the whole server list. CSV import
#                       also passes the rows it has already accepted, so duplicates inside
#                       the file are caught too.
# Names are compared ignoring upper/lower case and surrounding spaces; DNS names with
# Test-SameDnsName; IPs with Test-SameIp.
# Outputs one object per matching server: @{ Server = <server>; Reasons = <list of text> },
# e.g. Reasons = 'same name', 'same IP address'. Wrap the call in @( ) to always get a list.
# -----------------------------------------------------------------------------------------
function Find-DuplicateServers {
    param([string]$Name, [string]$DNS, [string]$IP, $Exclude = $null, $In = $state.Servers)
    foreach ($other in $In) {
        if ($null -ne $Exclude -and [object]::ReferenceEquals($other, $Exclude)) { continue }
        $reasons = @()
        if ($Name.Trim() -and ([string]$other.Name).Trim() -eq $Name.Trim()) { $reasons += 'same name' }
        if ($DNS.Trim() -and $other.DNS -and (Test-SameDnsName $other.DNS $DNS)) {
            $reasons += $(if (([string]$other.DNS).Trim().TrimEnd('.') -eq $DNS.Trim().TrimEnd('.')) { 'same DNS name' }
                          else { "same server name ('$DNS' / '$($other.DNS)')" })
        }
        if ($IP.Trim() -and $other.IP -and (Test-SameIp $other.IP $IP)) { $reasons += 'same IP address' }
        if ($reasons) { [pscustomobject]@{ Server = $other; Reasons = $reasons } }
    }
}

# -----------------------------------------------------------------------------------------
# Format-DuplicateList
# Turns the output of Find-DuplicateServers into readable lines for a warning message, e.g.
#   - Domain Controller  (dc01.contoso.local, 10.0.0.10): same name, same IP address
# At most $Max servers are listed, followed by "...and N more" if there are others.
# -----------------------------------------------------------------------------------------
function Format-DuplicateList($Duplicates, [int]$Max = 8) {
    $list  = @($Duplicates)
    $lines = foreach ($d in ($list | Select-Object -First $Max)) {
        $addr = @($d.Server.DNS, $d.Server.IP) | Where-Object { $_ }
        "  - {0}  ({1}): {2}" -f $d.Server.Name, ($addr -join ', '), ($d.Reasons -join ', ')
    }
    if ($list.Count -gt $Max) { $lines += "  ...and $($list.Count - $Max) more" }
    return ($lines -join "`n")
}

# -----------------------------------------------------------------------------------------
# Resolve-NameFromIp
# Finds the DNS name for an IP address. Used by the Resolve button in the add/edit dialog
# when only the IP is filled in. Returns @{ Name = <name found>; Note = <text or $null> }
# and throws an error with a plain-English message if every method fails.
#
# Why this is more than one line:
#   A plain reverse DNS lookup needs a reverse (PTR) record for the IP. Many networks only
#   have the normal name -> IP (A) records, so the reverse lookup fails with "No such host
#   is known" even though the server is in DNS. "ping -a <ip>" can still show the name,
#   because Windows has other ways to find it (NetBIOS, LLMNR, its own DNS cache). Rather
#   than guess which of those works on a given PC, the script asks ping itself.
#   If none of the steps finds a name (no reverse record and the server does not answer
#   NetBIOS/LLMNR), the name cannot be found from the IP at all; the error message tells
#   the user to type the DNS name instead.
#
# Steps (each one only runs if the previous one found nothing):
#   1. Reverse DNS lookup. If a PTR record exists, use it. (Some .NET versions return the IP
#      itself instead of failing, so a "name" equal to the IP counts as a failure.)
#   2. ping -a: run "ping -a -n 1 -w 1000 <ip>" and read the name from its first line,
#      which looks like "Pinging server01.contoso.local [10.0.0.10] with 32 bytes...".
#      The name is the word just before "[<ip>]". Only that pattern is used, not the
#      surrounding words, so it works whatever language Windows is set to. When ping finds
#      no name, the line has no "[...]" part and nothing is taken. The name lookup happens
#      before ping sends anything, so this works even if the server blocks ping replies.
#      One ping with a 1 second timeout keeps the wait short.
#   3. NetBIOS: run "nbtstat -A <ip>", which asks the server for its NetBIOS name table, and
#      take the first name registered as type <00> (the computer name, e.g. SERVER01).
#      nbtstat is used from Sysnative when it exists: a 32-bit PowerShell on 64-bit Windows
#      cannot see System32\nbtstat.exe (Windows redirects it to SysWOW64, where there is no
#      nbtstat), and Sysnative is the way through to the real System32.
#   4. If the name found is a short name (no dots), look it up in DNS to get the full name
#      (FQDN), e.g. server01.contoso.local. The FQDN is used only if DNS says it points to
#      the same IP; otherwise the short name is kept and the note explains why.
# -----------------------------------------------------------------------------------------
function Resolve-NameFromIp([string]$Ip) {
    $tried = @()   # which methods were attempted, for the error message if all fail

    # Step 1: reverse DNS (PTR record)
    $tried += 'reverse DNS'
    try {
        $ptrName = [System.Net.Dns]::GetHostEntry($Ip).HostName
        if ($ptrName -and $ptrName -ne $Ip) {
            Write-Log DEBUG "Resolve $Ip : reverse DNS found $ptrName"
            return @{ Name = $ptrName; Note = $null }
        }
        Write-Log DEBUG "Resolve $Ip : reverse DNS returned no name"
    } catch {
        Write-Log DEBUG "Resolve $Ip : reverse DNS failed: $($_.Exception.Message)"
    }

    $name = $null
    $how  = $null

    # Step 2: ask ping, exactly like typing "ping -a <ip>"
    $tried += 'ping -a'
    $ping = Join-Path $env:SystemRoot 'System32\PING.EXE'
    if (Test-Path $ping) {
        $output  = & $ping -a -n 1 -w 1000 $Ip 2>$null
        $pattern = '(\S+)\s+\[' + [regex]::Escape($Ip) + '\]'
        foreach ($line in $output) {
            if ($line -match $pattern -and $Matches[1] -ne $Ip) { $name = $Matches[1]; $how = 'ping -a'; break }
        }
        Write-Log DEBUG ("Resolve $Ip : ping -a found {0}" -f $(if ($name) { $name } else { 'no name' }))
    }

    # Step 3: NetBIOS name request
    if (-not $name) {
        $tried += 'NetBIOS (nbtstat)'
        $nbtstat = Join-Path $env:SystemRoot 'Sysnative\nbtstat.exe'
        if (-not (Test-Path $nbtstat)) { $nbtstat = Join-Path $env:SystemRoot 'System32\nbtstat.exe' }
        if (Test-Path $nbtstat) {
            $output = & $nbtstat -A $Ip 2>$null
            foreach ($line in $output) {
                # Lines look like:   SERVER01       <00>  UNIQUE      Registered
                if ($line -match '^\s*([^\s<]+)\s*<00>') { $name = $Matches[1]; $how = 'NetBIOS'; break }
            }
            Write-Log DEBUG ("Resolve $Ip : NetBIOS found {0}" -f $(if ($name) { $name } else { 'no name' }))
        } else {
            Write-Log DEBUG "Resolve $Ip : nbtstat.exe not found, NetBIOS step skipped"
        }
    }

    if (-not $name) {
        Write-Log INFO "Resolve $Ip : no name found (tried: $($tried -join ', '))"
        throw ("No name could be found for $Ip (tried: {0}). Type the DNS name instead and click Resolve to fill in the IP." -f ($tried -join ', '))
    }

    $foundNote = "Found using $how, because DNS has no reverse record for $Ip."

    # Step 4: a full name (contains a dot) is used as it is; a short name is expanded via DNS.
    if ($name.Contains('.')) { return @{ Name = $name; Note = $foundNote } }
    try {
        $entry = [System.Net.Dns]::GetHostEntry($name)
        $ips   = @($entry.AddressList | ForEach-Object { $_.IPAddressToString })
        if ($ips -contains $Ip) { return @{ Name = $entry.HostName; Note = $foundNote } }
        return @{ Name = $name; Note = "$foundNote DNS points $($entry.HostName) to $($ips -join ', '), not $Ip, so only the short name was filled in. Check it is the right server." }
    } catch {
        return @{ Name = $name; Note = "$foundNote DNS has no record for $name, so only the short name was filled in." }
    }
}

# =========================================================================================
# 4. XAML - THE LOOK AND LAYOUT OF THE WINDOWS
# =========================================================================================
# XAML is XML that describes WPF windows. It is kept in here-strings (@' ... '@) so the
# whole tool stays in one .ps1 file. Single-quoted here-strings are used so PowerShell does
# not try to expand anything that looks like a $variable inside the markup.
#
# Controls that the PowerShell code needs to talk to have an x:Name="..." attribute.
# New-Window (further down) finds every x:Name and puts the control into a hashtable,
# so for example x:Name="btnConnect" becomes $ui.btnConnect in the code.
#
# Colours used throughout (dark theme):
#   #15171C  window background         #1D2027  panels / cards
#   #121419  input boxes               #323845 / #3A404D  borders and lines
#   #E6E9EF  main text                 #8C95A6  secondary text (labels)
#   #191C22  filter bar background     #454C5A  scroll bar thumb
#   #3B82F6  accent blue (main buttons, focus, RDP badge border)
#   #25406B  selected row / selected drop-down entry
#   #14B8A6 / #5EEAD4  teal (SSH badge)
#   #A855F7 / #D8B4FE  purple (WEB badge)        #93C5FD  light blue (web links)
#   #F59E0B / #FBBF24  amber (ADMIN badge, "checking")   #F87171  red (Remove, errors)

# -----------------------------------------------------------------------------------------
# Shared styles (used by both windows)
# This block is pasted into each window's <Window.Resources> wherever the placeholder
# __STYLES__ appears (see New-Window). Defining it once keeps both windows consistent.
# A style with x:Key must be applied by name (Style="{StaticResource Btn}"); a style without
# x:Key (e.g. TargetType="TextBox") applies automatically to every control of that type.
# -----------------------------------------------------------------------------------------
$Styles = @'
<!-- Named colour brushes (available for reuse in markup) -->
<SolidColorBrush x:Key="Bg"        Color="#15171C"/>
<SolidColorBrush x:Key="Panel"     Color="#1D2027"/>
<SolidColorBrush x:Key="Surface"   Color="#262A33"/>
<SolidColorBrush x:Key="Line"      Color="#323845"/>
<SolidColorBrush x:Key="Text"      Color="#E6E9EF"/>
<SolidColorBrush x:Key="Muted"     Color="#8C95A6"/>
<SolidColorBrush x:Key="Accent"    Color="#3B82F6"/>

<!-- Btn: the standard rounded button.
     The default Windows button template ignores custom colours on hover, so we replace the
     template with our own: a rounded border, plus an invisible white overlay (hl) that
     fades in slightly on hover and press. Because the overlay is white with low opacity,
     the same hover effect works on any button colour. -->
<Style x:Key="Btn" TargetType="Button">
    <Setter Property="Foreground" Value="#E6E9EF"/>
    <Setter Property="Background" Value="#2A2F39"/>
    <Setter Property="BorderBrush" Value="#3A404D"/>
    <Setter Property="Padding" Value="14,7"/>
    <Setter Property="Cursor" Value="Hand"/>
    <Setter Property="FocusVisualStyle" Value="{x:Null}"/>
    <Setter Property="Template">
        <Setter.Value>
            <ControlTemplate TargetType="Button">
                <Grid>
                    <Border Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                            BorderThickness="1" CornerRadius="6"/>
                    <Border x:Name="hl" Background="White" Opacity="0" CornerRadius="6"/>
                    <ContentPresenter Margin="{TemplateBinding Padding}" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                </Grid>
                <ControlTemplate.Triggers>
                    <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="hl" Property="Opacity" Value="0.07"/></Trigger>
                    <Trigger Property="IsPressed" Value="True"><Setter TargetName="hl" Property="Opacity" Value="0.14"/></Trigger>
                    <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.4"/></Trigger>
                </ControlTemplate.Triggers>
            </ControlTemplate>
        </Setter.Value>
    </Setter>
</Style>

<!-- AccentBtn: blue primary button (Add server, Connect, Save). Inherits everything from Btn. -->
<Style x:Key="AccentBtn" TargetType="Button" BasedOn="{StaticResource Btn}">
    <Setter Property="Background" Value="#3B82F6"/>
    <Setter Property="BorderBrush" Value="#3B82F6"/>
    <Setter Property="Foreground" Value="White"/>
    <Setter Property="FontWeight" Value="SemiBold"/>
</Style>

<!-- DangerBtn: normal button with red text, used for Remove. -->
<Style x:Key="DangerBtn" TargetType="Button" BasedOn="{StaticResource Btn}">
    <Setter Property="Foreground" Value="#F87171"/>
</Style>

<!-- All text boxes: dark, rounded, blue border while typing.
     PART_ContentHost is a required name: WPF puts the editable text inside it. -->
<Style TargetType="TextBox">
    <Setter Property="Background" Value="#121419"/>
    <Setter Property="Foreground" Value="#E6E9EF"/>
    <Setter Property="BorderBrush" Value="#3A404D"/>
    <Setter Property="CaretBrush" Value="#E6E9EF"/>
    <Setter Property="SelectionBrush" Value="#3B82F6"/>
    <Setter Property="Padding" Value="8,6"/>
    <Setter Property="Template">
        <Setter.Value>
            <ControlTemplate TargetType="TextBox">
                <Border x:Name="bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                        BorderThickness="1" CornerRadius="6">
                    <ScrollViewer x:Name="PART_ContentHost" Margin="{TemplateBinding Padding}" VerticalAlignment="Center"/>
                </Border>
                <ControlTemplate.Triggers>
                    <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="bd" Property="BorderBrush" Value="#3B82F6"/></Trigger>
                    <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.45"/></Trigger>
                </ControlTemplate.Triggers>
            </ControlTemplate>
        </Setter.Value>
    </Setter>
</Style>

<!-- Radio buttons and check boxes: only the text colour and spacing are changed. -->
<Style TargetType="RadioButton">
    <Setter Property="Foreground" Value="#E6E9EF"/>
    <Setter Property="Margin" Value="0,0,16,0"/>
    <Setter Property="Cursor" Value="Hand"/>
</Style>
<Style TargetType="CheckBox">
    <Setter Property="Foreground" Value="#E6E9EF"/>
    <Setter Property="Margin" Value="0,4,0,4"/>
    <Setter Property="Cursor" Value="Hand"/>
</Style>

<!-- Drop-down lists (ComboBox), used by the Group and Type filters and by the PROTOCOL
     box in the add/edit dialog.
     The standard Windows ComboBox is light grey and ignores dark colours, so it gets a full
     replacement template:
       - a ToggleButton that fills the whole box and draws the border and the small arrow;
         clicking it opens/closes the list (bound two-way to IsDropDownOpen),
       - a ContentPresenter that shows the currently selected item (SelectionBoxItem),
       - a Popup (PART_Popup, a required name) that holds the list of items. -->
<Style TargetType="ComboBox">
    <Setter Property="Foreground" Value="#E6E9EF"/>
    <Setter Property="Cursor" Value="Hand"/>
    <Setter Property="FocusVisualStyle" Value="{x:Null}"/>
    <Setter Property="Template">
        <Setter.Value>
            <ControlTemplate TargetType="ComboBox">
                <Grid>
                    <ToggleButton Focusable="False" ClickMode="Press"
                                  IsChecked="{Binding IsDropDownOpen, Mode=TwoWay, RelativeSource={RelativeSource TemplatedParent}}">
                        <ToggleButton.Template>
                            <ControlTemplate TargetType="ToggleButton">
                                <Border x:Name="cbd" Background="#121419" BorderBrush="#3A404D" BorderThickness="1" CornerRadius="6">
                                    <Path HorizontalAlignment="Right" VerticalAlignment="Center" Margin="0,0,11,0"
                                          Data="M0,0 L4,4 L8,0" Stroke="#8C95A6" StrokeThickness="1.5"/>
                                </Border>
                                <ControlTemplate.Triggers>
                                    <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="cbd" Property="BorderBrush" Value="#4B5363"/></Trigger>
                                    <Trigger Property="IsChecked" Value="True"><Setter TargetName="cbd" Property="BorderBrush" Value="#3B82F6"/></Trigger>
                                </ControlTemplate.Triggers>
                            </ControlTemplate>
                        </ToggleButton.Template>
                    </ToggleButton>
                    <ContentPresenter IsHitTestVisible="False" Margin="10,0,28,0" VerticalAlignment="Center"
                                      Content="{TemplateBinding SelectionBoxItem}"
                                      ContentTemplate="{TemplateBinding SelectionBoxItemTemplate}"/>
                    <Popup x:Name="PART_Popup" Placement="Bottom" AllowsTransparency="True" Focusable="False"
                           IsOpen="{TemplateBinding IsDropDownOpen}" PopupAnimation="Fade">
                        <Border Background="#1D2027" BorderBrush="#3A404D" BorderThickness="1" CornerRadius="6"
                                Margin="0,4,0,0" MaxHeight="320"
                                MinWidth="{Binding ActualWidth, RelativeSource={RelativeSource TemplatedParent}}">
                            <ScrollViewer VerticalScrollBarVisibility="Auto">
                                <ItemsPresenter Margin="4"/>
                            </ScrollViewer>
                        </Border>
                    </Popup>
                </Grid>
            </ControlTemplate>
        </Setter.Value>
    </Setter>
</Style>

<!-- Each entry in a drop-down list: grey on hover, blue when it is the selected one. -->
<Style TargetType="ComboBoxItem">
    <Setter Property="Foreground" Value="#E6E9EF"/>
    <Setter Property="Padding" Value="8,5"/>
    <Setter Property="Cursor" Value="Hand"/>
    <Setter Property="Template">
        <Setter.Value>
            <ControlTemplate TargetType="ComboBoxItem">
                <Border x:Name="ibd" Background="Transparent" CornerRadius="4" Padding="{TemplateBinding Padding}">
                    <ContentPresenter/>
                </Border>
                <ControlTemplate.Triggers>
                    <Trigger Property="IsHighlighted" Value="True"><Setter TargetName="ibd" Property="Background" Value="#2A2F39"/></Trigger>
                    <Trigger Property="IsSelected" Value="True"><Setter TargetName="ibd" Property="Background" Value="#25406B"/></Trigger>
                </ControlTemplate.Triggers>
            </ControlTemplate>
        </Setter.Value>
    </Setter>
</Style>

<!-- Scroll bars: 12 px wide and dark to match the theme (the Windows default is wider and light).
     The template keeps only the parts needed to scroll:
       - PART_Track (a required name) holds the draggable Thumb,
       - invisible RepeatButtons either side of the thumb, so clicking the empty part of the
         bar still jumps one page, like a normal scroll bar.
     The Style.Triggers section swaps in a horizontal version (with the left/right page
     commands) when the bar is horizontal, e.g. the one along the bottom of the server list.
     The vertical track uses IsDirectionReversed="True" so the top of the bar is the top of
     the list. -->
<Style x:Key="ScrollThumb" TargetType="Thumb">
    <Setter Property="Template">
        <Setter.Value>
            <ControlTemplate TargetType="Thumb">
                <Border x:Name="tbd" Background="#454C5A" CornerRadius="4"/>
                <ControlTemplate.Triggers>
                    <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="tbd" Property="Background" Value="#5A6272"/></Trigger>
                    <Trigger Property="IsDragging" Value="True"><Setter TargetName="tbd" Property="Background" Value="#6B7386"/></Trigger>
                </ControlTemplate.Triggers>
            </ControlTemplate>
        </Setter.Value>
    </Setter>
</Style>
<Style x:Key="ScrollPage" TargetType="RepeatButton">
    <Setter Property="Focusable" Value="False"/>
    <Setter Property="Template">
        <Setter.Value>
            <ControlTemplate TargetType="RepeatButton">
                <Border Background="Transparent"/>
            </ControlTemplate>
        </Setter.Value>
    </Setter>
</Style>
<Style TargetType="ScrollBar">
    <Setter Property="Width" Value="12"/>
    <Setter Property="MinWidth" Value="12"/>
    <Setter Property="Template">
        <Setter.Value>
            <ControlTemplate TargetType="ScrollBar">
                <Border Background="#16181D" CornerRadius="6">
                    <Track x:Name="PART_Track" IsDirectionReversed="True" Margin="2">
                        <Track.DecreaseRepeatButton>
                            <RepeatButton Style="{StaticResource ScrollPage}" Command="ScrollBar.PageUpCommand"/>
                        </Track.DecreaseRepeatButton>
                        <Track.Thumb>
                            <Thumb Style="{StaticResource ScrollThumb}"/>
                        </Track.Thumb>
                        <Track.IncreaseRepeatButton>
                            <RepeatButton Style="{StaticResource ScrollPage}" Command="ScrollBar.PageDownCommand"/>
                        </Track.IncreaseRepeatButton>
                    </Track>
                </Border>
            </ControlTemplate>
        </Setter.Value>
    </Setter>
    <Style.Triggers>
        <Trigger Property="Orientation" Value="Horizontal">
            <Setter Property="Width" Value="Auto"/>
            <Setter Property="MinWidth" Value="0"/>
            <Setter Property="Height" Value="12"/>
            <Setter Property="MinHeight" Value="12"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ScrollBar">
                        <Border Background="#16181D" CornerRadius="6">
                            <Track x:Name="PART_Track" Margin="2">
                                <Track.DecreaseRepeatButton>
                                    <RepeatButton Style="{StaticResource ScrollPage}" Command="ScrollBar.PageLeftCommand"/>
                                </Track.DecreaseRepeatButton>
                                <Track.Thumb>
                                    <Thumb Style="{StaticResource ScrollThumb}"/>
                                </Track.Thumb>
                                <Track.IncreaseRepeatButton>
                                    <RepeatButton Style="{StaticResource ScrollPage}" Command="ScrollBar.PageRightCommand"/>
                                </Track.IncreaseRepeatButton>
                            </Track>
                        </Border>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Trigger>
    </Style.Triggers>
</Style>

<!-- Label: the small grey UPPERCASE headings above each field. -->
<Style x:Key="Label" TargetType="TextBlock">
    <Setter Property="Foreground" Value="#8C95A6"/>
    <Setter Property="FontSize" Value="11.5"/>
    <Setter Property="FontWeight" Value="SemiBold"/>
    <Setter Property="Margin" Value="0,14,0,6"/>
</Style>

<!-- Tables (DataGrid): the server list and the certificate report.
     Column headers -->
<Style TargetType="DataGridColumnHeader">
    <Setter Property="Background" Value="#1D2027"/>
    <Setter Property="Foreground" Value="#8C95A6"/>
    <Setter Property="FontWeight" Value="SemiBold"/>
    <Setter Property="FontSize" Value="11.5"/>
    <Setter Property="Padding" Value="10,9"/>
    <Setter Property="BorderBrush" Value="#323845"/>
    <Setter Property="BorderThickness" Value="0,0,0,1"/>
</Style>

<!-- Rows: highlight on mouse hover -->
<Style TargetType="DataGridRow">
    <Setter Property="Cursor" Value="Hand"/>
    <Style.Triggers>
        <Trigger Property="IsMouseOver" Value="True"><Setter Property="Background" Value="#2A2F39"/></Trigger>
    </Style.Triggers>
</Style>

<!-- Cells: custom template so we can add padding and use our own selection colour (the
     default is the bright Windows highlight blue). -->
<Style TargetType="DataGridCell">
    <Setter Property="BorderThickness" Value="0"/>
    <Setter Property="FocusVisualStyle" Value="{x:Null}"/>
    <Setter Property="Template">
        <Setter.Value>
            <ControlTemplate TargetType="DataGridCell">
                <Border Background="{TemplateBinding Background}" Padding="10,0">
                    <ContentPresenter VerticalAlignment="Center"/>
                </Border>
            </ControlTemplate>
        </Setter.Value>
    </Setter>
    <Style.Triggers>
        <Trigger Property="IsSelected" Value="True">
            <Setter Property="Background" Value="#25406B"/>
            <Setter Property="Foreground" Value="White"/>
        </Trigger>
    </Style.Triggers>
</Style>
'@

# -----------------------------------------------------------------------------------------
# Main window
# Layout (a Grid with three rows):
#   Row 0  Header      - app title on the left; Settings, Open log folder, Import... and
#                        Export CSV on the right
#   Row 1  Body        - server list (left) and connection panel (right). The server list
#                        is: toolbar (Add/Edit/Remove, READ-ONLY tag ... search, Refresh,
#                        Check status), then a card holding the filter bar and the table.
#   Row 2  Status bar  - last action on the left; last status check time and server count
#                        on the right
# -----------------------------------------------------------------------------------------
$MainXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="RDP Launcher" Width="1200" Height="720" MinWidth="1000" MinHeight="520"
        WindowStartupLocation="CenterScreen" Background="#15171C" Foreground="#E6E9EF"
        FontFamily="Segoe UI" FontSize="13" UseLayoutRounding="True" SnapsToDevicePixels="True">
    <Window.Resources>
__STYLES__
        <!-- Converts true/false into Visible/Collapsed. Used by the TYPE column to show the
             RDP, SSH, WEB and ADMIN badges only when IsRdp, IsSsh, HasWeb or Admin is true. -->
        <BooleanToVisibilityConverter x:Key="B2V"/>

        <!-- ColumnMenu: the menu shown when a column header of the server list is
             right-clicked. Its entries (one tick-able entry per column, then "Reset
             columns") are built by Update-ColumnMenu each time it opens. Same dark look as
             the other menus, plus a tick (&#xE73E;, Segoe MDL2 Assets) for checked entries. -->
        <ContextMenu x:Key="ColumnMenu" Foreground="#E6E9EF">
            <ContextMenu.Template>
                <ControlTemplate TargetType="ContextMenu">
                    <Border Background="#1D2027" BorderBrush="#3A404D" BorderThickness="1" CornerRadius="6" Padding="4">
                        <StackPanel IsItemsHost="True"/>
                    </Border>
                </ControlTemplate>
            </ContextMenu.Template>
            <ContextMenu.Resources>
                <Style TargetType="MenuItem">
                    <Setter Property="Foreground" Value="#E6E9EF"/>
                    <Setter Property="StaysOpenOnClick" Value="True"/>
                    <Setter Property="Template">
                        <Setter.Value>
                            <ControlTemplate TargetType="MenuItem">
                                <Border x:Name="mbd" Background="Transparent" CornerRadius="4" Padding="8,6" MinWidth="200">
                                    <Grid>
                                        <Grid.ColumnDefinitions>
                                            <ColumnDefinition Width="24"/>
                                            <ColumnDefinition Width="*"/>
                                        </Grid.ColumnDefinitions>
                                        <TextBlock x:Name="tick" Text="&#xE73E;" FontFamily="Segoe MDL2 Assets" Foreground="#3B82F6"
                                                   VerticalAlignment="Center" Visibility="Hidden"/>
                                        <ContentPresenter Grid.Column="1" ContentSource="Header" VerticalAlignment="Center"/>
                                    </Grid>
                                </Border>
                                <ControlTemplate.Triggers>
                                    <Trigger Property="IsChecked" Value="True"><Setter TargetName="tick" Property="Visibility" Value="Visible"/></Trigger>
                                    <Trigger Property="IsHighlighted" Value="True"><Setter TargetName="mbd" Property="Background" Value="#2A2F39"/></Trigger>
                                    <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.4"/></Trigger>
                                </ControlTemplate.Triggers>
                            </ControlTemplate>
                        </Setter.Value>
                    </Setter>
                </Style>
                <Style x:Key="ColumnMenuSep" TargetType="Separator">
                    <Setter Property="Template">
                        <Setter.Value>
                            <ControlTemplate TargetType="Separator">
                                <Border Height="1" Background="#323845" Margin="6,4"/>
                            </ControlTemplate>
                        </Setter.Value>
                    </Setter>
                </Style>
            </ContextMenu.Resources>
        </ContextMenu>

        <!-- GroupExpander: the header of each group in the Groups view - a full-width bar
             with an arrow (&#xE76C; pointing right when collapsed, &#xE70D; pointing down
             when expanded, Segoe MDL2 Assets), the group name and the count. Clicking it
             collapses or expands the group. -->
        <Style x:Key="GroupExpander" TargetType="Expander">
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Expander">
                        <DockPanel>
                            <ToggleButton DockPanel.Dock="Top" Cursor="Hand" Focusable="False"
                                          IsChecked="{Binding IsExpanded, RelativeSource={RelativeSource TemplatedParent}, Mode=TwoWay}"
                                          Content="{TemplateBinding Header}">
                                <ToggleButton.Template>
                                    <ControlTemplate TargetType="ToggleButton">
                                        <Border x:Name="gbd" Background="#191C22" BorderBrush="#323845" BorderThickness="0,0,0,1" Padding="10,7">
                                            <StackPanel Orientation="Horizontal">
                                                <TextBlock x:Name="arrow" Text="&#xE76C;" FontFamily="Segoe MDL2 Assets" FontSize="10"
                                                           Foreground="#8C95A6" VerticalAlignment="Center" Margin="0,0,10,0"/>
                                                <ContentPresenter VerticalAlignment="Center"/>
                                            </StackPanel>
                                        </Border>
                                        <ControlTemplate.Triggers>
                                            <Trigger Property="IsChecked" Value="True"><Setter TargetName="arrow" Property="Text" Value="&#xE70D;"/></Trigger>
                                            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="gbd" Property="Background" Value="#22262E"/></Trigger>
                                        </ControlTemplate.Triggers>
                                    </ControlTemplate>
                                </ToggleButton.Template>
                            </ToggleButton>
                            <ContentPresenter x:Name="body" Visibility="Collapsed"/>
                        </DockPanel>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsExpanded" Value="True"><Setter TargetName="body" Property="Visibility" Value="Visible"/></Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <!-- ListHeader: the server list's column headers - the shared header style (in
             $Styles) plus the column menu on right-click. -->
        <Style x:Key="ListHeader" TargetType="DataGridColumnHeader" BasedOn="{StaticResource {x:Type DataGridColumnHeader}}">
            <Setter Property="ContextMenu" Value="{StaticResource ColumnMenu}"/>
            <Setter Property="ToolTip" Value="Click to sort, drag to move, right-click to show or hide columns"/>
        </Style>

    </Window.Resources>

    <Grid>
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <!-- ============================ Header ============================ -->
        <Border Grid.Row="0" Background="#1D2027" BorderBrush="#323845" BorderThickness="0,0,0,1" Padding="22,14">
            <Grid>
                <!-- App icon (a small monitor drawn with two rectangles) and title -->
                <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                    <Border Width="34" Height="34" CornerRadius="8" Background="#3B82F6" Margin="0,0,12,0">
                        <Grid Margin="8">
                            <Rectangle Stroke="White" StrokeThickness="2" RadiusX="2" RadiusY="2" Height="13" VerticalAlignment="Top"/>
                            <Rectangle Fill="White" Height="2" Width="8" VerticalAlignment="Bottom"/>
                        </Grid>
                    </Border>
                    <StackPanel VerticalAlignment="Center">
                        <TextBlock Text="RDP Launcher" FontSize="18" FontWeight="SemiBold"/>
                        <TextBlock Text="Remote Desktop and SSH connection manager" Foreground="#8C95A6" FontSize="12"/>
                    </StackPanel>
                </StackPanel>

                <!-- Health, DNS check, Certificates, Settings, Open log folder, Import... and Export CSV live in the top-right of the header.
                     They are used rarely, so keeping them out of the main toolbar leaves the
                     toolbar for everyday actions (add, edit, remove, search, check status). -->
                <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Center">
                    <Button x:Name="btnHealth" Style="{StaticResource Btn}" Content="Health" Margin="0,0,8,0"
                            ToolTip="Uptime, pending reboots, low disks, stopped services and last update of every Windows server"/>
                    <Button x:Name="btnDnsCheck" Style="{StaticResource Btn}" Content="DNS check" Margin="0,0,8,0"
                            ToolTip="Compare every server's saved DNS name and IP with DNS (forward and reverse records)"/>
                    <Button x:Name="btnCerts" Style="{StaticResource Btn}" Content="Certificates" Margin="0,0,8,0"
                            ToolTip="Every certificate found, soonest expiry first, with export to CSV"/>
                    <Button x:Name="btnSettings" Style="{StaticResource Btn}" Content="Settings" Margin="0,0,8,0"
                            ToolTip="Choose where the server list, the application log and the SSH session logs are kept"/>
                    <Button x:Name="btnOpenLog" Style="{StaticResource Btn}" Content="Open log folder" Margin="0,0,8,0"
                            ToolTip="Open the folder with RDPLauncher.log (activity and errors), servers.json and settings.json"/>
                    <!-- Import...: clicking opens this small menu (see the btnImport handler in
                         section 7). It has its own dark menu template, a copy of the one used by
                         the server list's right-click menu, because a menu does not pick up
                         styles from elsewhere in the window. -->
                    <Button x:Name="btnImport" Style="{StaticResource Btn}" Content="Import..." Margin="0,0,8,0"
                            ToolTip="Add servers from a CSV file, a Remote Desktop Connection Manager file (.rdg) or Active Directory">
                        <Button.ContextMenu>
                            <ContextMenu x:Name="ctxImport" Foreground="#E6E9EF">
                                <ContextMenu.Template>
                                    <ControlTemplate TargetType="ContextMenu">
                                        <Border Background="#1D2027" BorderBrush="#3A404D" BorderThickness="1" CornerRadius="6" Padding="4">
                                            <StackPanel IsItemsHost="True"/>
                                        </Border>
                                    </ControlTemplate>
                                </ContextMenu.Template>
                                <ContextMenu.Resources>
                                    <Style TargetType="MenuItem">
                                        <Setter Property="Foreground" Value="#E6E9EF"/>
                                        <Setter Property="Template">
                                            <Setter.Value>
                                                <ControlTemplate TargetType="MenuItem">
                                                    <Border x:Name="mbd" Background="Transparent" CornerRadius="4" Padding="10,6" MinWidth="260">
                                                        <ContentPresenter ContentSource="Header" VerticalAlignment="Center"/>
                                                    </Border>
                                                    <ControlTemplate.Triggers>
                                                        <Trigger Property="IsHighlighted" Value="True"><Setter TargetName="mbd" Property="Background" Value="#2A2F39"/></Trigger>
                                                        <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.4"/></Trigger>
                                                    </ControlTemplate.Triggers>
                                                </ControlTemplate>
                                            </Setter.Value>
                                        </Setter>
                                    </Style>
                                </ContextMenu.Resources>
                                <MenuItem x:Name="mnuImportCsv" Header="From a CSV file..."/>
                                <MenuItem x:Name="mnuImportRdg" Header="From Remote Desktop Connection Manager (.rdg)..."/>
                                <MenuItem x:Name="mnuImportAd"  Header="From Active Directory..."/>
                                <MenuItem x:Name="mnuDiscover"  Header="Discover devices (network scan, DNS, DHCP, vCenter)..."/>
                            </ContextMenu>
                        </Button.ContextMenu>
                    </Button>
                    <Button x:Name="btnExport" Style="{StaticResource Btn}" Content="Export CSV"
                            ToolTip="Save the whole server list to a CSV file"/>
                </StackPanel>
            </Grid>
        </Border>

        <!-- ============================= Body ============================= -->
        <!-- Three columns: server list (stretches), an 18px gap, connection panel (fixed 310px) -->
        <Grid Grid.Row="1" Margin="22,18,22,12">
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="18"/>
                <ColumnDefinition Width="310"/>
            </Grid.ColumnDefinitions>

            <!-- ======================= Server list ======================= -->
            <Grid Grid.Column="0">
                <Grid.RowDefinitions>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="*"/>
                </Grid.RowDefinitions>

                <!-- Toolbar: Add/Edit/Remove on the left; search box, Refresh and Check status
                     on the right. In a DockPanel, items docked Right are placed from the right
                     edge inwards, so Check status (first in the markup) ends up furthest right,
                     then Refresh, then the search box. -->
                <DockPanel Grid.Row="0" Margin="0,0,0,12" LastChildFill="False">
                    <Button x:Name="btnAdd"    Style="{StaticResource AccentBtn}" Content="+  Add server" Margin="0,0,8,0" DockPanel.Dock="Left"/>
                    <Button x:Name="btnEdit"   Style="{StaticResource Btn}"       Content="Edit"          Margin="0,0,8,0" DockPanel.Dock="Left"/>
                    <Button x:Name="btnRemove" Style="{StaticResource DangerBtn}" Content="Remove"        Margin="0,0,8,0" DockPanel.Dock="Left"/>
                    <!-- Shown when this user cannot change the server list (see Update-ReadOnlyState). -->
                    <Border x:Name="bdgReadOnly" DockPanel.Dock="Left" Visibility="Collapsed" VerticalAlignment="Center"
                            Background="#3A2A12" BorderBrush="#F59E0B" BorderThickness="1" CornerRadius="4" Padding="8,3"
                            ToolTip="You do not have write access to the server list folder. You can connect, but not add, edit, remove or import.">
                        <TextBlock Text="READ-ONLY" FontSize="11" FontWeight="Bold" Foreground="#FBBF24"/>
                    </Border>
                    <Button x:Name="btnCheck"  Style="{StaticResource Btn}" Content="Check status" DockPanel.Dock="Right"
                            ToolTip="Test whether each server in the list is reachable (F5)"/>
                    <Button x:Name="btnRefresh" Style="{StaticResource Btn}" Content="Refresh" DockPanel.Dock="Right" Margin="0,0,8,0"
                            ToolTip="Reload the server list now (Ctrl+R). It also reloads by itself within about 10 seconds when someone else changes it."/>

                    <!-- Search box: looks for the text in the name, DNS name, IP, group, notes
                         and web path. Pressing Enter in it is "quick connect" (Invoke-QuickConnect):
                         it connects to the match, or to the typed address if nothing matches.
                         WPF text boxes have no built-in placeholder text, so a grey TextBlock
                         (txtSearchHint) is laid on top and hidden as soon as the user types
                         (see Update-Hints). IsHitTestVisible="False" lets clicks pass through
                         the hint to the text box underneath.
                         The magnifying glass (&#xE721; in the Segoe MDL2 Assets font) sits in its
                         own column to the LEFT of the box, not inside it, so typed text starts
                         at the left edge of the box like any other text box. (Until 2.1 the
                         icon was laid inside the box with a 30 px left padding, which made the
                         text start part-way across and looked like blank space.) -->
                    <Grid DockPanel.Dock="Right" Width="270" Margin="0,0,8,0">
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="Auto"/>
                            <ColumnDefinition Width="*"/>
                        </Grid.ColumnDefinitions>
                        <TextBlock Grid.Column="0" Text="&#xE721;" FontFamily="Segoe MDL2 Assets" Foreground="#8C95A6"
                                   Margin="0,0,8,0" VerticalAlignment="Center"/>
                        <TextBox x:Name="txtSearch" Grid.Column="1" ToolTip="Search all fields (Ctrl+F). Press Enter to connect (quick connect)."/>
                        <TextBlock x:Name="txtSearchHint" Grid.Column="1" Text="Search, or address + Enter" Foreground="#646C7B"
                                   Margin="10,0,0,0" VerticalAlignment="Center" IsHitTestVisible="False"/>
                    </Grid>
                </DockPanel>

                <!-- The list card: a filter bar on top, the server table below it. -->
                <Border Grid.Row="1" Background="#1D2027" BorderBrush="#323845" BorderThickness="1" CornerRadius="8">
                    <Grid>
                        <Grid.RowDefinitions>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="*"/>
                        </Grid.RowDefinitions>

                        <!-- ==================== Filter bar ==================== -->
                        <!-- One filter per column. Name, DNS name and IP are type-to-filter boxes
                             ("contains" matching, so "10.0.1." finds a whole subnet). Group and
                             Type are drop-down lists; their items are filled in by the code
                             (Update-GroupFilter and the start-up section). All filters combine
                             with each other and with the search box. Last connected and Notes
                             have no filter of their own; the search box covers notes.
                             Each text filter has a grey placeholder (hint...) like the search box.
                             Sizing: the three text boxes have NO fixed Height. They size
                             themselves from the font plus the TextBox style's padding, the same as
                             the search box, and that sets the height of this row. The drop-downs
                             and the Clear button have no Height either, so they stretch to match.
                             Do not add Height="..." to these text boxes: a fixed height smaller
                             than the font needs (which depends on the PC's display scaling) cuts
                             the typed text off at the top and bottom. -->
                        <Border Grid.Row="0" Background="#191C22" BorderBrush="#323845" BorderThickness="0,0,0,1"
                                CornerRadius="8,8,0,0" Padding="10">
                            <Grid>
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="8"/>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="8"/>
                                    <ColumnDefinition Width="0.8*"/>
                                    <ColumnDefinition Width="8"/>
                                    <ColumnDefinition Width="0.9*"/>
                                    <ColumnDefinition Width="8"/>
                                    <ColumnDefinition Width="0.9*"/>
                                    <ColumnDefinition Width="8"/>
                                    <ColumnDefinition Width="Auto"/>
                                    <ColumnDefinition Width="12"/>
                                    <ColumnDefinition Width="Auto"/>
                                </Grid.ColumnDefinitions>

                                <Grid Grid.Column="0">
                                    <TextBox x:Name="txtFName" ToolTip="Show servers whose name contains this text"/>
                                    <TextBlock x:Name="hintFName" Text="Name" Foreground="#646C7B" Margin="10,0,0,0"
                                               VerticalAlignment="Center" IsHitTestVisible="False"/>
                                </Grid>
                                <Grid Grid.Column="2">
                                    <TextBox x:Name="txtFDns" ToolTip="Show servers whose DNS name contains this text"/>
                                    <TextBlock x:Name="hintFDns" Text="DNS name" Foreground="#646C7B" Margin="10,0,0,0"
                                               VerticalAlignment="Center" IsHitTestVisible="False"/>
                                </Grid>
                                <Grid Grid.Column="4">
                                    <TextBox x:Name="txtFIp" ToolTip="Show servers whose IP address contains this text, e.g. 10.0.1."/>
                                    <TextBlock x:Name="hintFIp" Text="IP address" Foreground="#646C7B" Margin="10,0,0,0"
                                               VerticalAlignment="Center" IsHitTestVisible="False"/>
                                </Grid>
                                <ComboBox x:Name="cbGroup" Grid.Column="6" ToolTip="Show only one group"/>
                                <ComboBox x:Name="cbType"  Grid.Column="8" ToolTip="Show only Windows (RDP), Linux (SSH), Web-only servers, or servers with a web page"/>
                                <Button x:Name="btnClearFilters" Grid.Column="10" Style="{StaticResource Btn}" Content="Clear"
                                        Padding="12,0" ToolTip="Clear all filters and the search box"/>
                                <!-- Groups view on/off (remembered). See Set-GridSort. -->
                                <CheckBox x:Name="chkGroupView" Grid.Column="12" Content="Groups" VerticalAlignment="Center" Margin="0"
                                          ToolTip="Show the servers under collapsible group headings"/>
                            </Grid>
                        </Border>

                        <!-- The server table. IsReadOnly: servers are edited through the dialog,
                             not by typing into cells. Each column's Binding names a property of
                             the server objects made by New-ServerObject.
                             Horizontal scrolling: every column has a fixed width in pixels (none use
                             "*", which would stretch to fill the space). When the columns add up to
                             more than the width of the list, a scroll bar appears along the bottom
                             (HorizontalScrollBarVisibility="Auto"). On a wide or maximised window
                             where every column fits, there is nothing to scroll, so no bar is shown
                             and the space to the right of NOTES is simply left empty.
                             Total width of all columns: about 1,380 px. Columns can also be resized
                             by dragging the header edges, which can make the bar appear or go away;
                             the widths are remembered (Save-WindowLayout).
                             Do not change NOTES back to Width="*": a stretching column fills all
                             the spare space and stops the list from ever needing to scroll.
                             FrozenColumnCount="3" keeps the status dot, favorite star and NAME
                             column in place while scrolling sideways, so you always know which row
                             you are on.
                             SelectionMode="Extended" allows several rows to be selected with
                             Ctrl+click / Shift+click (connect or remove several at once).
                             Columns: drag a header to move a column (CanUserReorderColumns);
                             right-click a header to show or hide columns (ListHeader /
                             ColumnMenu above, Update-ColumnMenu). The status dot, star and NAME
                             cannot be moved (CanUserReorder="False") and stay first.
                             Every column has a SortMemberPath; it is also the column's key
                             for saving its width, position and visibility (Save-WindowLayout). -->
                        <DataGrid x:Name="gridServers" Grid.Row="1" AutoGenerateColumns="False" IsReadOnly="True"
                                  SelectionMode="Extended" SelectionUnit="FullRow" CanUserAddRows="False"
                                  CanUserDeleteRows="False" CanUserResizeRows="False" CanUserReorderColumns="True"
                                  ColumnHeaderStyle="{StaticResource ListHeader}"
                                  HeadersVisibility="Column" GridLinesVisibility="None"
                                  HorizontalScrollBarVisibility="Auto" VerticalScrollBarVisibility="Auto"
                                  FrozenColumnCount="3"
                                  Background="Transparent" BorderThickness="0" Foreground="#E6E9EF"
                                  RowBackground="#1D2027" AlternatingRowBackground="#20242B"
                                  RowHeight="36" Margin="1">
                            <!-- Right-click menu for a server. Right-clicking a row selects it first
                                 (unless it is already part of a multiple selection - see the
                                 PreviewMouseRightButtonDown handler), then this menu shows every
                                 action for that server. Entries that do not apply are greyed
                                 out or hidden, and the first entry's text changes to match the
                                 server's type (see Update-ContextMenu). The InputGestureText values
                                 are only labels showing the keyboard shortcuts; the shortcuts
                                 themselves are handled in section 7.
                                 The menu gets its own dark template and styles here because the
                                 standard Windows menu is light and ignores dark colours. -->
                            <DataGrid.ContextMenu>
                                <ContextMenu x:Name="ctxServer" Foreground="#E6E9EF">
                                    <ContextMenu.Template>
                                        <ControlTemplate TargetType="ContextMenu">
                                            <Border Background="#1D2027" BorderBrush="#3A404D" BorderThickness="1"
                                                    CornerRadius="6" Padding="4">
                                                <StackPanel IsItemsHost="True"/>
                                            </Border>
                                        </ControlTemplate>
                                    </ContextMenu.Template>
                                    <ContextMenu.Resources>
                                        <Style TargetType="MenuItem">
                                            <Setter Property="Foreground" Value="#E6E9EF"/>
                                            <Setter Property="Template">
                                                <Setter.Value>
                                                    <ControlTemplate TargetType="MenuItem">
                                                        <Border x:Name="mbd" Background="Transparent" CornerRadius="4" Padding="10,6" MinWidth="230">
                                                            <Grid>
                                                                <Grid.ColumnDefinitions>
                                                                    <ColumnDefinition Width="*"/>
                                                                    <ColumnDefinition Width="Auto"/>
                                                                </Grid.ColumnDefinitions>
                                                                <ContentPresenter ContentSource="Header" VerticalAlignment="Center"/>
                                                                <TextBlock Grid.Column="1" Text="{TemplateBinding InputGestureText}"
                                                                           Foreground="#8C95A6" Margin="24,0,0,0" VerticalAlignment="Center"/>
                                                            </Grid>
                                                        </Border>
                                                        <ControlTemplate.Triggers>
                                                            <Trigger Property="IsHighlighted" Value="True"><Setter TargetName="mbd" Property="Background" Value="#2A2F39"/></Trigger>
                                                            <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.4"/></Trigger>
                                                        </ControlTemplate.Triggers>
                                                    </ControlTemplate>
                                                </Setter.Value>
                                            </Setter>
                                        </Style>
                                        <Style x:Key="MenuSep" TargetType="Separator">
                                            <Setter Property="Template">
                                                <Setter.Value>
                                                    <ControlTemplate TargetType="Separator">
                                                        <Border Height="1" Background="#323845" Margin="6,4"/>
                                                    </ControlTemplate>
                                                </Setter.Value>
                                            </Setter>
                                        </Style>
                                    </ContextMenu.Resources>
                                    <MenuItem x:Name="mnuConnect" Header="Connect" InputGestureText="Enter"/>
                                    <MenuItem x:Name="mnuOpenWeb" Header="Open web page" InputGestureText="Ctrl+Enter"/>
                                    <!-- Servers with a management controller (iDRAC, iLO...) -->
                                    <MenuItem x:Name="mnuMgmtWeb" Header="Open management controller"/>
                                    <MenuItem x:Name="mnuMgmtSsh" Header="SSH to management controller"/>
                                    <!-- Linux (SSH) servers only -->
                                    <MenuItem x:Name="mnuWinScp"  Header="Open files with WinSCP (SFTP)"/>
                                    <MenuItem x:Name="mnuFavorite" Header="Add to favorites" InputGestureText="Ctrl+D"/>
                                    <!-- Windows (RDP) servers only: Windows admin tools, run as YOUR
                                         Windows account (see Invoke-WindowsTool). -->
                                    <Separator x:Name="sepWinTools" Style="{StaticResource MenuSep}"/>
                                    <MenuItem x:Name="mnuShare"    Header="Browse the C$ share"/>
                                    <MenuItem x:Name="mnuServices" Header="Services"/>
                                    <MenuItem x:Name="mnuEvents"   Header="Event log"/>
                                    <!-- Classic MMC tools (RPC): only with Settings "Show the classic MMC tools". -->
                                    <MenuItem x:Name="mnuCompMgmt"        Header="Computer Management (classic)"/>
                                    <MenuItem x:Name="mnuServicesClassic" Header="Services console (classic)"/>
                                    <MenuItem x:Name="mnuEventsClassic"   Header="Event Viewer (classic)"/>
                                    <MenuItem x:Name="mnuPsRemote" Header="PowerShell remote session"/>
                                    <MenuItem x:Name="mnuServerInfo" Header="Server info"/>
                                    <MenuItem x:Name="mnuShadow"     Header="Shadow a session..."/>
                                    <MenuItem x:Name="mnuServerCerts" Header="Server certificates"/>
                                    <!-- Every server -->
                                    <Separator Style="{StaticResource MenuSep}"/>
                                    <MenuItem x:Name="mnuPing"     Header="Ping continuously (ping -t)"/>
                                    <MenuItem x:Name="mnuTestPort" Header="Test a port..."/>
                                    <Separator Style="{StaticResource MenuSep}"/>
                                    <MenuItem x:Name="mnuCopyUrl" Header="Copy web link"/>
                                    <MenuItem x:Name="mnuCopyDns" Header="Copy DNS name"/>
                                    <MenuItem x:Name="mnuCopyIp"  Header="Copy IP address"/>
                                    <Separator Style="{StaticResource MenuSep}"/>
                                    <MenuItem x:Name="mnuEdit"   Header="Edit..." InputGestureText="F2"/>
                                    <MenuItem x:Name="mnuRemove" Header="Remove" InputGestureText="Delete"/>
                                </ContextMenu>
                            </DataGrid.ContextMenu>
                            <!-- Groups view (the "Groups" switch in the filter bar, see Set-GridSort):
                                 the rows are grouped by GroupLabel and each group gets a header
                                 that collapses or expands it: an arrow, the group name and the
                                 number of servers. Which groups are collapsed is remembered
                                 (Set-GroupExpansion). When the switch is off there are no groups
                                 and this has no effect. -->
                            <DataGrid.GroupStyle>
                                <GroupStyle>
                                    <GroupStyle.ContainerStyle>
                                        <Style TargetType="GroupItem">
                                            <Setter Property="Template">
                                                <Setter.Value>
                                                    <ControlTemplate TargetType="GroupItem">
                                                        <Expander IsExpanded="True" Style="{StaticResource GroupExpander}">
                                                            <Expander.Header>
                                                                <StackPanel Orientation="Horizontal">
                                                                    <TextBlock Text="{Binding Name}" FontWeight="SemiBold" Foreground="#E6E9EF"/>
                                                                    <TextBlock Text="{Binding ItemCount, StringFormat='({0})'}" Foreground="#8C95A6" Margin="8,0,0,0"/>
                                                                </StackPanel>
                                                            </Expander.Header>
                                                            <ItemsPresenter/>
                                                        </Expander>
                                                    </ControlTemplate>
                                                </Setter.Value>
                                            </Setter>
                                        </Style>
                                    </GroupStyle.ContainerStyle>
                                </GroupStyle>
                            </DataGrid.GroupStyle>
                            <DataGrid.Columns>
                                <!-- Status dot: colour comes from StatusColor, tooltip from Status -->
                                <DataGridTemplateColumn Header="" Width="30" CanUserSort="False" CanUserResize="False" CanUserReorder="False" SortMemberPath="Status">
                                    <DataGridTemplateColumn.CellTemplate>
                                        <DataTemplate>
                                            <Ellipse Width="9" Height="9" Fill="{Binding StatusColor}" ToolTip="{Binding Status}"/>
                                        </DataTemplate>
                                    </DataGridTemplateColumn.CellTemplate>
                                </DataGridTemplateColumn>
                                <!-- Favorite star (personal - see Switch-Favorite). &#xE735; is the
                                     filled star in Segoe MDL2 Assets. The header shows the same star
                                     (in place of the word, which is too wide) with a tooltip.
                                     Width 40: every cell has 10 px padding on each side (see the
                                     DataGridCell style), so a narrower column squashes the star.
                                     Clicking this header sorts by favorite; favorites are always
                                     kept at the top anyway. -->
                                <DataGridTemplateColumn Width="40" CanUserResize="False" CanUserReorder="False" SortMemberPath="IsFavorite">
                                    <DataGridTemplateColumn.Header>
                                        <TextBlock Text="&#xE735;" FontFamily="Segoe MDL2 Assets" FontSize="12" Foreground="#FBBF24"
                                                   ToolTip="Favorites (Ctrl+D to add or remove)"/>
                                    </DataGridTemplateColumn.Header>
                                    <DataGridTemplateColumn.CellTemplate>
                                        <DataTemplate>
                                            <TextBlock Text="&#xE735;" FontFamily="Segoe MDL2 Assets" FontSize="12" Foreground="#FBBF24"
                                                       HorizontalAlignment="Left" VerticalAlignment="Center" ToolTip="Favorite (Ctrl+D)"
                                                       Visibility="{Binding IsFavorite, Converter={StaticResource B2V}}"/>
                                        </DataTemplate>
                                    </DataGridTemplateColumn.CellTemplate>
                                </DataGridTemplateColumn>
                                <DataGridTextColumn Header="NAME"           Binding="{Binding Name}"          Width="180" FontWeight="SemiBold" CanUserReorder="False" SortMemberPath="Name"/>
                                <DataGridTextColumn Header="DNS NAME"       Binding="{Binding DNS}"           Width="220" SortMemberPath="DNS"/>
                                <DataGridTextColumn Header="IP ADDRESS"     Binding="{Binding IP}"            Width="130" SortMemberPath="IP"/>
                                <DataGridTextColumn Header="GROUP"          Binding="{Binding Group}"         Width="120" SortMemberPath="Group"/>
                                <!-- TYPE badges. Each server shows its main type - a blue RDP badge
                                     (Windows) or a teal SSH badge (Linux) - plus a purple WEB badge
                                     if it has a web page (Web-only servers show just WEB), plus an
                                     amber ADMIN badge when its Admin flag is true. Example: an ESXi
                                     host shows "SSH WEB". Each badge is shown or hidden by binding its
                                     Visibility to a true/false property (IsRdp, IsSsh, HasWeb, Admin)
                                     through the B2V converter. SortMemberPath sorts the column by Type. -->
                                <DataGridTemplateColumn Header="TYPE" Width="160" SortMemberPath="Type">
                                    <DataGridTemplateColumn.CellTemplate>
                                        <DataTemplate>
                                            <StackPanel Orientation="Horizontal">
                                                <Border Background="#172A46" BorderBrush="#3B82F6" BorderThickness="1" CornerRadius="4"
                                                        Padding="6,1" Margin="0,0,4,0"
                                                        Visibility="{Binding IsRdp, Converter={StaticResource B2V}}"
                                                        ToolTip="Windows - opens Remote Desktop">
                                                    <TextBlock Text="RDP" FontSize="10" FontWeight="Bold" Foreground="#93C5FD"/>
                                                </Border>
                                                <Border Background="#0F3330" BorderBrush="#14B8A6" BorderThickness="1" CornerRadius="4"
                                                        Padding="6,1" Margin="0,0,4,0"
                                                        Visibility="{Binding IsSsh, Converter={StaticResource B2V}}"
                                                        ToolTip="Linux - opens PuTTY (SSH)">
                                                    <TextBlock Text="SSH" FontSize="10" FontWeight="Bold" Foreground="#5EEAD4"/>
                                                </Border>
                                                <Border Background="#2A1E45" BorderBrush="#A855F7" BorderThickness="1" CornerRadius="4"
                                                        Padding="6,1" Margin="0,0,4,0"
                                                        Visibility="{Binding HasWeb, Converter={StaticResource B2V}}"
                                                        ToolTip="Has a web page - Ctrl+Enter or right-click to open it">
                                                    <TextBlock Text="WEB" FontSize="10" FontWeight="Bold" Foreground="#D8B4FE"/>
                                                </Border>
                                                <Border Background="#3A2A12" BorderBrush="#F59E0B" BorderThickness="1" CornerRadius="4"
                                                        Padding="6,1"
                                                        Visibility="{Binding Admin, Converter={StaticResource B2V}}"
                                                        ToolTip="Connects with /admin">
                                                    <TextBlock Text="ADMIN" FontSize="10" FontWeight="Bold" Foreground="#FBBF24"/>
                                                </Border>
                                            </StackPanel>
                                        </DataTemplate>
                                    </DataGridTemplateColumn.CellTemplate>
                                </DataGridTemplateColumn>
                                <!-- CERT: days until the soonest certificate on this server expires,
                                     coloured (red: expired or 7 days or less, amber: within the
                                     warning days, green: fine, grey "error": none could be read).
                                     Hover for every port's details. Empty when the server has no
                                     https web page and no certificate ports. Sorting puts the
                                     soonest expiry first. See Set-CertDisplay. -->
                                <DataGridTemplateColumn Header="CERT" Width="90" SortMemberPath="CertSort">
                                    <DataGridTemplateColumn.CellTemplate>
                                        <DataTemplate>
                                            <TextBlock Text="{Binding CertText}" Foreground="{Binding CertColor}" FontWeight="SemiBold"
                                                       ToolTip="{Binding CertTip}"/>
                                        </DataTemplate>
                                    </DataGridTemplateColumn.CellTemplate>
                                </DataGridTemplateColumn>
                                <!-- MGMT: the management controller (iDRAC, iLO...), coloured by the
                                     status check (green reachable, red not, grey not checked).
                                     Hover for its address. Empty when there is none. -->
                                <DataGridTemplateColumn Header="MGMT" Width="80" SortMemberPath="MgmtText">
                                    <DataGridTemplateColumn.CellTemplate>
                                        <DataTemplate>
                                            <TextBlock Text="{Binding MgmtText}" Foreground="{Binding MgmtColor}" FontWeight="SemiBold"
                                                       ToolTip="{Binding MgmtTip}"/>
                                        </DataTemplate>
                                    </DataGridTemplateColumn.CellTemplate>
                                </DataGridTemplateColumn>
                                <DataGridTextColumn Header="LAST CONNECTED" Binding="{Binding LastConnected}" Width="140" SortMemberPath="LastConnected"/>
                                <!-- NOTES: shows NotesPreview (the notes squeezed onto one line, see
                                     Update-ServerDerived) because rows have a fixed height. Text that
                                     does not fit ends with "...", and hovering shows the full notes
                                     (NotesTip, which is $null when there are no notes so that no
                                     empty tooltip appears). Sorting uses the real Notes text. -->
                                <DataGridTextColumn Header="NOTES" Binding="{Binding NotesPreview}" Width="260"
                                                    SortMemberPath="Notes">
                                    <DataGridTextColumn.ElementStyle>
                                        <Style TargetType="TextBlock">
                                            <Setter Property="TextTrimming" Value="CharacterEllipsis"/>
                                            <Setter Property="Foreground" Value="#B4BCC8"/>
                                            <Setter Property="ToolTip" Value="{Binding NotesTip}"/>
                                        </Style>
                                    </DataGridTextColumn.ElementStyle>
                                </DataGridTextColumn>
                            </DataGrid.Columns>
                        </DataGrid>

                        <!-- Message shown over the table when it has no rows (empty list, or
                             nothing matches the search/filters). Shown/hidden by Update-Grid. -->
                        <StackPanel x:Name="pnlEmpty" Grid.Row="1" VerticalAlignment="Center" HorizontalAlignment="Center" Visibility="Collapsed">
                            <TextBlock Text="No servers to show" FontSize="15" FontWeight="SemiBold" HorizontalAlignment="Center"/>
                            <TextBlock Text="Add a server, or clear the search and filters." Foreground="#8C95A6" Margin="0,4,0,0" HorizontalAlignment="Center"/>
                        </StackPanel>
                    </Grid>
                </Border>
            </Grid>

            <!-- ==================== Connection panel ===================== -->
            <!-- A DockPanel keeps the preview text and Connect button pinned to the bottom,
                 while the settings above them (selected server, connect using, the Windows /
                 Linux options, web page and TOOLS) scroll if the window is short. -->
            <Border Grid.Column="2" Background="#1D2027" BorderBrush="#323845" BorderThickness="1" CornerRadius="8" Padding="18,6,18,18">
                <DockPanel LastChildFill="True">
                    <StackPanel DockPanel.Dock="Bottom">
                        <!-- One-line summary of what Connect will do (filled by Update-Preview) -->
                        <Border Background="#121419" CornerRadius="6" Padding="10,8" Margin="0,12,0,12">
                            <TextBlock x:Name="txtPreview" Foreground="#8C95A6" TextWrapping="Wrap" FontSize="12"/>
                        </Border>
                        <!-- &#xE8AF; is the "remote" glyph in the Segoe MDL2 Assets font.
                             txtConnectLabel reads "Connect", "Connect to N servers" when several
                             are selected, or "Open in browser" for Web-only servers (set by
                             Update-Selection). -->
                        <Button x:Name="btnConnect" Style="{StaticResource AccentBtn}" Height="42" FontSize="14">
                            <StackPanel Orientation="Horizontal">
                                <TextBlock Text="&#xE8AF;" FontFamily="Segoe MDL2 Assets" VerticalAlignment="Center" Margin="0,0,10,0"/>
                                <TextBlock x:Name="txtConnectLabel" Text="Connect" VerticalAlignment="Center"/>
                            </StackPanel>
                        </Button>
                    </StackPanel>

                    <ScrollViewer VerticalScrollBarVisibility="Auto">
                        <StackPanel>
                            <!-- Details of the highlighted server (filled by Update-Selection) -->
                            <TextBlock Style="{StaticResource Label}" Text="SELECTED SERVER"/>
                            <TextBlock x:Name="txtSelName" Text="None selected" FontSize="16" FontWeight="SemiBold" TextTrimming="CharacterEllipsis"/>
                            <TextBlock x:Name="txtSelDetail" Foreground="#8C95A6" TextWrapping="Wrap" Margin="0,3,0,0"/>

                            <!-- Which address to use (applies to every type, and to web links).
                                 GroupName makes the two radio buttons mutually exclusive. -->
                            <TextBlock Style="{StaticResource Label}" Text="CONNECT USING"/>
                            <StackPanel Orientation="Horizontal">
                                <RadioButton x:Name="rbDns" GroupName="by" Content="DNS name" IsChecked="True"/>
                                <RadioButton x:Name="rbIp"  GroupName="by" Content="IP address"/>
                            </StackPanel>

                            <!-- ===== Windows (RDP) options. Shown only when an RDP server is
                                 selected; hidden for SSH and Web-only servers (see Update-Selection). ===== -->
                            <StackPanel x:Name="pnlRdpOptions">
                                <!-- Username only. There is intentionally no password box. -->
                                <TextBlock Style="{StaticResource Label}" Text="WINDOWS USERNAME"/>
                                <TextBox x:Name="txtUser" ToolTip="e.g. CONTOSO\jdoe or jdoe@contoso.com"/>
                                <TextBlock Text="Saved for next time. A server with its own username (set in Edit) uses that instead. Passwords are never stored &#x2014; Windows asks for yours each time you connect."
                                           Foreground="#646C7B" FontSize="11" TextWrapping="Wrap" Margin="0,6,0,0"/>

                                <!-- Admin session switch. Set automatically from the selected
                                     server's Admin flag; can be changed for a single connection.
                                     With several servers selected it is not used: each one
                                     connects with its own Admin flag (see Connect-Selected). -->
                                <TextBlock Style="{StaticResource Label}" Text="SESSION"/>
                                <CheckBox x:Name="chkAdminSession" Content="Admin session  (mstsc /admin)">
                                    <CheckBox.ToolTip>Connects to the server's console/administrative session. Use this to manage RDS session hosts without taking a user license or being sent through the Connection Broker. Set by default from the server's settings; you can change it here for one connection.</CheckBox.ToolTip>
                                </CheckBox>

                                <!-- Display mode. The width/height boxes are only enabled when
                                     "Window" is chosen (see the rbFull / rbWin handlers). -->
                                <TextBlock Style="{StaticResource Label}" Text="DISPLAY"/>
                                <StackPanel Orientation="Horizontal">
                                    <RadioButton x:Name="rbFull" GroupName="disp" Content="Full screen" IsChecked="True"/>
                                    <RadioButton x:Name="rbWin"  GroupName="disp" Content="Window"/>
                                </StackPanel>
                                <StackPanel x:Name="pnlSize" Orientation="Horizontal" Margin="0,10,0,0">
                                    <TextBox x:Name="txtWidth" Width="80" HorizontalContentAlignment="Center"/>
                                    <TextBlock Text="&#x00D7;" Foreground="#8C95A6" VerticalAlignment="Center" Margin="8,0"/>
                                    <TextBox x:Name="txtHeight" Width="80" HorizontalContentAlignment="Center"/>
                                </StackPanel>
                                <CheckBox x:Name="chkMulti" Content="Use all my monitors" Margin="0,10,0,4"/>
                            </StackPanel>

                            <!-- ===== Linux (SSH) options: username and session log. Shown only
                                 when an SSH server is selected. Again there is intentionally no
                                 password box. ===== -->
                            <StackPanel x:Name="pnlSshOptions" Visibility="Collapsed">
                                <TextBlock Style="{StaticResource Label}" Text="SSH USERNAME"/>
                                <TextBox x:Name="txtSshUser" ToolTip="Your Linux login, e.g. mray or root. Leave blank and PuTTY will ask."/>
                                <TextBlock Text="Saved for next time. A server with its own username (set in Edit) uses that instead. PuTTY asks for your password each time (or uses your SSH key)."
                                           Foreground="#646C7B" FontSize="11" TextWrapping="Wrap" Margin="0,6,0,0"/>

                                <!-- SSH session log (transcript). When ticked, PuTTY writes everything
                                     shown in its window to host_date_SSH.log in the folder shown
                                     below (see Connect-Ssh and Get-SshLogPath). The setting applies to
                                     all SSH servers and is saved in settings.json. -->
                                <TextBlock Style="{StaticResource Label}" Text="SESSION LOG"/>
                                <CheckBox x:Name="chkSshLog" Content="Save a transcript of each SSH session"
                                          ToolTip="PuTTY records everything shown on screen to a log file: useful for config backups and a record of what was done."/>
                                <TextBlock x:Name="txtSshLogFolder" Foreground="#8C95A6" FontSize="11" TextWrapping="Wrap" Margin="0,4,0,0"/>
                                <StackPanel Orientation="Horizontal" Margin="0,8,0,0">
                                    <Button x:Name="btnSshLogFolder" Style="{StaticResource Btn}" Content="Change folder..." Margin="0,0,8,0"
                                            ToolTip="Choose where SSH session logs are saved"/>
                                    <Button x:Name="btnOpenSshLogs" Style="{StaticResource Btn}" Content="Open folder"
                                            ToolTip="Open the SSH session log folder in File Explorer"/>
                                </StackPanel>
                                <TextBlock Text="One file per server per day (host_date_SSH.log); later sessions that day are added to the end. Passwords are not shown on screen, so they are not recorded."
                                           Foreground="#646C7B" FontSize="11" TextWrapping="Wrap" Margin="0,6,0,0"/>
                            </StackPanel>

                            <!-- ===== Web page. Shown when the selected server has a web page
                                 (any type). The link text can be clicked to open it. For Web-only
                                 servers the Open button is hidden because Connect already opens
                                 the page; Copy link is always available. ===== -->
                            <StackPanel x:Name="pnlWebOptions" Visibility="Collapsed">
                                <TextBlock Style="{StaticResource Label}" Text="WEB PAGE"/>
                                <TextBlock x:Name="txtWebUrl" Foreground="#93C5FD" TextWrapping="Wrap" TextDecorations="Underline"
                                           Cursor="Hand" ToolTip="Click to open in your default browser"/>
                                <StackPanel Orientation="Horizontal" Margin="0,10,0,0">
                                    <Button x:Name="btnOpenWeb" Style="{StaticResource Btn}" Content="Open web page" Margin="0,0,8,0"
                                            ToolTip="Open in your default browser (Ctrl+Enter)"/>
                                    <Button x:Name="btnCopyUrl" Style="{StaticResource Btn}" Content="Copy link"
                                            ToolTip="Copy the link to the clipboard"/>
                                </StackPanel>
                                <TextBlock Text="The web page asks for its own login. A certificate warning on first visit is normal for devices such as ESXi with a self-signed certificate."
                                           Foreground="#646C7B" FontSize="11" TextWrapping="Wrap" Margin="0,6,0,0"/>
                            </StackPanel>

                            <!-- ===== Tools. The same tools as the right-click menu, as buttons, so
                                 they are one click away. Buttons that do not apply to the selected
                                 server's type are hidden (see Update-Selection): the Windows tools
                                 for Windows servers, WinSCP for Linux servers; Favorite, Ping and
                                 Test port for every server. A WrapPanel puts as many buttons on a
                                 line as fit and wraps the rest. With several servers selected,
                                 Favorite acts on all of them and the other tools on the first.
                                 The whole section is hidden when no server is selected. ===== -->
                            <StackPanel x:Name="pnlTools" Visibility="Collapsed">
                                <TextBlock Style="{StaticResource Label}" Text="TOOLS"/>
                                <WrapPanel>
                                    <!-- Management controller tools: only when the server has one; the
                                         text follows its type ("Open iDRAC", "SSH to iLO"...). -->
                                    <Button x:Name="btnToolMgmtWeb" Style="{StaticResource Btn}" Content="Open iDRAC" Margin="0,0,6,6"
                                            ToolTip="Open the management controller's web page (remote console, power, hardware logs)"/>
                                    <Button x:Name="btnToolMgmtSsh" Style="{StaticResource Btn}" Content="SSH to iDRAC" Margin="0,0,6,6"
                                            ToolTip="Open PuTTY to the management controller (racadm, SMASH CLP...)"/>
                                    <Button x:Name="btnToolFavorite" Style="{StaticResource Btn}" Content="Favorite" Margin="0,0,6,6"
                                            ToolTip="Add to / remove from your favorites (Ctrl+D)"/>
                                    <Button x:Name="btnToolShare"    Style="{StaticResource Btn}" Content="C$ share" Margin="0,0,6,6"
                                            ToolTip="Browse \\server\c$ in File Explorer"/>
                                    <Button x:Name="btnToolServices" Style="{StaticResource Btn}" Content="Services" Margin="0,0,6,6"
                                            ToolTip="List, start, stop and restart this server's services (over PowerShell remoting)"/>
                                    <Button x:Name="btnToolEvents"   Style="{StaticResource Btn}" Content="Event log" Margin="0,0,6,6"
                                            ToolTip="Read this server's event logs (over PowerShell remoting)"/>
                                    <!-- Classic MMC tool: needs RPC firewall rules on the server, so it is
                                         only shown when Settings "Show the classic MMC tools" is on. -->
                                    <Button x:Name="btnToolCompMgmt" Style="{StaticResource Btn}" Content="Computer Mgmt" Margin="0,0,6,6"
                                            ToolTip="Classic Computer Management (needs RPC firewall rules on the server)"/>
                                    <Button x:Name="btnToolPsRemote" Style="{StaticResource Btn}" Content="PowerShell" Margin="0,0,6,6"
                                            ToolTip="A PowerShell remote session (Enter-PSSession) on this server"/>
                                    <Button x:Name="btnToolInfo"     Style="{StaticResource Btn}" Content="Server info" Margin="0,0,6,6"
                                            ToolTip="Uptime, OS, memory, CPU and disk space, shown below"/>
                                    <Button x:Name="btnToolCerts"    Style="{StaticResource Btn}" Content="Server certs" Margin="0,0,6,6"
                                            ToolTip="Read the certificates installed on this server and show them in the Certificates window"/>
                                    <Button x:Name="btnToolShadow"   Style="{StaticResource Btn}" Content="Shadow..." Margin="0,0,6,6"
                                            ToolTip="View or control a user's Remote Desktop session on this server"/>
                                    <Button x:Name="btnToolWinScp"   Style="{StaticResource Btn}" Content="WinSCP (files)" Margin="0,0,6,6"
                                            ToolTip="Open the server's files in WinSCP (SFTP)"/>
                                    <Button x:Name="btnToolPing"     Style="{StaticResource Btn}" Content="Ping -t" Margin="0,0,6,6"
                                            ToolTip="Ping the server continuously in a command window (close it to stop)"/>
                                    <Button x:Name="btnToolTestPort" Style="{StaticResource Btn}" Content="Test port..." Margin="0,0,6,6"
                                            ToolTip="Check whether a TCP port answers on this server"/>
                                </WrapPanel>
                                <TextBlock Text="Windows tools ask for an account and password each time (never saved; Settings). Also on the right-click menu."
                                           Foreground="#646C7B" FontSize="11" TextWrapping="Wrap" Margin="0,2,0,0"/>
                            </StackPanel>

                            <!-- ===== Server info (filled by Get-ServerInfo / Update-ServerInfoPanel).
                                 Shown once "Server info" has been clicked for the selected server.
                                 Consolas (a fixed-width font) keeps the values lined up. ===== -->
                            <StackPanel x:Name="pnlServerInfo" Visibility="Collapsed">
                                <TextBlock Style="{StaticResource Label}" Text="SERVER INFO"/>
                                <Border Background="#121419" CornerRadius="6" Padding="10,8">
                                    <TextBlock x:Name="txtServerInfo" FontFamily="Consolas" FontSize="11.5" Foreground="#B4BCC8" TextWrapping="Wrap"/>
                                </Border>
                            </StackPanel>

                        </StackPanel>
                    </ScrollViewer>
                </DockPanel>
            </Border>
        </Grid>

        <!-- ========================== Status bar ========================== -->
        <Border Grid.Row="2" Background="#1D2027" BorderBrush="#323845" BorderThickness="0,1,0,0" Padding="22,7">
            <Grid>
                <TextBlock x:Name="txtStatus" Foreground="#8C95A6" FontSize="12" Text="Ready"/>
                <!-- Right-hand side: when the status dots were last checked (Start-StatusCheck),
                     then the server count. -->
                <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
                    <TextBlock x:Name="txtLastCheck" Foreground="#646C7B" FontSize="12" Margin="0,0,18,0"/>
                    <TextBlock x:Name="txtCount"  Foreground="#8C95A6" FontSize="12"/>
                </StackPanel>
            </Grid>
        </Border>
    </Grid>
</Window>
'@

# -----------------------------------------------------------------------------------------
# Add / edit dialog
# The same small window is used for both adding and editing a server. When editing (or
# saving a quick-connect address), Show-ServerDialog fills the boxes with the existing
# values; when editing it also changes the title.
# Sections from top to bottom: type, name, DNS name, IP (+ Resolve), group and port, your
# own username, the Windows options (admin session, RD Gateway) or the Linux options (SSH
# key file, jump host) - only the ones for the chosen type are shown - web page (protocol,
# port, path and a live preview of the link), notes. The content scrolls if the screen is
# too small.
# IsDefault="True" on Save means Enter presses Save; IsCancel="True" on Cancel means Esc
# closes the dialog without saving.
# -----------------------------------------------------------------------------------------
$DialogXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Server" Width="540" SizeToContent="Height" ResizeMode="NoResize"
        WindowStartupLocation="CenterOwner" ShowInTaskbar="False"
        Background="#1D2027" Foreground="#E6E9EF" FontFamily="Segoe UI" FontSize="13" UseLayoutRounding="True">
    <Window.Resources>
__STYLES__
    </Window.Resources>
    <!-- The dialog has grown tall, so its content scrolls on small screens (the window's
         maximum height is set from the screen size in Show-ServerDialog). -->
    <ScrollViewer VerticalScrollBarVisibility="Auto">
    <StackPanel Margin="24,18,24,22">
        <TextBlock x:Name="dlgTitle" Text="Add server" FontSize="18" FontWeight="SemiBold"/>

        <!-- Server type: the MAIN way to connect, i.e. what Connect / double-click / Enter do.
             Windows opens Remote Desktop, Linux opens PuTTY, Web only opens the browser.
             A Windows or Linux server can ALSO have a web page (see the web section below),
             so one entry covers e.g. an ESXi host reached by both SSH and its web page. -->
        <TextBlock Style="{StaticResource Label}" Text="TYPE  (main way to connect)"/>
        <StackPanel Orientation="Horizontal">
            <RadioButton x:Name="rbTypeRdp" GroupName="type" Content="Windows  (Remote Desktop)" IsChecked="True"/>
            <RadioButton x:Name="rbTypeSsh" GroupName="type" Content="Linux  (SSH / PuTTY)"/>
            <RadioButton x:Name="rbTypeWeb" GroupName="type" Content="Web only  (browser)"/>
        </StackPanel>

        <TextBlock Style="{StaticResource Label}" Text="DISPLAY NAME *"/>
        <TextBox x:Name="txtName"/>

        <TextBlock Style="{StaticResource Label}" Text="DNS NAME"/>
        <TextBox x:Name="txtDns" ToolTip="e.g. server01.contoso.local"/>

        <!-- IP box with a Resolve button beside it -->
        <TextBlock Style="{StaticResource Label}" Text="IP ADDRESS"/>
        <Grid>
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="Auto"/>
            </Grid.ColumnDefinitions>
            <TextBox x:Name="txtIp" Grid.Column="0" ToolTip="e.g. 10.0.0.15"/>
            <Button x:Name="btnResolve" Grid.Column="1" Style="{StaticResource Btn}" Content="Resolve" Margin="8,0,0,0"
                    ToolTip="Look up the IP from the DNS name, or the DNS name from the IP (uses ping -a and NetBIOS if there is no reverse DNS record)"/>
        </Grid>

        <!-- Group and optional port side by side. A blank port means the standard port
             for the type; lblPortHint shows which one and is updated when the type changes. -->
        <Grid>
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="12"/>
                <ColumnDefinition Width="120"/>
            </Grid.ColumnDefinitions>
            <StackPanel Grid.Column="0">
                <TextBlock Style="{StaticResource Label}" Text="GROUP"/>
                <TextBox x:Name="txtGroup" ToolTip="Optional, e.g. Production, Lab, Customer A"/>
            </StackPanel>
            <StackPanel Grid.Column="2">
                <TextBlock Style="{StaticResource Label}" Text="PORT"/>
                <TextBox x:Name="txtPort" ToolTip="Optional. Leave blank to use the standard port."/>
            </StackPanel>
        </Grid>
        <TextBlock x:Name="lblPortHint" Text="Leave port blank to use 3389." Foreground="#646C7B" FontSize="11"
                   HorizontalAlignment="Right" Margin="0,4,0,0"/>

        <!-- Your own username for this server. PERSONAL: saved in personal.json on this PC,
             never in the (possibly shared) server list. Overrides the default Windows or SSH
             username from the side panel for this server only. Hidden for Web-only servers
             (the web page asks for its own login). -->
        <StackPanel x:Name="pnlDlgUser">
            <TextBlock Style="{StaticResource Label}" Text="YOUR USERNAME FOR THIS SERVER  (optional - only on this PC)"/>
            <TextBox x:Name="txtMyUser" ToolTip="e.g. .\Administrator, OTHERDOMAIN\jdoe or root. Blank = use the username in the side panel."/>
        </StackPanel>

        <!-- ===== Windows (RDP) options - shown only for Windows servers ===== -->
        <StackPanel x:Name="pnlDlgRdp">
            <!-- Saved per server as the Admin flag. -->
            <CheckBox x:Name="chkAdmin" Content="Always connect as an admin session  (/admin)" Margin="0,14,0,0"
                      ToolTip="Use for RDS session hosts and other servers you sign in to for administration."/>
            <!-- RD Gateway (shared): passed to Remote Desktop as /g:<gateway>. -->
            <TextBlock Style="{StaticResource Label}" Text="RD GATEWAY  (optional)"/>
            <TextBox x:Name="txtGateway" ToolTip="e.g. rdgw.contoso.com - only if this server is reached through a Remote Desktop Gateway."/>
            <!-- Display (PERSONAL, personal.json): this server's own full screen / window
                 size, instead of the side panel's settings. Width and height are only used
                 for "Window". -->
            <TextBlock Style="{StaticResource Label}" Text="DISPLAY  (only on this PC)"/>
            <Grid>
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="8"/>
                    <ColumnDefinition Width="70"/>
                    <ColumnDefinition Width="16"/>
                    <ColumnDefinition Width="70"/>
                </Grid.ColumnDefinitions>
                <ComboBox x:Name="cbDisplay" Grid.Column="0"/>
                <TextBox x:Name="txtDispW" Grid.Column="2" ToolTip="Window width in pixels"/>
                <TextBlock Grid.Column="3" Text="x" VerticalAlignment="Center" HorizontalAlignment="Center" Foreground="#8C95A6"/>
                <TextBox x:Name="txtDispH" Grid.Column="4" ToolTip="Window height in pixels"/>
            </Grid>
        </StackPanel>

        <!-- ===== Linux (SSH) options - shown only for Linux servers ===== -->
        <StackPanel x:Name="pnlDlgSsh" Visibility="Collapsed">
            <!-- SSH key file (PERSONAL, personal.json): passed to PuTTY / WinSCP / plink. -->
            <TextBlock Style="{StaticResource Label}" Text="YOUR SSH KEY FILE  (optional - only on this PC)"/>
            <Grid>
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="Auto"/>
                </Grid.ColumnDefinitions>
                <TextBox x:Name="txtKeyFile" Grid.Column="0" ToolTip="A PuTTY private key (.ppk). Blank = password login, or a key loaded in Pageant."/>
                <Button x:Name="btnKeyFile" Grid.Column="1" Style="{StaticResource Btn}" Content="Browse..." Margin="8,0,0,0"/>
            </Grid>
            <!-- Jump host (shared): connect through this SSH server first. -->
            <TextBlock Style="{StaticResource Label}" Text="JUMP HOST  (optional)"/>
            <TextBox x:Name="txtJump" ToolTip="[user@]jumphost[:port] - an SSH server to go through first (a bastion)."/>
            <TextBlock Text="Only if this server can only be reached through another SSH server. Needs plink.exe (installed with PuTTY). The jump host login must use an SSH key (Pageant or the key file above), because it cannot ask for a password."
                       Foreground="#646C7B" FontSize="11" TextWrapping="Wrap" Margin="0,4,0,0"/>
        </StackPanel>

        <!-- ===== Web page =====
             chkWeb turns the web page on for a Windows or Linux server. For Web-only servers
             it is always on, so the check box is ticked and greyed out.
             Protocol, port and path build the link; lblWebUrl shows the finished link as you
             type, using the DNS name or IP according to "Connect using" in the main window
             (falling back to the other one if that box is empty).
             A complete link (https://...) pasted into the PATH box is split into its parts
             automatically when you leave the box (see Split-PastedUrl). -->
        <Border Background="#191C22" BorderBrush="#323845" BorderThickness="1" CornerRadius="6"
                Padding="12,4,12,12" Margin="0,14,0,0">
            <StackPanel>
                <CheckBox x:Name="chkWeb" Content="This server also has a web page  (e.g. ESXi, iDRAC, iLO, a switch)" Margin="0,8,0,0"/>
                <Grid x:Name="pnlWeb">
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="100"/>
                        <ColumnDefinition Width="10"/>
                        <ColumnDefinition Width="80"/>
                        <ColumnDefinition Width="10"/>
                        <ColumnDefinition Width="*"/>
                    </Grid.ColumnDefinitions>
                    <StackPanel Grid.Column="0">
                        <TextBlock Style="{StaticResource Label}" Text="PROTOCOL"/>
                        <ComboBox x:Name="cbWebScheme" ToolTip="https for almost everything; http only for old devices"/>
                    </StackPanel>
                    <StackPanel Grid.Column="2">
                        <TextBlock Style="{StaticResource Label}" Text="PORT"/>
                        <TextBox x:Name="txtWebPort" ToolTip="Optional. Blank = 443 for https, 80 for http."/>
                    </StackPanel>
                    <StackPanel Grid.Column="4">
                        <TextBlock Style="{StaticResource Label}" Text="PATH"/>
                        <TextBox x:Name="txtWebPath" ToolTip="Optional, e.g. /ui for ESXi. You can also paste a complete link here."/>
                    </StackPanel>
                </Grid>
                <TextBlock x:Name="lblWebUrl" Foreground="#93C5FD" FontSize="12" TextWrapping="Wrap" Margin="0,8,0,0"/>
            </StackPanel>
        </Border>

        <!-- Management controller (shared): iDRAC / iLO / XClarity / IPMI. Any server type.
             Gives the "Open <type>" and "SSH to <type>" tools, an entry in the MGMT column
             (checked with the status check) and a certificate check of its web page. -->
        <TextBlock Style="{StaticResource Label}" Text="MANAGEMENT CONTROLLER  (optional - iDRAC, iLO...)"/>
        <Grid>
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="130"/>
                <ColumnDefinition Width="8"/>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="8"/>
                <ColumnDefinition Width="70"/>
            </Grid.ColumnDefinitions>
            <ComboBox x:Name="cbMgmtType" Grid.Column="0"/>
            <TextBox x:Name="txtMgmtAddress" Grid.Column="2" ToolTip="The controller's DNS name or IP address. Blank = none."/>
            <TextBox x:Name="txtMgmtPort" Grid.Column="4" ToolTip="Its web page port. Blank = 443."/>
        </Grid>

        <!-- Extra ports whose TLS certificate should be checked for expiry (shared). The web
             page's port is always checked when the server has an https web page. -->
        <TextBlock Style="{StaticResource Label}" Text="CHECK CERTIFICATES ON PORTS  (optional)"/>
        <TextBox x:Name="txtCertPorts" ToolTip="Comma-separated, e.g. 636 (LDAPS), 8443, 3269. The https web page's certificate is always checked."/>

        <TextBlock Style="{StaticResource Label}" Text="NOTES"/>
        <TextBox x:Name="txtNotes" Height="64" AcceptsReturn="True" TextWrapping="Wrap" VerticalContentAlignment="Top"/>

        <!-- Validation / resolve errors appear here in red. Hidden until needed. -->
        <TextBlock x:Name="lblError" Foreground="#F87171" TextWrapping="Wrap" Margin="0,12,0,0" Visibility="Collapsed"/>

        <!-- Grey information line: for the Resolve button, "Looking up..." while it works and
             a note afterwards when the name was found without a reverse DNS record (by
             ping -a or NetBIOS, see Resolve-NameFromIp); also used by Split-PastedUrl when a
             pasted link points to a different address. Hidden until needed. -->
        <TextBlock x:Name="lblInfo" Foreground="#8C95A6" FontSize="12" TextWrapping="Wrap" Margin="0,12,0,0" Visibility="Collapsed"/>

        <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,20,0,0">
            <Button x:Name="btnCancel" Style="{StaticResource Btn}" Content="Cancel" Width="96" Margin="0,0,8,0" IsCancel="True"/>
            <Button x:Name="btnSave" Style="{StaticResource AccentBtn}" Content="Save" Width="96" IsDefault="True"/>
        </StackPanel>
    </StackPanel>
    </ScrollViewer>
</Window>
'@

# -----------------------------------------------------------------------------------------
# Settings window
# Opened with the "Settings" button in the header. Lets the user choose where the server
# list, the application log and the SSH session logs are kept. Each row has:
#   a text box   the folder path; can be typed or pasted (useful for \\server\share paths)
#   Browse...    pick a folder with the Windows folder picker
#   Default      put the default folder back in the box
#   Open         open the folder shown in the box in File Explorer
# The buttons of each row carry the row's setting name in their Tag ("DataFolder",
# "LogFolder" or "SshLogFolder"), so one handler per button type serves all three rows
# (see Show-SettingsWindow). Nothing changes until Save is clicked.
# -----------------------------------------------------------------------------------------
$SettingsXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Settings" Width="680" SizeToContent="Height" ResizeMode="NoResize"
        WindowStartupLocation="CenterOwner" ShowInTaskbar="False"
        Background="#1D2027" Foreground="#E6E9EF" FontFamily="Segoe UI" FontSize="13" UseLayoutRounding="True">
    <Window.Resources>
__STYLES__
    </Window.Resources>
    <!-- Scrolls on small screens (maximum height set in Show-SettingsWindow). -->
    <ScrollViewer VerticalScrollBarVisibility="Auto">
    <StackPanel Margin="24,18,24,22">
        <TextBlock Text="Settings" FontSize="18" FontWeight="SemiBold"/>
        <TextBlock Text="Choose where the app keeps its files and how it looks after them. Folders that do not exist yet are created. Nothing changes until you click Save."
                   Foreground="#8C95A6" TextWrapping="Wrap" Margin="0,4,0,0"/>

        <!-- ===== Server list (servers.json) ===== -->
        <TextBlock Style="{StaticResource Label}" Text="SERVER LIST FOLDER  (servers.json)"/>
        <Grid>
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="Auto"/>
                <ColumnDefinition Width="Auto"/>
                <ColumnDefinition Width="Auto"/>
            </Grid.ColumnDefinitions>
            <TextBox x:Name="txtDataFolder" Grid.Column="0"/>
            <Button Grid.Column="1" Tag="DataFolder" x:Name="btnBrowseData"  Style="{StaticResource Btn}" Content="Browse..." Margin="8,0,0,0"/>
            <Button Grid.Column="2" Tag="DataFolder" x:Name="btnDefaultData" Style="{StaticResource Btn}" Content="Default"   Margin="8,0,0,0"/>
            <Button Grid.Column="3" Tag="DataFolder" x:Name="btnOpenData"    Style="{StaticResource Btn}" Content="Open"      Margin="8,0,0,0"/>
        </Grid>
        <TextBlock x:Name="hintDataFolder" Foreground="#646C7B" FontSize="11" TextWrapping="Wrap" Margin="0,4,0,0"/>

        <!-- ===== Application log (RDPLauncher.log) ===== -->
        <TextBlock Style="{StaticResource Label}" Text="APPLICATION LOG FOLDER  (RDPLauncher.log)"/>
        <Grid>
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="Auto"/>
                <ColumnDefinition Width="Auto"/>
                <ColumnDefinition Width="Auto"/>
            </Grid.ColumnDefinitions>
            <TextBox x:Name="txtLogFolder" Grid.Column="0"/>
            <Button Grid.Column="1" Tag="LogFolder" x:Name="btnBrowseLog"  Style="{StaticResource Btn}" Content="Browse..." Margin="8,0,0,0"/>
            <Button Grid.Column="2" Tag="LogFolder" x:Name="btnDefaultLog" Style="{StaticResource Btn}" Content="Default"   Margin="8,0,0,0"/>
            <Button Grid.Column="3" Tag="LogFolder" x:Name="btnOpenAppLog" Style="{StaticResource Btn}" Content="Open"      Margin="8,0,0,0"/>
        </Grid>
        <TextBlock x:Name="hintLogFolder" Foreground="#646C7B" FontSize="11" TextWrapping="Wrap" Margin="0,4,0,0"/>

        <!-- ===== SSH session logs (transcripts) ===== -->
        <TextBlock Style="{StaticResource Label}" Text="SSH SESSION LOG FOLDER  (host_date_SSH.log)"/>
        <Grid>
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="Auto"/>
                <ColumnDefinition Width="Auto"/>
                <ColumnDefinition Width="Auto"/>
            </Grid.ColumnDefinitions>
            <TextBox x:Name="txtSshLogFolderSetting" Grid.Column="0"/>
            <Button Grid.Column="1" Tag="SshLogFolder" x:Name="btnBrowseSsh"  Style="{StaticResource Btn}" Content="Browse..." Margin="8,0,0,0"/>
            <Button Grid.Column="2" Tag="SshLogFolder" x:Name="btnDefaultSsh" Style="{StaticResource Btn}" Content="Default"   Margin="8,0,0,0"/>
            <Button Grid.Column="3" Tag="SshLogFolder" x:Name="btnOpenSsh"    Style="{StaticResource Btn}" Content="Open"      Margin="8,0,0,0"/>
        </Grid>
        <TextBlock x:Name="hintSshFolder" Foreground="#646C7B" FontSize="11" TextWrapping="Wrap" Margin="0,4,0,0"/>

        <!-- ===== SSH transcript housekeeping (see Update-SshTranscripts) ===== -->
        <StackPanel Orientation="Horizontal" Margin="0,10,0,0">
            <TextBlock Text="Delete SSH transcripts after" VerticalAlignment="Center"/>
            <TextBox x:Name="txtSshLogDays" Width="60" Margin="8,0,8,0"/>
            <TextBlock Text="days  (0 = keep forever)" VerticalAlignment="Center" Foreground="#8C95A6"/>
        </StackPanel>
        <CheckBox x:Name="chkSshCleanCopy" Margin="0,8,0,0"
                  Content="Also save a plain-text copy of each transcript (.txt, without terminal codes)"/>

        <!-- ===== Server list backups (see Save-DailyBackup / Restore-ServerBackup) ===== -->
        <TextBlock Style="{StaticResource Label}" Text="SERVER LIST BACKUPS  (Backups folder next to servers.json)"/>
        <StackPanel Orientation="Horizontal">
            <TextBlock Text="Keep a daily backup for" VerticalAlignment="Center"/>
            <TextBox x:Name="txtBackupDays" Width="60" Margin="8,0,8,0"/>
            <TextBlock Text="days  (0 = no backups)" VerticalAlignment="Center" Foreground="#8C95A6"/>
        </StackPanel>
        <StackPanel Orientation="Horizontal" Margin="0,8,0,0">
            <Button x:Name="btnOpenBackups"   Style="{StaticResource Btn}" Content="Open backups" Margin="0,0,8,0"/>
            <Button x:Name="btnRestoreBackup" Style="{StaticResource Btn}" Content="Restore a backup..."
                    ToolTip="Replace the whole server list with a backup. A copy of the current list is kept first."/>
        </StackPanel>

        <!-- ===== Certificate check (see Start-CertCheck / Set-CertDisplay) ===== -->
        <TextBlock Style="{StaticResource Label}" Text="CERTIFICATES"/>
        <StackPanel Orientation="Horizontal">
            <TextBlock Text="Warn when a certificate expires within" VerticalAlignment="Center"/>
            <TextBox x:Name="txtCertWarn" Width="60" Margin="8,0,8,0"/>
            <TextBlock Text="days" VerticalAlignment="Center" Foreground="#8C95A6"/>
        </StackPanel>
        <StackPanel Orientation="Horizontal" Margin="0,8,0,0">
            <TextBlock Text="Check certificates automatically every" VerticalAlignment="Center"/>
            <TextBox x:Name="txtCertHours" Width="60" Margin="8,0,8,0"/>
            <TextBlock Text="hours  (0 = only at start-up)" VerticalAlignment="Center" Foreground="#8C95A6"/>
        </StackPanel>

        <!-- ===== Windows tools (see Get-ToolCredential) ===== -->
        <TextBlock Style="{StaticResource Label}" Text="WINDOWS TOOLS"/>
        <CheckBox x:Name="chkAskToolCreds" Content="Ask for an account and password when opening Windows tools  (never saved)"
                  ToolTip="Computer Management, Services, Event Viewer, C$ share, PowerShell, Server info, Shadow and certificate reading. Off = use the account running this app."/>
        <CheckBox x:Name="chkClassicTools" Margin="0,8,0,0"
                  Content="Also show the classic MMC tools (Computer Management, Services console, Event Viewer)"
                  ToolTip="These need RPC firewall rules on the servers. The Services and Event log windows work over PowerShell remoting instead."/>
        <StackPanel Orientation="Horizontal" Margin="0,10,0,0">
            <TextBlock Text="CA: list issued certificates expiring within" VerticalAlignment="Center"/>
            <TextBox x:Name="txtCaDays" Width="60" Margin="8,0,8,0"/>
            <TextBlock Text="days" VerticalAlignment="Center" Foreground="#8C95A6"/>
        </StackPanel>

        <!-- ===== Health overview thresholds (see Get-HealthVerdict) ===== -->
        <TextBlock Style="{StaticResource Label}" Text="HEALTH OVERVIEW"/>
        <StackPanel Orientation="Horizontal">
            <TextBlock Text="Needs attention when a disk has less than" VerticalAlignment="Center"/>
            <TextBox x:Name="txtHealthDisk" Width="50" Margin="8,0,8,0"/>
            <TextBlock Text="% free" VerticalAlignment="Center" Foreground="#8C95A6"/>
        </StackPanel>
        <StackPanel Orientation="Horizontal" Margin="0,8,0,0">
            <TextBlock Text="... or it has been up for more than" VerticalAlignment="Center"/>
            <TextBox x:Name="txtHealthUptime" Width="50" Margin="8,0,8,0"/>
            <TextBlock Text="days" VerticalAlignment="Center" Foreground="#8C95A6"/>
        </StackPanel>
        <StackPanel Orientation="Horizontal" Margin="0,8,0,0">
            <TextBlock Text="... or its newest update is older than" VerticalAlignment="Center"/>
            <TextBox x:Name="txtHealthPatch" Width="50" Margin="8,0,8,0"/>
            <TextBlock Text="days" VerticalAlignment="Center" Foreground="#8C95A6"/>
        </StackPanel>
        <TextBlock Text="Automatic services to ignore when they are not running (comma-separated, * wildcards):" Margin="0,10,0,4"/>
        <TextBox x:Name="txtHealthIgnore" Height="54" TextWrapping="Wrap" AcceptsReturn="False" VerticalContentAlignment="Top"/>

        <!-- ===== Tray icon and global hotkey (see Set-TrayIcon / Set-GlobalHotkey) ===== -->
        <TextBlock Style="{StaticResource Label}" Text="TRAY ICON AND HOTKEY"/>
        <CheckBox x:Name="chkTrayIcon" Content="Show an icon in the notification area (system tray)"/>
        <CheckBox x:Name="chkMinToTray" Content="Minimizing hides the window to the tray icon" Margin="0,8,0,0"/>
        <StackPanel Orientation="Horizontal" Margin="0,10,0,0">
            <TextBlock Text="Global hotkey" VerticalAlignment="Center"/>
            <TextBox x:Name="txtHotKey" Width="140" Margin="8,0,8,0"/>
            <TextBlock Text="e.g. Ctrl+Alt+R or Ctrl+Shift+F12 - blank = off" VerticalAlignment="Center" Foreground="#8C95A6"/>
        </StackPanel>
        <TextBlock Text="The hotkey works in any program: it brings up RDP Launcher with the cursor in the search box, ready for quick connect."
                   Foreground="#646C7B" FontSize="11" TextWrapping="Wrap" Margin="0,4,0,0"/>

        <!-- ===== Connection record, status checks, updates ===== -->
        <TextBlock Style="{StaticResource Label}" Text="OTHER"/>
        <CheckBox x:Name="chkAuditLog"
                  Content="Record every connection in connections.log (in the server list folder)"
                  ToolTip="Date, Windows user, PC, type, server and address. Never passwords."/>
        <StackPanel Orientation="Horizontal" Margin="0,10,0,0">
            <TextBlock Text="Check server status automatically every" VerticalAlignment="Center"/>
            <TextBox x:Name="txtAutoCheck" Width="60" Margin="8,0,8,0"/>
            <TextBlock Text="minutes  (0 = off)" VerticalAlignment="Center" Foreground="#8C95A6"/>
        </StackPanel>
        <TextBlock Style="{StaticResource Label}" Text="UPDATE FROM  (master copy of RDP-Launcher.ps1 - optional)"/>
        <Grid>
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="Auto"/>
            </Grid.ColumnDefinitions>
            <TextBox x:Name="txtUpdateSource" Grid.Column="0"
                     ToolTip="e.g. \\server\share\RDP Launcher\RDP-Launcher.ps1 - blank = no update check"/>
            <Button x:Name="btnBrowseUpdate" Grid.Column="1" Style="{StaticResource Btn}" Content="Browse..." Margin="8,0,0,0"/>
        </Grid>
        <TextBlock Text="At start-up, if the master copy has a newer version, you are offered the update (your current copy is kept as .bak)."
                   Foreground="#646C7B" FontSize="11" TextWrapping="Wrap" Margin="0,4,0,0"/>

        <!-- Fixed files that cannot be moved, and why (see section 2). -->
        <Border Background="#191C22" BorderBrush="#323845" BorderThickness="1" CornerRadius="6" Padding="12,10" Margin="0,16,0,0">
            <TextBlock x:Name="txtFixedFiles" Foreground="#8C95A6" FontSize="11" TextWrapping="Wrap"/>
        </Border>

        <!-- Problems found when Save is clicked appear here in red. -->
        <TextBlock x:Name="lblSetError" Foreground="#F87171" TextWrapping="Wrap" Margin="0,12,0,0" Visibility="Collapsed"/>

        <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,20,0,0">
            <Button x:Name="btnSetCancel" Style="{StaticResource Btn}" Content="Cancel" Width="96" Margin="0,0,8,0" IsCancel="True"/>
            <Button x:Name="btnSetSave" Style="{StaticResource AccentBtn}" Content="Save" Width="96" IsDefault="True"/>
        </StackPanel>
    </StackPanel>
    </ScrollViewer>
</Window>
'@

# -----------------------------------------------------------------------------------------
# Active Directory import window (see Import-FromAd). Same dark styles as the other windows.
# -----------------------------------------------------------------------------------------
$AdImportXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Import from Active Directory" Width="560" SizeToContent="Height" ResizeMode="NoResize"
        WindowStartupLocation="CenterOwner" ShowInTaskbar="False"
        Background="#1D2027" Foreground="#E6E9EF" FontFamily="Segoe UI" FontSize="13" UseLayoutRounding="True">
    <Window.Resources>
__STYLES__
    </Window.Resources>
    <StackPanel Margin="24,18,24,22">
        <TextBlock Text="Import from Active Directory" FontSize="18" FontWeight="SemiBold"/>
        <TextBlock Text="Finds computer accounts in Active Directory and adds them as servers. Uses your Windows account; nothing in Active Directory is changed."
                   Foreground="#8C95A6" TextWrapping="Wrap" Margin="0,4,0,0"/>
        <!-- Distinguished name of the domain or an OU to search in. -->
        <TextBlock Style="{StaticResource Label}" Text="SEARCH IN  (domain or OU)"/>
        <TextBox x:Name="txtAdBase" ToolTip="e.g. OU=Servers,DC=contoso,DC=local - blank searches the whole domain"/>
        <TextBlock Style="{StaticResource Label}" Text="NAME CONTAINS  (optional)"/>
        <TextBox x:Name="txtAdName"/>
        <CheckBox x:Name="chkAdServers" Content="Only Windows Server computers" IsChecked="True" Margin="0,12,0,0"/>
        <CheckBox x:Name="chkAdEnabled" Content="Leave out disabled computer accounts" IsChecked="True" Margin="0,8,0,0"/>
        <TextBlock Style="{StaticResource Label}" Text="PUT THEM IN GROUP  (optional)"/>
        <TextBox x:Name="txtAdGroup"/>
        <!-- Result of the last Preview: the count and the first names. -->
        <Border Background="#16181D" BorderBrush="#323845" BorderThickness="1" CornerRadius="6" Padding="10" Margin="0,16,0,0">
            <ScrollViewer MaxHeight="140" VerticalScrollBarVisibility="Auto">
                <TextBlock x:Name="lblAdResult" Text="Click Preview to see which computers will be imported." Foreground="#B4BCC8" TextWrapping="Wrap"/>
            </ScrollViewer>
        </Border>
        <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,18,0,0">
            <Button x:Name="btnAdCancel"  Style="{StaticResource Btn}" Content="Cancel" Width="96" Margin="0,0,8,0" IsCancel="True"/>
            <Button x:Name="btnAdPreview" Style="{StaticResource Btn}" Content="Preview" Width="96" Margin="0,0,8,0"/>
            <Button x:Name="btnAdImport"  Style="{StaticResource AccentBtn}" Content="Import" Width="96" IsEnabled="False"/>
        </StackPanel>
    </StackPanel>
</Window>
'@

# -----------------------------------------------------------------------------------------
# Certificates window (see Show-CertReport). One row per server and port; DAYS LEFT is
# coloured like the CERT column. The DataGrid uses the shared table styles in $Styles.
# -----------------------------------------------------------------------------------------
$CertReportXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Certificates" Width="1250" Height="640" MinWidth="900" MinHeight="320"
        WindowStartupLocation="CenterOwner" ShowInTaskbar="False"
        Background="#1D2027" Foreground="#E6E9EF" FontFamily="Segoe UI" FontSize="13" UseLayoutRounding="True">
    <Window.Resources>
__STYLES__
    </Window.Resources>
    <Grid Margin="20,16,20,18">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <StackPanel Grid.Row="0" Margin="0,0,0,12">
            <TextBlock Text="Certificates" FontSize="18" FontWeight="SemiBold"/>
            <TextBlock x:Name="lblCertSummary" Foreground="#8C95A6" TextWrapping="Wrap" Margin="0,4,0,0"/>
            <!-- Filters: which source, text search (server, subject, names, details), and
                 hiding CA certificates that have already been renewed. -->
            <Grid Margin="0,10,0,0">
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="200"/>
                    <ColumnDefinition Width="10"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="14"/>
                    <ColumnDefinition Width="Auto"/>
                </Grid.ColumnDefinitions>
                <ComboBox x:Name="cbCertSource" Grid.Column="0"/>
                <Grid Grid.Column="2">
                    <TextBox x:Name="txtCertSearch"/>
                    <TextBlock x:Name="hintCertSearch" Text="Search server, subject, names, template..." Foreground="#646C7B"
                               Margin="10,0,0,0" VerticalAlignment="Center" IsHitTestVisible="False"/>
                </Grid>
                <CheckBox x:Name="chkCertHideRenewed" Grid.Column="4" Content="Hide renewed (CA)" IsChecked="True" VerticalAlignment="Center"/>
            </Grid>
        </StackPanel>
        <Border Grid.Row="1" Background="#1D2027" BorderBrush="#323845" BorderThickness="1" CornerRadius="8">
            <!-- Virtualization: only the rows (and columns) on screen are drawn, and their
                 containers are reused while scrolling (Recycling), so thousands of rows
                 scroll smoothly. -->
            <DataGrid x:Name="gridCerts" AutoGenerateColumns="False" IsReadOnly="True" SelectionMode="Extended"
                      EnableRowVirtualization="True" EnableColumnVirtualization="True"
                      VirtualizingPanel.IsVirtualizing="True" VirtualizingPanel.VirtualizationMode="Recycling"
                      ScrollViewer.CanContentScroll="True"
                      CanUserAddRows="False" CanUserDeleteRows="False" CanUserResizeRows="False"
                      HeadersVisibility="Column" GridLinesVisibility="None"
                      HorizontalScrollBarVisibility="Auto" VerticalScrollBarVisibility="Auto"
                      Background="Transparent" BorderThickness="0" Foreground="#E6E9EF"
                      RowBackground="#1D2027" AlternatingRowBackground="#20242B" RowHeight="32" Margin="1">
                <DataGrid.Columns>
                    <DataGridTextColumn Header="SOURCE"  Binding="{Binding Source}"  Width="100"/>
                    <DataGridTextColumn Header="SERVER / NAME" Binding="{Binding Server}" Width="170" FontWeight="SemiBold"/>
                    <DataGridTextColumn Header="WHERE"   Binding="{Binding Where}"   Width="130"/>
                    <DataGridTextColumn Header="EXPIRES" Binding="{Binding Expires}" Width="100"/>
                    <DataGridTemplateColumn Header="DAYS LEFT" Width="120" SortMemberPath="SortDays">
                        <DataGridTemplateColumn.CellTemplate>
                            <DataTemplate>
                                <TextBlock Text="{Binding DaysLeft}" Foreground="{Binding Color}" FontWeight="SemiBold"/>
                            </DataTemplate>
                        </DataGridTemplateColumn.CellTemplate>
                    </DataGridTemplateColumn>
                    <DataGridTextColumn Header="SUBJECT (ISSUED TO)" Binding="{Binding Subject}" Width="240"/>
                    <DataGridTextColumn Header="ISSUER"  Binding="{Binding Issuer}"  Width="200"/>
                    <DataGridTextColumn Header="ALSO VALID FOR" Binding="{Binding Names}" Width="220"/>
                    <DataGridTextColumn Header="DETAILS" Binding="{Binding Details}" Width="260"/>
                    <DataGridTextColumn Header="PROBLEM" Binding="{Binding Problem}" Width="240"/>
                </DataGrid.Columns>
            </DataGrid>
        </Border>
        <DockPanel Grid.Row="2" Margin="0,14,0,0" LastChildFill="False">
            <TextBlock DockPanel.Dock="Left" VerticalAlignment="Center" Foreground="#646C7B" FontSize="11" TextWrapping="Wrap" MaxWidth="420"
                       Text="Port: the https web page and certificate ports of each server. Server store: certificates installed on Windows servers. CA: certificates your CA issued. Passwords asked for here are never saved."/>
            <Button x:Name="btnCertClose"  DockPanel.Dock="Right" Style="{StaticResource Btn}" Content="Close" Width="80" IsCancel="True"/>
            <Button x:Name="btnCertExport" DockPanel.Dock="Right" Style="{StaticResource Btn}" Content="Export CSV..." Margin="0,0,8,0"/>
            <Button x:Name="btnCertCa"     DockPanel.Dock="Right" Style="{StaticResource Btn}" Content="Read CA..." Margin="0,0,8,0"
                    ToolTip="Issued certificates from your certificate authority (AD CS) that expire soon"/>
            <Button x:Name="btnCertStores" DockPanel.Dock="Right" Style="{StaticResource Btn}" Content="Read server stores..." Margin="0,0,8,0"
                    ToolTip="Certificates installed on every Windows server in the list (needs PowerShell remoting)"/>
            <Button x:Name="btnCertCheck"  DockPanel.Dock="Right" Style="{StaticResource AccentBtn}" Content="Check ports" Margin="0,0,8,0"/>
        </DockPanel>
    </Grid>
</Window>
'@

# -----------------------------------------------------------------------------------------
# Shadow window (see Show-ShadowWindow). The session list uses Consolas so the columns of
# each line (user, session id, state, idle time, logon time) line up.
# -----------------------------------------------------------------------------------------
$ShadowXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Shadow a session" Width="680" SizeToContent="Height" ResizeMode="NoResize"
        WindowStartupLocation="CenterOwner" ShowInTaskbar="False"
        Background="#1D2027" Foreground="#E6E9EF" FontFamily="Segoe UI" FontSize="13" UseLayoutRounding="True">
    <Window.Resources>
__STYLES__
    </Window.Resources>
    <StackPanel Margin="24,18,24,22">
        <TextBlock x:Name="lblShadowTitle" Text="Shadow a session" FontSize="18" FontWeight="SemiBold"/>
        <TextBlock Text="See (or control) what a user sees in their Remote Desktop session, for example to help them."
                   Foreground="#8C95A6" TextWrapping="Wrap" Margin="0,4,0,0"/>
        <TextBlock Style="{StaticResource Label}" Text="SESSIONS ON THIS SERVER"/>
        <ListBox x:Name="lstSessions" Height="170" DisplayMemberPath="Display" FontFamily="Consolas" FontSize="12"
                 Background="#121419" Foreground="#E6E9EF" BorderBrush="#3A404D"/>
        <TextBlock x:Name="lblShadowInfo" Foreground="#8C95A6" FontSize="12" TextWrapping="Wrap" Margin="0,6,0,0"/>
        <CheckBox x:Name="chkShadowControl" Content="Control the session (use their mouse and keyboard), not just view" Margin="0,14,0,0"/>
        <CheckBox x:Name="chkShadowNoPrompt" Content="Do not ask the user for permission  (only works if Group Policy allows it)" Margin="0,8,0,0"/>
        <TextBlock Text="Windows asks for your password when shadowing starts; it is never saved. Needs remote-control permission on the server and the 'Remote Desktop - Shadow' firewall rule."
                   Foreground="#646C7B" FontSize="11" TextWrapping="Wrap" Margin="0,10,0,0"/>
        <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,18,0,0">
            <Button x:Name="btnShadowRefresh" Style="{StaticResource Btn}" Content="Refresh" Width="96" Margin="0,0,8,0"/>
            <Button x:Name="btnShadowCancel"  Style="{StaticResource Btn}" Content="Cancel" Width="96" Margin="0,0,8,0" IsCancel="True"/>
            <Button x:Name="btnShadowStart"   Style="{StaticResource AccentBtn}" Content="Shadow" Width="96" IsEnabled="False"/>
        </StackPanel>
    </StackPanel>
</Window>
'@

# -----------------------------------------------------------------------------------------
# Bulk edit window (see Edit-ServersBulk). Each row is a "change this" check box with the
# new value next to it; the value box is only usable while its check box is ticked
# (IsEnabled is bound to the check box), and only ticked rows are changed.
# -----------------------------------------------------------------------------------------
$BulkXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Edit several servers" Width="600" SizeToContent="Height" ResizeMode="NoResize"
        WindowStartupLocation="CenterOwner" ShowInTaskbar="False"
        Background="#1D2027" Foreground="#E6E9EF" FontFamily="Segoe UI" FontSize="13" UseLayoutRounding="True">
    <Window.Resources>
__STYLES__
    </Window.Resources>
    <ScrollViewer VerticalScrollBarVisibility="Auto">
    <StackPanel Margin="24,18,24,22">
        <TextBlock x:Name="lblBulkTitle" Text="Edit several servers" FontSize="18" FontWeight="SemiBold"/>
        <TextBlock Text="Tick what you want to change. Everything else stays as it is on each server."
                   Foreground="#8C95A6" TextWrapping="Wrap" Margin="0,4,0,8"/>
        <Grid>
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="190"/>
                <ColumnDefinition Width="*"/>
            </Grid.ColumnDefinitions>
            <Grid.RowDefinitions>
                <RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/><RowDefinition Height="Auto"/>
            </Grid.RowDefinitions>
            <CheckBox x:Name="chkBGroup" Grid.Row="0" Content="Group" VerticalAlignment="Center" Margin="0,8,0,0"/>
            <TextBox  x:Name="txtBGroup" Grid.Row="0" Grid.Column="1" Margin="0,8,0,0" IsEnabled="{Binding IsChecked, ElementName=chkBGroup}"
                      ToolTip="Blank = no group"/>
            <CheckBox x:Name="chkBType" Grid.Row="1" Content="Type" VerticalAlignment="Center" Margin="0,8,0,0"/>
            <ComboBox x:Name="cbBType" Grid.Row="1" Grid.Column="1" Margin="0,8,0,0" IsEnabled="{Binding IsChecked, ElementName=chkBType}"/>
            <CheckBox x:Name="chkBPort" Grid.Row="2" Content="Port" VerticalAlignment="Center" Margin="0,8,0,0"/>
            <TextBox  x:Name="txtBPort" Grid.Row="2" Grid.Column="1" Margin="0,8,0,0" IsEnabled="{Binding IsChecked, ElementName=chkBPort}"
                      ToolTip="Blank = the default (3389 Windows, 22 Linux)"/>
            <CheckBox x:Name="chkBAdmin" Grid.Row="3" Content="Admin session" VerticalAlignment="Center" Margin="0,8,0,0"/>
            <ComboBox x:Name="cbBAdmin" Grid.Row="3" Grid.Column="1" Margin="0,8,0,0" IsEnabled="{Binding IsChecked, ElementName=chkBAdmin}"
                      ToolTip="Windows servers only"/>
            <CheckBox x:Name="chkBGateway" Grid.Row="4" Content="RD Gateway" VerticalAlignment="Center" Margin="0,8,0,0"/>
            <TextBox  x:Name="txtBGateway" Grid.Row="4" Grid.Column="1" Margin="0,8,0,0" IsEnabled="{Binding IsChecked, ElementName=chkBGateway}"
                      ToolTip="Windows servers only. Blank = no gateway"/>
            <CheckBox x:Name="chkBJump" Grid.Row="5" Content="Jump host" VerticalAlignment="Center" Margin="0,8,0,0"/>
            <TextBox  x:Name="txtBJump" Grid.Row="5" Grid.Column="1" Margin="0,8,0,0" IsEnabled="{Binding IsChecked, ElementName=chkBJump}"
                      ToolTip="Linux servers only. [user@]host[:port], blank = none"/>
            <CheckBox x:Name="chkBCert" Grid.Row="6" Content="Certificate ports" VerticalAlignment="Center" Margin="0,8,0,0"/>
            <TextBox  x:Name="txtBCert" Grid.Row="6" Grid.Column="1" Margin="0,8,0,0" IsEnabled="{Binding IsChecked, ElementName=chkBCert}"
                      ToolTip="e.g. 636, 8443 - blank = none"/>
            <CheckBox x:Name="chkBNotes" Grid.Row="7" Content="Notes" VerticalAlignment="Top" Margin="0,14,0,0"/>
            <StackPanel Grid.Row="7" Grid.Column="1" Margin="0,8,0,0" IsEnabled="{Binding IsChecked, ElementName=chkBNotes}">
                <TextBox x:Name="txtBNotes" Height="54" AcceptsReturn="True" TextWrapping="Wrap" VerticalContentAlignment="Top"/>
                <StackPanel Orientation="Horizontal" Margin="0,6,0,0">
                    <RadioButton x:Name="rbBNotesAdd" GroupName="bn" Content="Add to the existing notes" IsChecked="True"/>
                    <RadioButton x:Name="rbBNotesReplace" GroupName="bn" Content="Replace them"/>
                </StackPanel>
            </StackPanel>
            <CheckBox x:Name="chkBFav" Grid.Row="8" Content="Favorite  (yours)" VerticalAlignment="Center" Margin="0,8,0,0"/>
            <ComboBox x:Name="cbBFav" Grid.Row="8" Grid.Column="1" Margin="0,8,0,0" IsEnabled="{Binding IsChecked, ElementName=chkBFav}"/>
            <CheckBox x:Name="chkBUser" Grid.Row="9" Content="Your username" VerticalAlignment="Center" Margin="0,8,0,0"/>
            <TextBox  x:Name="txtBUser" Grid.Row="9" Grid.Column="1" Margin="0,8,0,0" IsEnabled="{Binding IsChecked, ElementName=chkBUser}"
                      ToolTip="Only on this PC. Blank = use the username in the side panel"/>
            <CheckBox x:Name="chkBDisplay" Grid.Row="10" Content="Display  (yours)" VerticalAlignment="Center" Margin="0,8,0,0"/>
            <Grid Grid.Row="10" Grid.Column="1" Margin="0,8,0,0" IsEnabled="{Binding IsChecked, ElementName=chkBDisplay}">
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="8"/>
                    <ColumnDefinition Width="64"/>
                    <ColumnDefinition Width="14"/>
                    <ColumnDefinition Width="64"/>
                </Grid.ColumnDefinitions>
                <ComboBox x:Name="cbBDisplay" Grid.Column="0" ToolTip="Windows servers only. Only on this PC"/>
                <TextBox x:Name="txtBDispW" Grid.Column="2" Text="1600" ToolTip="Window width (for Window)"/>
                <TextBlock Grid.Column="3" Text="x" VerticalAlignment="Center" HorizontalAlignment="Center" Foreground="#8C95A6"/>
                <TextBox x:Name="txtBDispH" Grid.Column="4" Text="900" ToolTip="Window height (for Window)"/>
            </Grid>
        </Grid>
        <TextBlock Text="Options that only apply to one type (admin session and RD Gateway for Windows, jump host for Linux) are only changed on servers of that type."
                   Foreground="#646C7B" FontSize="11" TextWrapping="Wrap" Margin="0,12,0,0"/>
        <TextBlock x:Name="lblBulkError" Foreground="#F87171" TextWrapping="Wrap" Margin="0,10,0,0" Visibility="Collapsed"/>
        <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,18,0,0">
            <Button x:Name="btnBulkCancel" Style="{StaticResource Btn}" Content="Cancel" Width="96" Margin="0,0,8,0" IsCancel="True"/>
            <Button x:Name="btnBulkSave"   Style="{StaticResource AccentBtn}" Content="Apply" Width="96" IsDefault="True"/>
        </StackPanel>
    </StackPanel>
    </ScrollViewer>
</Window>
'@

# -----------------------------------------------------------------------------------------
# DNS check window (see Show-DnsCheck). RESULT is coloured: green OK, grey note, amber
# warning, red problem.
# -----------------------------------------------------------------------------------------
$DnsXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="DNS check" Width="1100" Height="560" MinWidth="700" MinHeight="300"
        WindowStartupLocation="CenterOwner" ShowInTaskbar="False"
        Background="#1D2027" Foreground="#E6E9EF" FontFamily="Segoe UI" FontSize="13" UseLayoutRounding="True">
    <Window.Resources>
__STYLES__
    </Window.Resources>
    <Grid Margin="20,16,20,18">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <StackPanel Grid.Row="0" Margin="0,0,0,12">
            <TextBlock Text="DNS check" FontSize="18" FontWeight="SemiBold"/>
            <TextBlock x:Name="lblDnsSummary" Foreground="#8C95A6" TextWrapping="Wrap" Margin="0,4,0,0"/>
            <CheckBox x:Name="chkDnsProblems" Content="Only show servers with something to look at" IsChecked="True" Margin="0,10,0,0"/>
        </StackPanel>
        <Border Grid.Row="1" Background="#1D2027" BorderBrush="#323845" BorderThickness="1" CornerRadius="8">
            <DataGrid x:Name="gridDns" AutoGenerateColumns="False" IsReadOnly="True" SelectionMode="Extended"
                      CanUserAddRows="False" CanUserDeleteRows="False" CanUserResizeRows="False"
                      HeadersVisibility="Column" GridLinesVisibility="None"
                      HorizontalScrollBarVisibility="Auto" VerticalScrollBarVisibility="Auto"
                      Background="Transparent" BorderThickness="0" Foreground="#E6E9EF"
                      RowBackground="#1D2027" AlternatingRowBackground="#20242B" RowHeight="32" Margin="1">
                <DataGrid.Columns>
                    <DataGridTextColumn Header="SERVER"   Binding="{Binding Server}"  Width="170" FontWeight="SemiBold"/>
                    <DataGridTextColumn Header="DNS NAME (SAVED)" Binding="{Binding DNS}" Width="200"/>
                    <DataGridTextColumn Header="IP (SAVED)" Binding="{Binding IP}"    Width="120"/>
                    <DataGridTextColumn Header="DNS HAS"  Binding="{Binding DnsSays}" Width="150"/>
                    <DataGridTextColumn Header="REVERSE (PTR)" Binding="{Binding Reverse}" Width="200"/>
                    <DataGridTemplateColumn Header="RESULT" Width="420" SortMemberPath="Level">
                        <DataGridTemplateColumn.CellTemplate>
                            <DataTemplate>
                                <TextBlock Text="{Binding Result}" Foreground="{Binding Color}" TextTrimming="CharacterEllipsis" ToolTip="{Binding Result}"/>
                            </DataTemplate>
                        </DataGridTemplateColumn.CellTemplate>
                    </DataGridTemplateColumn>
                </DataGrid.Columns>
            </DataGrid>
        </Border>
        <DockPanel Grid.Row="2" Margin="0,14,0,0" LastChildFill="False">
            <TextBlock DockPanel.Dock="Left" VerticalAlignment="Center" Foreground="#646C7B" FontSize="11" TextWrapping="Wrap" MaxWidth="520"
                       Text="Only DNS is asked (not the hosts file or NetBIOS). Nothing in DNS is changed. Select rows and use 'Use DNS for selected' to update the saved IP or DNS name."/>
            <Button x:Name="btnDnsClose" DockPanel.Dock="Right" Style="{StaticResource Btn}" Content="Close" Width="80" IsCancel="True"/>
            <Button x:Name="btnDnsFix"   DockPanel.Dock="Right" Style="{StaticResource Btn}" Content="Use DNS for selected" Margin="0,0,8,0" IsEnabled="False"/>
            <Button x:Name="btnDnsCheck" DockPanel.Dock="Right" Style="{StaticResource AccentBtn}" Content="Check again" Margin="0,0,8,0"/>
        </DockPanel>
    </Grid>
</Window>
'@

# -----------------------------------------------------------------------------------------
# Services window (see Show-ServicesWindow). STATUS is coloured: green running, grey
# stopped, amber anything in between (starting, stopping, paused).
# -----------------------------------------------------------------------------------------
$ServicesXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Services" Width="1100" Height="640" MinWidth="750" MinHeight="320"
        WindowStartupLocation="CenterOwner" ShowInTaskbar="False"
        Background="#1D2027" Foreground="#E6E9EF" FontFamily="Segoe UI" FontSize="13" UseLayoutRounding="True">
    <Window.Resources>
__STYLES__
    </Window.Resources>
    <Grid Margin="20,16,20,18">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <StackPanel Grid.Row="0" Margin="0,0,0,12">
            <TextBlock x:Name="lblSvcTitle" Text="Services" FontSize="18" FontWeight="SemiBold"/>
            <TextBlock x:Name="lblSvcSummary" Foreground="#8C95A6" TextWrapping="Wrap" Margin="0,4,0,0"/>
            <Grid Margin="0,10,0,0">
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="230"/>
                    <ColumnDefinition Width="10"/>
                    <ColumnDefinition Width="*"/>
                </Grid.ColumnDefinitions>
                <ComboBox x:Name="cbSvcShow" Grid.Column="0"/>
                <Grid Grid.Column="2">
                    <TextBox x:Name="txtSvcSearch"/>
                    <TextBlock x:Name="hintSvcSearch" Text="Search name, description, account..." Foreground="#646C7B"
                               Margin="10,0,0,0" VerticalAlignment="Center" IsHitTestVisible="False"/>
                </Grid>
            </Grid>
        </StackPanel>
        <Border Grid.Row="1" Background="#1D2027" BorderBrush="#323845" BorderThickness="1" CornerRadius="8">
            <DataGrid x:Name="gridSvc" AutoGenerateColumns="False" IsReadOnly="True" SelectionMode="Extended"
                      EnableRowVirtualization="True" EnableColumnVirtualization="True"
                      VirtualizingPanel.IsVirtualizing="True" VirtualizingPanel.VirtualizationMode="Recycling"
                      CanUserAddRows="False" CanUserDeleteRows="False" CanUserResizeRows="False"
                      HeadersVisibility="Column" GridLinesVisibility="None"
                      HorizontalScrollBarVisibility="Auto" VerticalScrollBarVisibility="Auto"
                      Background="Transparent" BorderThickness="0" Foreground="#E6E9EF"
                      RowBackground="#1D2027" AlternatingRowBackground="#20242B" RowHeight="30" Margin="1">
                <DataGrid.Columns>
                    <DataGridTextColumn Header="NAME" Binding="{Binding DisplayName}" Width="270" FontWeight="SemiBold"/>
                    <DataGridTemplateColumn Header="STATUS" Width="100" SortMemberPath="State">
                        <DataGridTemplateColumn.CellTemplate>
                            <DataTemplate>
                                <TextBlock Text="{Binding State}" Foreground="{Binding Color}" FontWeight="SemiBold"/>
                            </DataTemplate>
                        </DataGridTemplateColumn.CellTemplate>
                    </DataGridTemplateColumn>
                    <DataGridTextColumn Header="START TYPE"   Binding="{Binding StartType}" Width="150"/>
                    <DataGridTextColumn Header="LOG ON AS"    Binding="{Binding Account}"   Width="200"/>
                    <DataGridTextColumn Header="SERVICE NAME" Binding="{Binding Name}"      Width="170"/>
                    <DataGridTextColumn Header="DESCRIPTION"  Binding="{Binding Description}" Width="400"/>
                </DataGrid.Columns>
            </DataGrid>
        </Border>
        <DockPanel Grid.Row="2" Margin="0,14,0,0" LastChildFill="False">
            <TextBlock DockPanel.Dock="Left" VerticalAlignment="Center" Foreground="#646C7B" FontSize="11" TextWrapping="Wrap" MaxWidth="430"
                       Text="Uses PowerShell remoting (WinRM) - no extra firewall rules. Start, Stop and Restart ask first and are logged. The password is kept only while this window is open."/>
            <Button x:Name="btnSvcClose"   DockPanel.Dock="Right" Style="{StaticResource Btn}" Content="Close" Width="80" IsCancel="True"/>
            <Button x:Name="btnSvcRestart" DockPanel.Dock="Right" Style="{StaticResource Btn}" Content="Restart" Width="86" Margin="0,0,8,0" IsEnabled="False"/>
            <Button x:Name="btnSvcStop"    DockPanel.Dock="Right" Style="{StaticResource DangerBtn}" Content="Stop" Width="80" Margin="0,0,8,0" IsEnabled="False"/>
            <Button x:Name="btnSvcStart"   DockPanel.Dock="Right" Style="{StaticResource Btn}" Content="Start" Width="80" Margin="0,0,8,0" IsEnabled="False"/>
            <Button x:Name="btnSvcRefresh" DockPanel.Dock="Right" Style="{StaticResource AccentBtn}" Content="Refresh" Width="86" Margin="0,0,16,0"/>
        </DockPanel>
    </Grid>
</Window>
'@

# -----------------------------------------------------------------------------------------
# Event log window (see Show-EventLogWindow). The query filters (log, levels, period,
# event IDs, source, maximum) are sent to the server; the search box then filters the
# events already loaded. The full message of the selected event is shown below the list.
# -----------------------------------------------------------------------------------------
$EventLogXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Event log" Width="1150" Height="760" MinWidth="800" MinHeight="420"
        WindowStartupLocation="CenterOwner" ShowInTaskbar="False"
        Background="#1D2027" Foreground="#E6E9EF" FontFamily="Segoe UI" FontSize="13" UseLayoutRounding="True">
    <Window.Resources>
__STYLES__
    </Window.Resources>
    <Grid Margin="20,16,20,18">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="140"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <StackPanel Grid.Row="0" Margin="0,0,0,12">
            <TextBlock x:Name="lblEvtTitle" Text="Event log" FontSize="18" FontWeight="SemiBold"/>
            <TextBlock x:Name="lblEvtSummary" Foreground="#8C95A6" TextWrapping="Wrap" Margin="0,4,0,0"/>
            <!-- What to ask the server for -->
            <Grid Margin="0,10,0,0">
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="10"/>
                    <ColumnDefinition Width="150"/>
                    <ColumnDefinition Width="10"/>
                    <ColumnDefinition Width="Auto"/>
                    <ColumnDefinition Width="6"/>
                    <ColumnDefinition Width="70"/>
                </Grid.ColumnDefinitions>
                <ComboBox x:Name="cbEvtLog" Grid.Column="0" ToolTip="Which event log to read"/>
                <ComboBox x:Name="cbEvtPeriod" Grid.Column="2" ToolTip="How far back to look"/>
                <TextBlock Grid.Column="4" Text="Max events" VerticalAlignment="Center" Foreground="#8C95A6"/>
                <TextBox x:Name="txtEvtMax" Grid.Column="6" Text="500"/>
            </Grid>
            <Grid Margin="0,8,0,0">
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="Auto"/>
                    <ColumnDefinition Width="14"/>
                    <ColumnDefinition Width="140"/>
                    <ColumnDefinition Width="10"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="10"/>
                    <ColumnDefinition Width="Auto"/>
                </Grid.ColumnDefinitions>
                <StackPanel Grid.Column="0" Orientation="Horizontal" VerticalAlignment="Center">
                    <CheckBox x:Name="chkEvtCritical" Content="Critical" IsChecked="True"/>
                    <CheckBox x:Name="chkEvtError"    Content="Error"    IsChecked="True" Margin="12,0,0,0"/>
                    <CheckBox x:Name="chkEvtWarning"  Content="Warning"  IsChecked="True" Margin="12,0,0,0"/>
                    <CheckBox x:Name="chkEvtInfo"     Content="Information" Margin="12,0,0,0"/>
                </StackPanel>
                <Grid Grid.Column="2">
                    <TextBox x:Name="txtEvtIds" ToolTip="Event IDs, comma-separated, e.g. 41, 6008, 1074"/>
                    <TextBlock x:Name="hintEvtIds" Text="Event IDs" Foreground="#646C7B" Margin="10,0,0,0" VerticalAlignment="Center" IsHitTestVisible="False"/>
                </Grid>
                <Grid Grid.Column="4">
                    <TextBox x:Name="txtEvtSource" ToolTip="Event source (provider) name, e.g. Service Control Manager"/>
                    <TextBlock x:Name="hintEvtSource" Text="Source (exact name)" Foreground="#646C7B" Margin="10,0,0,0" VerticalAlignment="Center" IsHitTestVisible="False"/>
                </Grid>
                <Button x:Name="btnEvtLoad" Grid.Column="6" Style="{StaticResource AccentBtn}" Content="Load events"/>
            </Grid>
            <!-- Search within the loaded events -->
            <Grid Margin="0,8,0,0">
                <TextBox x:Name="txtEvtSearch"/>
                <TextBlock x:Name="hintEvtSearch" Text="Search the loaded events (message, source, ID)..." Foreground="#646C7B"
                           Margin="10,0,0,0" VerticalAlignment="Center" IsHitTestVisible="False"/>
            </Grid>
        </StackPanel>
        <Border Grid.Row="1" Background="#1D2027" BorderBrush="#323845" BorderThickness="1" CornerRadius="8">
            <DataGrid x:Name="gridEvt" AutoGenerateColumns="False" IsReadOnly="True" SelectionMode="Single"
                      EnableRowVirtualization="True" EnableColumnVirtualization="True"
                      VirtualizingPanel.IsVirtualizing="True" VirtualizingPanel.VirtualizationMode="Recycling"
                      CanUserAddRows="False" CanUserDeleteRows="False" CanUserResizeRows="False"
                      HeadersVisibility="Column" GridLinesVisibility="None"
                      HorizontalScrollBarVisibility="Auto" VerticalScrollBarVisibility="Auto"
                      Background="Transparent" BorderThickness="0" Foreground="#E6E9EF"
                      RowBackground="#1D2027" AlternatingRowBackground="#20242B" RowHeight="28" Margin="1">
                <DataGrid.Columns>
                    <DataGridTextColumn Header="TIME" Binding="{Binding TimeText}" Width="150" SortMemberPath="Time"/>
                    <DataGridTemplateColumn Header="LEVEL" Width="100" SortMemberPath="Level">
                        <DataGridTemplateColumn.CellTemplate>
                            <DataTemplate>
                                <TextBlock Text="{Binding LevelName}" Foreground="{Binding Color}" FontWeight="SemiBold"/>
                            </DataTemplate>
                        </DataGridTemplateColumn.CellTemplate>
                    </DataGridTemplateColumn>
                    <DataGridTextColumn Header="SOURCE"  Binding="{Binding Source}"    Width="220"/>
                    <DataGridTextColumn Header="ID"      Binding="{Binding Id}"        Width="70"/>
                    <DataGridTextColumn Header="MESSAGE" Binding="{Binding FirstLine}" Width="600"/>
                </DataGrid.Columns>
            </DataGrid>
        </Border>
        <TextBlock Grid.Row="2" Style="{StaticResource Label}" Text="FULL MESSAGE OF THE SELECTED EVENT"/>
        <TextBox x:Name="txtEvtMessage" Grid.Row="3" IsReadOnly="True" TextWrapping="Wrap" AcceptsReturn="True"
                 VerticalScrollBarVisibility="Auto" VerticalContentAlignment="Top" FontFamily="Consolas" FontSize="12"/>
        <DockPanel Grid.Row="4" Margin="0,14,0,0" LastChildFill="False">
            <TextBlock DockPanel.Dock="Left" VerticalAlignment="Center" Foreground="#646C7B" FontSize="11" TextWrapping="Wrap" MaxWidth="560"
                       Text="Uses PowerShell remoting (WinRM) - no extra firewall rules. The Security log needs an account with the right to read it. The password is kept only while this window is open."/>
            <Button x:Name="btnEvtClose"  DockPanel.Dock="Right" Style="{StaticResource Btn}" Content="Close" Width="80" IsCancel="True"/>
            <Button x:Name="btnEvtExport" DockPanel.Dock="Right" Style="{StaticResource Btn}" Content="Export CSV..." Margin="0,0,8,0"/>
        </DockPanel>
    </Grid>
</Window>
'@

# -----------------------------------------------------------------------------------------
# Health window (see Show-HealthWindow). RESULT is coloured: green OK, amber attention,
# red could not be read.
# -----------------------------------------------------------------------------------------
$HealthXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Health overview" Width="1250" Height="640" MinWidth="800" MinHeight="320"
        WindowStartupLocation="CenterOwner" ShowInTaskbar="False"
        Background="#1D2027" Foreground="#E6E9EF" FontFamily="Segoe UI" FontSize="13" UseLayoutRounding="True">
    <Window.Resources>
__STYLES__
    </Window.Resources>
    <Grid Margin="20,16,20,18">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <StackPanel Grid.Row="0" Margin="0,0,0,12">
            <TextBlock Text="Health overview" FontSize="18" FontWeight="SemiBold"/>
            <TextBlock x:Name="lblHealthSummary" Foreground="#8C95A6" TextWrapping="Wrap" Margin="0,4,0,0"/>
            <Grid Margin="0,10,0,0">
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="Auto"/>
                    <ColumnDefinition Width="16"/>
                    <ColumnDefinition Width="Auto"/>
                    <ColumnDefinition Width="16"/>
                    <ColumnDefinition Width="*"/>
                </Grid.ColumnDefinitions>
                <CheckBox x:Name="chkHealthAttention" Grid.Column="0" Content="Only servers needing attention" IsChecked="True" VerticalAlignment="Center"/>
                <CheckBox x:Name="chkHealthShownOnly" Grid.Column="2" Content="Check only the servers shown in the main list" VerticalAlignment="Center"
                          ToolTip="Tick this, then Check now, to check just a group or a filtered set"/>
                <Grid Grid.Column="4">
                    <TextBox x:Name="txtHealthSearch"/>
                    <TextBlock x:Name="hintHealthSearch" Text="Search server, problem, service..." Foreground="#646C7B"
                               Margin="10,0,0,0" VerticalAlignment="Center" IsHitTestVisible="False"/>
                </Grid>
            </Grid>
        </StackPanel>
        <Border Grid.Row="1" Background="#1D2027" BorderBrush="#323845" BorderThickness="1" CornerRadius="8">
            <DataGrid x:Name="gridHealth" AutoGenerateColumns="False" IsReadOnly="True" SelectionMode="Single"
                      EnableRowVirtualization="True" EnableColumnVirtualization="True"
                      VirtualizingPanel.IsVirtualizing="True" VirtualizingPanel.VirtualizationMode="Recycling"
                      CanUserAddRows="False" CanUserDeleteRows="False" CanUserResizeRows="False"
                      HeadersVisibility="Column" GridLinesVisibility="None"
                      HorizontalScrollBarVisibility="Auto" VerticalScrollBarVisibility="Auto"
                      Background="Transparent" BorderThickness="0" Foreground="#E6E9EF"
                      RowBackground="#1D2027" AlternatingRowBackground="#20242B" RowHeight="30" Margin="1">
                <DataGrid.Columns>
                    <DataGridTextColumn Header="SERVER" Binding="{Binding Server}" Width="160" FontWeight="SemiBold"/>
                    <DataGridTemplateColumn Header="RESULT" Width="110" SortMemberPath="Level">
                        <DataGridTemplateColumn.CellTemplate>
                            <DataTemplate>
                                <TextBlock Text="{Binding Result}" Foreground="{Binding Color}" FontWeight="SemiBold"/>
                            </DataTemplate>
                        </DataGridTemplateColumn.CellTemplate>
                    </DataGridTemplateColumn>
                    <DataGridTextColumn Header="NEEDS ATTENTION"  Binding="{Binding Problems}"   Width="300"/>
                    <DataGridTextColumn Header="UPTIME"           Binding="{Binding Uptime}"     Width="70"/>
                    <DataGridTextColumn Header="REBOOT PENDING"   Binding="{Binding Reboot}"     Width="160"/>
                    <DataGridTextColumn Header="LOW DISK SPACE"   Binding="{Binding LowDisk}"    Width="170"/>
                    <DataGridTextColumn Header="AUTOMATIC SERVICES NOT RUNNING" Binding="{Binding Stopped}" Width="260"/>
                    <DataGridTextColumn Header="LAST UPDATE"      Binding="{Binding LastUpdate}" Width="210"/>
                    <DataGridTextColumn Header="OS"               Binding="{Binding OS}"         Width="260"/>
                </DataGrid.Columns>
            </DataGrid>
        </Border>
        <DockPanel Grid.Row="2" Margin="0,14,0,0" LastChildFill="False">
            <TextBlock DockPanel.Dock="Left" VerticalAlignment="Center" Foreground="#646C7B" FontSize="11" TextWrapping="Wrap" MaxWidth="560"
                       Text="Windows servers, read over PowerShell remoting (no extra firewall rules); nothing is changed. Thresholds and services to ignore are in Settings. Double-click a row to select that server."/>
            <Button x:Name="btnHealthClose"  DockPanel.Dock="Right" Style="{StaticResource Btn}" Content="Close" Width="80" IsCancel="True"/>
            <Button x:Name="btnHealthExport" DockPanel.Dock="Right" Style="{StaticResource Btn}" Content="Export CSV..." Margin="0,0,8,0"/>
            <Button x:Name="btnHealthCheck"  DockPanel.Dock="Right" Style="{StaticResource AccentBtn}" Content="Check now" Margin="0,0,8,0"/>
        </DockPanel>
    </Grid>
</Window>
'@

# -----------------------------------------------------------------------------------------
# Discover devices window (see Show-DiscoverWindow). The top part changes with the source
# (only the matching panel is shown); the review list and the import controls are shared.
# Devices already in your server list are shown in grey.
# -----------------------------------------------------------------------------------------
$DiscoverXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Discover devices" Width="1250" Height="720" MinWidth="850" MinHeight="420"
        WindowStartupLocation="CenterOwner" ShowInTaskbar="False"
        Background="#1D2027" Foreground="#E6E9EF" FontFamily="Segoe UI" FontSize="13" UseLayoutRounding="True">
    <Window.Resources>
__STYLES__
    </Window.Resources>
    <Grid Margin="20,16,20,18">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <StackPanel Grid.Row="0" Margin="0,0,0,12">
            <TextBlock Text="Discover devices" FontSize="18" FontWeight="SemiBold"/>
            <TextBlock Text="Find servers and equipment, review them, then import the ones you want. Nothing is added until you click Import selected."
                       Foreground="#8C95A6" TextWrapping="Wrap" Margin="0,4,0,0"/>
            <Grid Margin="0,12,0,0">
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="260"/>
                    <ColumnDefinition Width="12"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="12"/>
                    <ColumnDefinition Width="Auto"/>
                </Grid.ColumnDefinitions>
                <ComboBox x:Name="cbDiscSource" Grid.Column="0"/>
                <!-- One panel per source; Show-DiscoverWindow shows the right one. -->
                <Grid Grid.Column="2">
                    <StackPanel x:Name="pnlScan">
                        <TextBox x:Name="txtScanRanges" ToolTip="e.g. 10.10.20.0/24, 10.10.21.10-80, 10.10.22.5 - up to 4,096 addresses"/>
                        <StackPanel Orientation="Horizontal" Margin="0,6,0,0">
                            <CheckBox x:Name="chkScanPing" Content="Also ping (finds devices with no open ports checked)" IsChecked="True"/>
                            <TextBlock Text="Ports: 22, 23, 80, 443, 636, 3389, 5985, 8006, 8443, 9100" Foreground="#646C7B" FontSize="11" Margin="16,0,0,0" VerticalAlignment="Center"/>
                        </StackPanel>
                    </StackPanel>
                    <Grid x:Name="pnlDnsZone" Visibility="Collapsed">
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="*"/><ColumnDefinition Width="8"/><ColumnDefinition Width="*"/>
                            <ColumnDefinition Width="8"/><ColumnDefinition Width="*"/><ColumnDefinition Width="12"/><ColumnDefinition Width="Auto"/>
                        </Grid.ColumnDefinitions>
                        <TextBox x:Name="txtDnsServer" Grid.Column="0" ToolTip="DNS server (usually a domain controller)"/>
                        <TextBox x:Name="txtDnsZone"   Grid.Column="2" ToolTip="Zone, e.g. contoso.local"/>
                        <TextBox x:Name="txtDnsFilter" Grid.Column="4" ToolTip="Only names containing this text (blank = all)"/>
                        <CheckBox x:Name="chkDnsStatic" Grid.Column="6" Content="Static records only" IsChecked="True" VerticalAlignment="Center"
                                  ToolTip="Records added by hand - usually servers and appliances, not workstations"/>
                    </Grid>
                    <StackPanel x:Name="pnlDhcp" Orientation="Horizontal" Visibility="Collapsed">
                        <TextBox x:Name="txtDhcpServer" Width="300" ToolTip="DHCP server"/>
                        <CheckBox x:Name="chkDhcpReserved" Content="Reservations only" IsChecked="True" Margin="12,0,0,0" VerticalAlignment="Center"
                                  ToolTip="Untick to list every lease too"/>
                    </StackPanel>
                    <StackPanel x:Name="pnlVcenter" Orientation="Horizontal" Visibility="Collapsed">
                        <TextBox x:Name="txtVcenter" Width="300" ToolTip="vCenter address, e.g. vcenter.contoso.local"/>
                        <CheckBox x:Name="chkVcPoweredOn" Content="Powered-on VMs only" IsChecked="True" Margin="12,0,0,0" VerticalAlignment="Center"/>
                        <CheckBox x:Name="chkVcTrust" Content="Accept vCenter's certificate even if this PC does not trust it" Margin="12,0,0,0" VerticalAlignment="Center"/>
                    </StackPanel>
                </Grid>
                <Button x:Name="btnDiscFind" Grid.Column="4" Style="{StaticResource AccentBtn}" Content="Find devices"/>
            </Grid>
            <CheckBox x:Name="chkDiscProbe" Content="Detect device types (connects to each address found on the ports above)" IsChecked="True"
                      Margin="272,8,0,0" Visibility="Collapsed"/>
            <TextBlock x:Name="lblDiscSummary" Foreground="#8C95A6" TextWrapping="Wrap" Margin="0,10,0,0"/>
        </StackPanel>
        <Border Grid.Row="1" Background="#1D2027" BorderBrush="#323845" BorderThickness="1" CornerRadius="8">
            <DataGrid x:Name="gridDisc" AutoGenerateColumns="False" IsReadOnly="True" SelectionMode="Extended"
                      EnableRowVirtualization="True" EnableColumnVirtualization="True"
                      VirtualizingPanel.IsVirtualizing="True" VirtualizingPanel.VirtualizationMode="Recycling"
                      CanUserAddRows="False" CanUserDeleteRows="False" CanUserResizeRows="False"
                      HeadersVisibility="Column" GridLinesVisibility="None"
                      HorizontalScrollBarVisibility="Auto" VerticalScrollBarVisibility="Auto"
                      Background="Transparent" BorderThickness="0" Foreground="#E6E9EF"
                      RowBackground="#1D2027" AlternatingRowBackground="#20242B" RowHeight="30" Margin="1">
                <DataGrid.Columns>
                    <DataGridTemplateColumn Header="NAME" Width="170" SortMemberPath="Name">
                        <DataGridTemplateColumn.CellTemplate>
                            <DataTemplate>
                                <TextBlock Text="{Binding Name}" Foreground="{Binding Color}" FontWeight="SemiBold"/>
                            </DataTemplate>
                        </DataGridTemplateColumn.CellTemplate>
                    </DataGridTemplateColumn>
                    <DataGridTextColumn Header="IP ADDRESS"       Binding="{Binding IP}"       Width="120"/>
                    <DataGridTextColumn Header="DNS NAME"         Binding="{Binding DNS}"      Width="220"/>
                    <DataGridTextColumn Header="TYPE"             Binding="{Binding Type}"     Width="150"/>
                    <DataGridTextColumn Header="DETECTED"         Binding="{Binding Detected}" Width="330"/>
                    <DataGridTextColumn Header="ALREADY IN LIST AS" Binding="{Binding InList}" Width="150"/>
                    <DataGridTextColumn Header="CONTROLLER OF"    Binding="{Binding AttachTo}" Width="150"/>
                    <DataGridTextColumn Header="FOUND IN"         Binding="{Binding Found}"    Width="220"/>
                </DataGrid.Columns>
            </DataGrid>
        </Border>
        <!-- Changing the selected rows before importing -->
        <StackPanel Grid.Row="2" Orientation="Horizontal" Margin="0,12,0,0">
            <Button x:Name="btnDiscSelectNew" Style="{StaticResource Btn}" Content="Select new devices"
                    ToolTip="Select every device that is not in your list yet (Ctrl/Shift+click to change the selection)"/>
            <TextBlock Text="Type of selected:" VerticalAlignment="Center" Margin="18,0,8,0"/>
            <ComboBox x:Name="cbDiscType" Width="190"/>
            <Button x:Name="btnDiscSetType" Style="{StaticResource Btn}" Content="Set" Margin="8,0,0,0"/>
            <TextBlock Text="Put imported devices in group:" VerticalAlignment="Center" Margin="18,0,8,0"/>
            <TextBox x:Name="txtDiscGroup" Width="180"/>
        </StackPanel>
        <DockPanel Grid.Row="3" Margin="0,14,0,0" LastChildFill="False">
            <TextBlock DockPanel.Dock="Left" VerticalAlignment="Center" Foreground="#646C7B" FontSize="11" TextWrapping="Wrap" MaxWidth="620"
                       Text="Types are a best guess - check them before importing. A management controller (iDRAC, iLO...) named after its server, e.g. server01-idrac, is attached to that server instead of being added on its own. Passwords asked for here are never saved."/>
            <Button x:Name="btnDiscClose"  DockPanel.Dock="Right" Style="{StaticResource Btn}" Content="Close" Width="80" IsCancel="True"/>
            <Button x:Name="btnDiscImport" DockPanel.Dock="Right" Style="{StaticResource AccentBtn}" Content="Import selected (0)" Margin="0,0,8,0"/>
        </DockPanel>
    </Grid>
</Window>
'@

# -----------------------------------------------------------------------------------------
# New-Window
# Turns one of the XAML strings above into a real WPF window.
#   1. Inserts the shared styles where __STYLES__ appears.
#   2. Parses the XAML into a Window object.
#   3. Finds every element that has x:Name="..." and stores it in a hashtable, so the code
#      can write $ui.btnConnect instead of $window.FindName('btnConnect') everywhere.
# Names used inside the style templates (such as "hl", "bd", "cbd", "PART_Popup" and
# "PART_Track") cannot be found from the window and come back as $null; those are simply
# skipped.
# Returns @{ Window = <the window>; Controls = <hashtable of named controls> }.
# -----------------------------------------------------------------------------------------
function New-Window([string]$Xaml) {
    $text = $Xaml.Replace('__STYLES__', $Styles)
    $win  = [System.Windows.Markup.XamlReader]::Parse($text)
    $controls = @{}
    foreach ($m in [regex]::Matches($text, 'x:Name="(\w+)"')) {
        $name = $m.Groups[1].Value
        $el = $win.FindName($name)
        if ($el) { $controls[$name] = $el }
    }
    return @{ Window = $win; Controls = $controls }
}

# =========================================================================================
# 5. ADD / EDIT DIALOG LOGIC
# =========================================================================================

# -----------------------------------------------------------------------------------------
# Update-DialogWeb
# Keeps the web page section of the add/edit dialog in step with the other choices:
#   - Web only type: the web page is required, so "has a web page" is ticked and locked.
#   - The protocol/port/path boxes are only usable while "has a web page" is ticked.
#   - lblWebUrl shows the finished link, built by Get-WebUrl from a temporary server object
#     made from what is currently typed in the dialog. That way the preview always matches
#     exactly what Connect / "Open web page" will open later.
# Called whenever the type, the check box, the DNS name, the IP or a web box changes.
# -----------------------------------------------------------------------------------------
function Update-DialogWeb {
    $isWebOnly = [bool]$Dlg.C.rbTypeWeb.IsChecked
    if ($isWebOnly) { $Dlg.C.chkWeb.IsChecked = $true }
    $Dlg.C.chkWeb.IsEnabled = -not $isWebOnly

    $on = [bool]$Dlg.C.chkWeb.IsChecked
    $Dlg.C.pnlWeb.IsEnabled = $on
    if (-not $on) { $Dlg.C.lblWebUrl.Visibility = 'Collapsed'; return }

    $preview = New-ServerObject 'preview' $Dlg.C.txtDns.Text.Trim() $Dlg.C.txtIp.Text.Trim() '' '' '' $false 'WEB' '' `
                                $true ([string]$Dlg.C.cbWebScheme.SelectedItem) $Dlg.C.txtWebPort.Text.Trim() $Dlg.C.txtWebPath.Text.Trim()
    $url = Get-WebUrl $preview
    $Dlg.C.lblWebUrl.Text = $(if ($url) { "Link: $url" } else { 'Link: enter a DNS name or IP address above' })
    $Dlg.C.lblWebUrl.Visibility = 'Visible'
}

# -----------------------------------------------------------------------------------------
# Split-PastedUrl
# Lets the user paste a complete link (for example copied from the browser's address bar,
# https://esxi01.contoso.local:8443/ui/#/host) into the PATH box. If the PATH box holds a
# link starting with http:// or https://, it is split into its parts:
#   protocol -> PROTOCOL drop-down;  port -> PORT box (blank if it is the default);
#   path, query and #fragment -> PATH box;  web page check box -> ticked.
# The link's server name/address goes into DNS NAME (or IP ADDRESS if it is an IP) only
# when both of those are still empty, so it never overwrites what the user typed. If they
# are filled in and differ from the link, a grey note says the link's address was not used.
# Called when the PATH box loses focus, and again just before saving.
# -----------------------------------------------------------------------------------------
function Split-PastedUrl {
    $text = $Dlg.C.txtWebPath.Text.Trim()
    if ($text -notmatch '^https?://') { return }
    $uri = $null
    if (-not [System.Uri]::TryCreate($text, [System.UriKind]::Absolute, [ref]$uri)) { return }

    $Dlg.C.cbWebScheme.SelectedItem = $uri.Scheme.ToLower()
    $Dlg.C.txtWebPort.Text = $(if ($uri.IsDefaultPort) { '' } else { [string]$uri.Port })
    $path = $uri.PathAndQuery + $uri.Fragment
    $Dlg.C.txtWebPath.Text = $(if ($path -eq '/') { '' } else { $path })
    $Dlg.C.chkWeb.IsChecked = $true

    $linkHost = $uri.Host.Trim('[', ']')
    $dns = $Dlg.C.txtDns.Text.Trim()
    $ip  = $Dlg.C.txtIp.Text.Trim()
    if (-not $dns -and -not $ip) {
        $parsed = $null
        if ([System.Net.IPAddress]::TryParse($linkHost, [ref]$parsed)) { $Dlg.C.txtIp.Text = $linkHost }
        else { $Dlg.C.txtDns.Text = $linkHost }
    } elseif ($linkHost -ne $dns -and $linkHost -ne $ip) {
        $Dlg.C.lblInfo.Text = "The pasted link points to '$linkHost'. The DNS name / IP above were kept; the web page uses those."
        $Dlg.C.lblInfo.Visibility = 'Visible'
    }
    Write-Log DEBUG "Dialog: pasted link $text split into scheme $($uri.Scheme), port '$($Dlg.C.txtWebPort.Text)', path '$($Dlg.C.txtWebPath.Text)'"
}

# -----------------------------------------------------------------------------------------
# Show-ServerDialog
# Opens the add/edit window and waits until it is closed (ShowDialog is "modal": the main
# window cannot be used while it is open).
#   - Called with no argument  -> "Add server", empty boxes.
#   - Called with -Server $s   -> "Edit server", boxes pre-filled from $s.
#   - Called with -Prefill $s  -> "Add server", boxes pre-filled from $s (quick connect).
# The type radio buttons switch between Windows, Linux and Web only, showing only the
# options for that type: Windows (admin session, RD Gateway), Linux (SSH key file, jump
# host). Web only also hides "your username", greys out the main PORT box and forces the
# web page on. "Your username" and the SSH key file are personal (personal.json).
# The web page section (Update-DialogWeb, Split-PastedUrl) shows a live preview of the link.
# Returns a hashtable of the entered values when the user clicks Save, or $null when the
# user cancels or closes the window. It does not change the server list itself; the
# caller (Add-Server / Edit-Server) does that.
#
# Why $Dlg is a script-level variable:
#   PowerShell event handlers ({ ... } passed to add_Click) are not closures, so they do not
#   reliably see local variables of the function that created them. Script-level variables
#   are always visible, so the dialog's window, controls, result and the server being edited
#   are kept in $Dlg.
# -----------------------------------------------------------------------------------------
function Show-ServerDialog {
    param($Server, $Prefill)

    $d = New-Window $DialogXaml
    $Dlg.Window = $d.Window
    $Dlg.C      = $d.Controls     # the dialog's named controls, e.g. $Dlg.C.txtName
    $Dlg.Result = $null           # stays $null unless Save succeeds
    $Dlg.Editing = $Server        # the server being edited ($null when adding); used by the
                                  # duplicate check so a server is not compared with itself
    $Dlg.Window.Owner = $window   # centre over, and stay on top of, the main window
    # Never taller than the screen (the content scrolls instead).
    $Dlg.Window.MaxHeight = [System.Windows.SystemParameters]::WorkArea.Height - 40

    # The protocol drop-down only ever has these two entries; https is the default.
    $Dlg.C.cbWebScheme.ItemsSource   = @('https', 'http')
    $Dlg.C.cbWebScheme.SelectedIndex = 0

    # ---- Type radio buttons ----------------------------------------------------------
    # These handlers are added BEFORE the boxes are filled in, so that selecting the Linux
    # or Web-only radio button for an existing server (below) also runs this logic.
    #   Windows: Windows options (admin session, RD Gateway) shown; PORT is the RDP port.
    #   Linux:   Linux options (key file, jump host) shown; PORT is the SSH port.
    #   Web:     neither shown, no own username; PORT is greyed out because the web
    #            section's port is used.
    # Values in a hidden panel are kept while the dialog is open (switching back shows them
    # again) but are not saved for the other types (see Set-ServerFields / the Save handler).
    $Dlg.C.rbTypeRdp.add_Checked({ Invoke-Safely 'Change type' {
        $Dlg.C.pnlDlgRdp.Visibility  = 'Visible'
        $Dlg.C.pnlDlgSsh.Visibility  = 'Collapsed'
        $Dlg.C.pnlDlgUser.Visibility = 'Visible'
        $Dlg.C.txtPort.IsEnabled  = $true
        $Dlg.C.lblPortHint.Text   = 'Leave port blank to use 3389.'
        Update-DialogWeb
    } })
    $Dlg.C.rbTypeSsh.add_Checked({ Invoke-Safely 'Change type' {
        $Dlg.C.pnlDlgRdp.Visibility  = 'Collapsed'
        $Dlg.C.pnlDlgSsh.Visibility  = 'Visible'
        $Dlg.C.pnlDlgUser.Visibility = 'Visible'
        $Dlg.C.txtPort.IsEnabled  = $true
        $Dlg.C.lblPortHint.Text   = 'Leave port blank to use 22.'
        Update-DialogWeb
    } })
    $Dlg.C.rbTypeWeb.add_Checked({ Invoke-Safely 'Change type' {
        $Dlg.C.pnlDlgRdp.Visibility  = 'Collapsed'
        $Dlg.C.pnlDlgSsh.Visibility  = 'Collapsed'
        $Dlg.C.pnlDlgUser.Visibility = 'Collapsed'
        $Dlg.C.txtPort.IsEnabled  = $false
        $Dlg.C.lblPortHint.Text   = 'Web only: the port in the web page section is used.'
        Update-DialogWeb
    } })

    # ---- Management controller -------------------------------------------------------
    $Dlg.C.cbMgmtType.ItemsSource = $MgmtTypes
    $Dlg.C.cbMgmtType.SelectedIndex = 0

    # ---- Display (Windows servers) ----------------------------------------------------
    # The size boxes are only usable for "Window".
    $Dlg.C.cbDisplay.ItemsSource = @('Use the side panel setting', 'Full screen', 'Full screen on all monitors', 'Window')
    $Dlg.C.cbDisplay.SelectedIndex = 0
    $Dlg.C.txtDispW.Text = '1600'; $Dlg.C.txtDispH.Text = '900'
    $Dlg.C.cbDisplay.add_SelectionChanged({
        $isWindow = ($Dlg.C.cbDisplay.SelectedIndex -eq 3)
        $Dlg.C.txtDispW.IsEnabled = $isWindow; $Dlg.C.txtDispH.IsEnabled = $isWindow
    })
    $Dlg.C.txtDispW.IsEnabled = $false; $Dlg.C.txtDispH.IsEnabled = $false

    # ---- SSH key file Browse button --------------------------------------------------
    $Dlg.C.btnKeyFile.add_Click({ Invoke-Safely 'Choose key file' {
        $picker = New-Object Microsoft.Win32.OpenFileDialog
        $picker.Title  = 'Choose your SSH private key'
        $picker.Filter = 'PuTTY private key (*.ppk)|*.ppk|All files (*.*)|*.*'
        if ($Dlg.C.txtKeyFile.Text.Trim() -and (Test-Path -LiteralPath $Dlg.C.txtKeyFile.Text.Trim())) {
            $picker.InitialDirectory = Split-Path -Parent $Dlg.C.txtKeyFile.Text.Trim()
        }
        if ($picker.ShowDialog($Dlg.Window)) { $Dlg.C.txtKeyFile.Text = $picker.FileName }
    } })

    # ---- Web page section ------------------------------------------------------------
    # Any change that affects the link refreshes the preview (Update-DialogWeb).
    # Leaving the PATH box splits a pasted complete link into its parts (Split-PastedUrl).
    $Dlg.C.chkWeb.add_Checked({   Invoke-Safely 'Web page option' { Update-DialogWeb } })
    $Dlg.C.chkWeb.add_Unchecked({ Invoke-Safely 'Web page option' { Update-DialogWeb } })
    $Dlg.C.cbWebScheme.add_SelectionChanged({ Invoke-Safely 'Web link preview' { Update-DialogWeb } })
    foreach ($box in 'txtDns', 'txtIp', 'txtWebPort', 'txtWebPath') {
        $Dlg.C[$box].add_TextChanged({ Invoke-Safely 'Web link preview' { Update-DialogWeb } })
    }
    $Dlg.C.txtWebPath.add_LostFocus({ Invoke-Safely 'Read pasted link' { Split-PastedUrl } })

    # Edit mode ($Server): edit that server. Prefill mode ($Prefill, used by quick connect's
    # "save this server?"): an ADD dialog that starts filled in. Both copy the values into
    # the boxes the same way; only the title and $Dlg.Editing differ.
    $source = $(if ($Server) { $Server } else { $Prefill })
    if ($source) {
        if ($Server) {
            $Dlg.Window.Title    = 'Edit server'
            $Dlg.C.dlgTitle.Text = 'Edit server'
        } else {
            $Dlg.Window.Title = 'Add server'
        }
        $Server = $source
        $Dlg.C.txtName.Text    = $Server.Name
        $Dlg.C.txtDns.Text     = $Server.DNS
        $Dlg.C.txtIp.Text      = $Server.IP
        $Dlg.C.txtGroup.Text   = $Server.Group
        $Dlg.C.txtNotes.Text   = $Server.Notes
        $Dlg.C.chkAdmin.IsChecked = [bool]$Server.Admin
        $Dlg.C.txtPort.Text    = $Server.Port
        $Dlg.C.chkWeb.IsChecked = [bool]$Server.WebEnabled
        $Dlg.C.cbWebScheme.SelectedItem = $(if ($Server.WebScheme -eq 'http') { 'http' } else { 'https' })
        $Dlg.C.txtWebPort.Text = $Server.WebPort
        $Dlg.C.txtWebPath.Text = $Server.WebPath
        $Dlg.C.txtMyUser.Text  = $Server.MyUsername
        $Dlg.C.txtGateway.Text = $Server.Gateway
        $Dlg.C.txtKeyFile.Text = $Server.KeyFile
        $Dlg.C.txtJump.Text    = $Server.JumpHost
        $Dlg.C.txtCertPorts.Text = $Server.CertPorts
        $Dlg.C.txtMgmtAddress.Text = $Server.MgmtAddress
        $Dlg.C.txtMgmtPort.Text    = $Server.MgmtPort
        if ($Server.MgmtType -and $MgmtTypes -contains $Server.MgmtType) { $Dlg.C.cbMgmtType.SelectedItem = $Server.MgmtType }
        switch -Regex ([string]$Server.Display) {
            '^Full$'  { $Dlg.C.cbDisplay.SelectedIndex = 1 }
            '^Multi$' { $Dlg.C.cbDisplay.SelectedIndex = 2 }
            '^Window:(\d+)x(\d+)$' { $Dlg.C.cbDisplay.SelectedIndex = 3; $Dlg.C.txtDispW.Text = $Matches[1]; $Dlg.C.txtDispH.Text = $Matches[2] }
        }
        if ($Server.IsSsh) { $Dlg.C.rbTypeSsh.IsChecked = $true }
        if ($Server.IsWeb) { $Dlg.C.rbTypeWeb.IsChecked = $true }
    } else {
        $Dlg.Window.Title = 'Add server'
    }
    # Set the web section's starting state (enabled/disabled boxes and the link preview).
    Update-DialogWeb

    # ---- Resolve button --------------------------------------------------------------
    # If a DNS name is filled in, look up its IP address (preferring IPv4).
    # Otherwise, if only an IP is filled in, find its name with Resolve-NameFromIp, which
    # tries reverse DNS first, then "ping -a", then NetBIOS.
    # Errors are shown in red; "Looking up..." and any notes about how the name was found are
    # shown in grey (lblInfo).
    # The ping and NetBIOS steps can take a few seconds if the server does not answer. The
    # dialog shows a wait cursor and "Looking up..." during that time; Dispatcher.Invoke at
    # Background priority makes WPF draw that text before the lookup starts (same idea as
    # Update-UI).
    # This handler has its own try/catch (every failure is shown in the dialog and logged),
    # so it is not wrapped in Invoke-Safely.
    $Dlg.C.btnResolve.add_Click({
        $Dlg.C.lblError.Visibility = 'Collapsed'
        $Dlg.C.lblInfo.Visibility  = 'Collapsed'
        $dns = $Dlg.C.txtDns.Text.Trim()
        $ip  = $Dlg.C.txtIp.Text.Trim()
        $Dlg.Window.Cursor = [System.Windows.Input.Cursors]::Wait
        $Dlg.C.btnResolve.IsEnabled = $false
        try {
            if ($dns) {
                # Name -> IP. InterNetwork = IPv4. Fall back to any address (IPv6) if there is no IPv4.
                try {
                    $all = [System.Net.Dns]::GetHostAddresses($dns)
                } catch {
                    throw "No DNS record was found for '$dns'. If you typed a short name, try the full name (for example server01.contoso.local)."
                }
                $addr = $all | Where-Object { $_.AddressFamily -eq 'InterNetwork' } | Select-Object -First 1
                if (-not $addr) { $addr = $all | Select-Object -First 1 }
                if ($addr) { $Dlg.C.txtIp.Text = $addr.IPAddressToString } else { throw "No address found for $dns" }
            } elseif ($ip) {
                # IP -> name. Check the IP is valid first so a typo gets a clear message.
                $parsedIp = $null
                if (-not [System.Net.IPAddress]::TryParse($ip, [ref]$parsedIp)) { throw "'$ip' is not a valid IP address." }

                $Dlg.C.lblInfo.Text = "Looking up $ip..."
                $Dlg.C.lblInfo.Visibility = 'Visible'
                $Dlg.Window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)

                $found = Resolve-NameFromIp $ip
                $Dlg.C.txtDns.Text = $found.Name
                if ($found.Note) { $Dlg.C.lblInfo.Text = $found.Note }
                else             { $Dlg.C.lblInfo.Visibility = 'Collapsed' }
            } else {
                throw 'Enter a DNS name or an IP address first.'
            }
        } catch {
            # .NET often wraps the useful message inside an InnerException; show that if present.
            $msg = $_.Exception.Message
            if ($_.Exception.InnerException) { $msg = $_.Exception.InnerException.Message }
            Write-Log INFO "Resolve failed (DNS name '$dns', IP '$ip'): $msg"
            $Dlg.C.lblInfo.Visibility  = 'Collapsed'
            $Dlg.C.lblError.Text = "Could not resolve: $msg"
            $Dlg.C.lblError.Visibility = 'Visible'
        } finally {
            $Dlg.Window.Cursor = $null
            $Dlg.C.btnResolve.IsEnabled = $true
        }
    })

    # ---- Save button -----------------------------------------------------------------
    # Validates the input. If anything is wrong, show the message and keep the dialog open.
    # Rules: a display name is required; at least one of DNS name / IP is required; if an
    # IP is entered it must be a valid IPv4 or IPv6 address; if a port (main or web) is
    # entered it must be a whole number from 1 to 65535. A complete link left in the PATH box
    # is split into its parts first (Split-PastedUrl), in case the box never lost focus.
    # Then the duplicate check runs (Find-DuplicateServers) and warns about any other server
    # with the same name, DNS name or IP address.
    # Wrapped in Invoke-Safely (section 6) so an unexpected error is logged, not lost.
    $Dlg.C.btnSave.add_Click({ Invoke-Safely 'Save server details' {
        Split-PastedUrl
        $name = $Dlg.C.txtName.Text.Trim()
        $dns  = $Dlg.C.txtDns.Text.Trim()
        $ip   = $Dlg.C.txtIp.Text.Trim()
        $err  = $null
        $parsed = $null
        if (-not $name)                 { $err = 'Please enter a display name.' }
        elseif (-not $dns -and -not $ip) { $err = 'Enter a DNS name, an IP address, or both.' }
        elseif ($ip -and -not [System.Net.IPAddress]::TryParse($ip, [ref]$parsed)) { $err = "'$ip' is not a valid IP address." }
        else {
            # The main PORT box is only checked while it is in use (not for Web-only servers).
            $port = $Dlg.C.txtPort.Text.Trim()
            $portNum = 0
            if ($Dlg.C.txtPort.IsEnabled -and $port -and -not ([int]::TryParse($port, [ref]$portNum) -and $portNum -ge 1 -and $portNum -le 65535)) {
                $err = "'$port' is not a valid port. Use a number from 1 to 65535, or leave it blank."
            }
            # Linux options: the key file must exist; the jump host must look like
            # [user@]host[:port].
            $keyFile = $Dlg.C.txtKeyFile.Text.Trim()
            $jump    = $Dlg.C.txtJump.Text.Trim()
            $certPorts = $Dlg.C.txtCertPorts.Text.Trim()
            if ($Dlg.C.rbTypeSsh.IsChecked -and $keyFile -and -not (Test-Path -LiteralPath $keyFile)) {
                $err = "The SSH key file was not found: $keyFile"
            } elseif ($Dlg.C.rbTypeRdp.IsChecked -and $Dlg.C.cbDisplay.SelectedIndex -eq 3 -and
                      -not ((Test-WindowSize $Dlg.C.txtDispW.Text 640) -and (Test-WindowSize $Dlg.C.txtDispH.Text 480))) {
                $err = 'The window size must be at least 640 x 480 (and at most 8192).'
            } elseif ($Dlg.C.txtMgmtAddress.Text.Trim() -match '\s|^[a-z]+://') {
                $err = 'The management address must be just a DNS name or IP address (no spaces, no https://).'
            } elseif ($Dlg.C.txtMgmtPort.Text.Trim() -and -not (Test-PortList $Dlg.C.txtMgmtPort.Text.Trim())) {
                $err = 'The management port must be a number from 1 to 65535, or blank for 443.'
            } elseif ($certPorts -and -not (Test-PortList $certPorts)) {
                $err = "Certificate ports must be port numbers (1-65535) separated by commas, e.g. 636, 8443."
            } elseif ($Dlg.C.rbTypeSsh.IsChecked -and $jump -and $jump -notmatch '^([^@\s]+@)?[^@\s:]+(:\d{1,5})?$') {
                $err = "The jump host '$jump' is not in the form [user@]host[:port]."
            }
            $webPort = $Dlg.C.txtWebPort.Text.Trim()
            if (-not $err -and $Dlg.C.chkWeb.IsChecked -and $webPort -and
                -not ([int]::TryParse($webPort, [ref]$portNum) -and $portNum -ge 1 -and $portNum -le 65535)) {
                $err = "'$webPort' is not a valid web page port. Use a number from 1 to 65535, or leave it blank."
            }
        }

        if ($err) {
            $Dlg.C.lblError.Text = $err
            $Dlg.C.lblError.Visibility = 'Visible'
            return
        }

        # Duplicate check: warn if another server already has the same name, DNS name or IP.
        # When editing, only the fields that were actually changed are checked, so editing
        # the notes of a server that was already knowingly saved as a duplicate does not
        # warn again every time.
        # The warning lets the user go back (No - the default, so pressing Enter is safe) or
        # save anyway (Yes), because a few cases are legitimate, e.g. two web pages on the
        # same IP with different ports. Both the warning and the choice are logged.
        $old = $Dlg.Editing
        $checkName = $(if (-not $old -or $name -ne $old.Name)                     { $name } else { '' })
        $checkDns  = $(if (-not $old -or -not (Test-SameDnsName $dns $old.DNS))   { $dns }  else { '' })
        $checkIp   = $(if (-not $old -or -not (Test-SameIp $ip $old.IP))          { $ip }   else { '' })
        $dupes = @(Find-DuplicateServers -Name $checkName -DNS $checkDns -IP $checkIp -Exclude $old)
        if ($dupes.Count -gt 0) {
            $list = Format-DuplicateList $dupes
            Write-Log WARN "Duplicate warning while saving '$name': $($list -replace "`n", ' ' -replace '\s+', ' ')"
            $answer = [System.Windows.MessageBox]::Show($Dlg.Window,
                "A server already exists with the same details:`n`n$list`n`nDo you want to save '$name' anyway?`n`nChoose No to go back and change it.",
                'Possible duplicate server', 'YesNo', 'Warning', 'No')
            if ($answer -ne 'Yes') {
                Write-Log INFO "Duplicate warning: user went back to change '$name'"
                return
            }
            Write-Log INFO "Duplicate warning: user chose to save '$name' anyway"
        }

        # Store the result for Show-ServerDialog to return, then close the dialog.
        # Setting DialogResult on a modal window closes it automatically.
        $Dlg.Result = @{
            Name  = $name
            DNS   = $dns
            IP    = $ip
            Group = $Dlg.C.txtGroup.Text.Trim()
            Notes = $Dlg.C.txtNotes.Text.Trim()
            Admin = [bool]$Dlg.C.chkAdmin.IsChecked
            Type  = $(if ($Dlg.C.rbTypeSsh.IsChecked) { 'SSH' } elseif ($Dlg.C.rbTypeWeb.IsChecked) { 'WEB' } else { 'RDP' })
            Port  = $Dlg.C.txtPort.Text.Trim()
            WebEnabled = [bool]$Dlg.C.chkWeb.IsChecked
            WebScheme  = [string]$Dlg.C.cbWebScheme.SelectedItem
            WebPort    = $Dlg.C.txtWebPort.Text.Trim()
            WebPath    = $Dlg.C.txtWebPath.Text.Trim()
            Gateway    = $Dlg.C.txtGateway.Text.Trim()
            JumpHost   = $Dlg.C.txtJump.Text.Trim()
            CertPorts  = (ConvertTo-PortList $Dlg.C.txtCertPorts.Text) -join ', '
            MgmtType    = $(if ($Dlg.C.txtMgmtAddress.Text.Trim()) { [string]$Dlg.C.cbMgmtType.SelectedItem } else { '' })
            MgmtAddress = $Dlg.C.txtMgmtAddress.Text.Trim()
            MgmtPort    = $(if ($Dlg.C.txtMgmtAddress.Text.Trim()) { $Dlg.C.txtMgmtPort.Text.Trim() } else { '' })
            # Personal values - saved by the caller in personal.json, not in servers.json.
            # Not used for Web-only servers (they have no username / key).
            MyUsername = $(if ($Dlg.C.rbTypeWeb.IsChecked) { '' } else { $Dlg.C.txtMyUser.Text.Trim() })
            KeyFile    = $(if ($Dlg.C.rbTypeSsh.IsChecked) { $Dlg.C.txtKeyFile.Text.Trim() } else { '' })
            Display    = $(if (-not $Dlg.C.rbTypeRdp.IsChecked) { '' } else {
                             @('', 'Full', 'Multi', "Window:$($Dlg.C.txtDispW.Text.Trim())x$($Dlg.C.txtDispH.Text.Trim())")[$Dlg.C.cbDisplay.SelectedIndex] })
        }
        $Dlg.Window.DialogResult = $true
    } })

    # Cancel needs no handler: IsCancel="True" in the XAML closes the dialog on its own.

    # Put the cursor in the Name box once the dialog has been drawn.
    $Dlg.Window.add_ContentRendered({ $Dlg.C.txtName.Focus() | Out-Null })

    # Blocks here until the dialog closes.
    [void]$Dlg.Window.ShowDialog()
    return $Dlg.Result
}

# -----------------------------------------------------------------------------------------
# Settings window logic
# $SetRows links each folder setting to its text box and hint line in the Settings window.
# $SetLabels gives each one a readable name for messages.
# -----------------------------------------------------------------------------------------
$SetRows = @{
    DataFolder   = @{ Box = 'txtDataFolder';          Hint = 'hintDataFolder' }
    LogFolder    = @{ Box = 'txtLogFolder';           Hint = 'hintLogFolder' }
    SshLogFolder = @{ Box = 'txtSshLogFolderSetting'; Hint = 'hintSshFolder' }
}
$SetLabels = @{
    DataFolder   = 'Server list folder'
    LogFolder    = 'Application log folder'
    SshLogFolder = 'SSH session log folder'
}

# -----------------------------------------------------------------------------------------
# Select-SettingsFolder
# "Browse..." in the Settings window: opens the Windows folder picker (Windows Forms,
# because WPF has none), starting at the folder currently in that row's box, and puts the
# chosen folder in the box. Nothing is saved until Save is clicked.
# -----------------------------------------------------------------------------------------
function Select-SettingsFolder([string]$Key) {
    Add-Type -AssemblyName System.Windows.Forms
    $box = $Set.C[$SetRows[$Key].Box]
    $picker = New-Object System.Windows.Forms.FolderBrowserDialog
    $picker.Description = "Choose the $($SetLabels[$Key].ToLower())"
    $picker.ShowNewFolderButton = $true
    if (Test-Path -LiteralPath $box.Text.Trim()) { $picker.SelectedPath = $box.Text.Trim() }
    if ($picker.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) { $box.Text = $picker.SelectedPath }
}

# -----------------------------------------------------------------------------------------
# Open-FolderInExplorer
# "Open" in the Settings window: opens the folder typed in that row in File Explorer. If it
# does not exist yet, says so instead (it is created when Save is clicked).
# -----------------------------------------------------------------------------------------
function Open-FolderInExplorer([string]$Folder) {
    $Folder = [Environment]::ExpandEnvironmentVariables($Folder.Trim())
    if (-not $Folder -or -not (Test-Path -LiteralPath $Folder)) {
        [System.Windows.MessageBox]::Show($Set.Window, "This folder does not exist yet:`n$Folder`n`nIt will be created when you click Save.",
            'Settings', 'OK', 'Information') | Out-Null
        return
    }
    Start-Process -FilePath (Join-Path $env:SystemRoot 'explorer.exe') -ArgumentList "`"$Folder`""
}

# -----------------------------------------------------------------------------------------
# Save-SettingsWindow
# "Save" in the Settings window. Steps, stopping at the first problem:
#   1. Read the three boxes. An empty box means the default folder. Environment variables
#      such as %USERNAME% are expanded, so one shared setting can give each person their
#      own folder (e.g. \\server\logs\%USERNAME%).
#   2. Check each folder is a full path and can actually be written to (Test-FolderWritable,
#      which also creates missing folders). Any problems are listed in red and nothing is
#      changed.
#   3. Server list: if its folder changed, Move-ServerList saves or switches the list (and
#      asks first if a list already exists there). Cancelling that question stops here.
#   4. Application log: if its folder changed, logging continues in the new folder
#      (Set-LogFolderInUse).
#   5. SSH session logs: new transcripts go to the new folder from the next connection.
#   6. The choices are stored in settings.json. A folder equal to the default is stored as
#      "" so it keeps following the default (for example if Documents moves).
#   7. The other options are stored too: backup days, connection record, SSH transcript
#      days and plain-text copy, automatic status check interval, certificate warning days
#      and check interval, tray icon, minimize to tray, global hotkey (checked with
#      ConvertFrom-HotKeyText) and update source. The tray icon and hotkey change at once. The
#      numbers are checked in step 2 (whole numbers in range). Afterwards read-only mode is
#      re-checked (the server list may now be somewhere else) and the automatic check timer
#      is restarted with the new interval.
# -----------------------------------------------------------------------------------------
function Save-SettingsWindow {
    $Set.C.lblSetError.Visibility = 'Collapsed'
    $new = @{}; $problems = @()
    # Numbers: name of the box, label for messages, largest value allowed.
    $numbers = @{}
    foreach ($n in @(@('SshLogDays', 'txtSshLogDays', 'SSH transcript days', 3650),
                     @('BackupDays', 'txtBackupDays', 'Backup days', 3650),
                     @('AutoCheckMinutes', 'txtAutoCheck', 'Status check minutes', 1440),
                     @('CertWarnDays', 'txtCertWarn', 'Certificate warning days', 3650),
                     @('CertCheckHours', 'txtCertHours', 'Certificate check hours', 720),
                     @('CaDays', 'txtCaDays', 'CA days', 3650),
                     @('HealthDiskPercent', 'txtHealthDisk', 'Health disk %', 99),
                     @('HealthUptimeDays', 'txtHealthUptime', 'Health uptime days', 3650),
                     @('HealthPatchDays', 'txtHealthPatch', 'Health update days', 3650))) {
        $value = 0
        if (-not [int]::TryParse($Set.C[$n[1]].Text.Trim(), [ref]$value) -or $value -lt 0 -or $value -gt $n[3]) {
            $problems += "$($n[2]): enter a whole number from 0 to $($n[3])."
        } else { $numbers[$n[0]] = $value }
    }
    $updateSource = [Environment]::ExpandEnvironmentVariables($Set.C.txtUpdateSource.Text.Trim())
    foreach ($key in 'DataFolder', 'LogFolder', 'SshLogFolder') {
        $value = $Set.C[$SetRows[$key].Box].Text.Trim()
        if (-not $value) { $value = Get-DefaultFolder $key }
        $value = [Environment]::ExpandEnvironmentVariables($value)
        if (-not [System.IO.Path]::IsPathRooted($value)) {
            $problems += "$($SetLabels[$key]): '$value' is not a full path. Use for example C:\Folder or \\server\share\Folder."
            continue
        }
        $problem = Test-FolderWritable $value
        if ($problem) { $problems += "$($SetLabels[$key]): cannot use '$value' - $problem"; continue }
        $new[$key] = $value
    }
    $hotKeyText = $Set.C.txtHotKey.Text.Trim()
    if ($hotKeyText -and -not (ConvertFrom-HotKeyText $hotKeyText)) {
        $problems += "Global hotkey: '$hotKeyText' is not valid. Use modifiers (Ctrl, Alt, Shift, Win) and one letter, digit or F1-F24, e.g. Ctrl+Alt+R."
    }
    if ($updateSource -and -not [System.IO.Path]::IsPathRooted($updateSource)) {
        $problems += "Update from: '$updateSource' is not a full path to RDP-Launcher.ps1."
    }
    if ($problems) {
        $Set.C.lblSetError.Text = $problems -join "`n"
        $Set.C.lblSetError.Visibility = 'Visible'
        Write-Log WARN ("Settings not saved: " + ($problems -join ' | '))
        return
    }

    if (-not (Move-ServerList $new.DataFolder)) {
        Write-Log INFO 'Settings: server list move cancelled by the user; nothing changed'
        return
    }
    Set-LogFolderInUse $new.LogFolder

    foreach ($key in @($new.Keys)) {
        $state.Settings[$key] = $(if (Test-SameFolder $new[$key] (Get-DefaultFolder $key)) { '' } else { $new[$key] })
    }
    foreach ($key in @($numbers.Keys)) { $state.Settings[$key] = $numbers[$key] }
    $state.Settings.AuditLog     = [bool]$Set.C.chkAuditLog.IsChecked
    $state.Settings.SshCleanCopy = [bool]$Set.C.chkSshCleanCopy.IsChecked
    $state.Settings.UpdateSource = $updateSource
    $state.Settings.AskToolCredentials = [bool]$Set.C.chkAskToolCreds.IsChecked
    $state.Settings.ShowClassicTools   = [bool]$Set.C.chkClassicTools.IsChecked
    $state.Settings.HealthIgnoreServices = $Set.C.txtHealthIgnore.Text.Trim()
    $state.Settings.TrayIcon       = [bool]$Set.C.chkTrayIcon.IsChecked
    $state.Settings.MinimizeToTray = [bool]$Set.C.chkMinToTray.IsChecked
    $state.Settings.HotKey         = $hotKeyText
    Save-Settings
    Set-TrayIcon
    Set-GlobalHotkey
    Update-Selection   # show or hide the classic MMC tools
    Update-ReadOnlyState
    Set-AutoCheckTimer
    Set-CertCheckTimer
    # The warning days may have changed: recolour the CERT column.
    foreach ($srv in $state.Servers) { if ($state.CertResults.ContainsKey($srv.Id)) { Set-CertDisplay $srv $state.CertResults[$srv.Id] } }
    $ui.gridServers.Items.Refresh()
    $ui.txtSshLogFolder.Text = "Saved in: $(Get-SshLogFolder)"
    Write-Log INFO "Settings saved. Server list: $ServersFile | Application log: $LogFile | SSH session logs: $(Get-SshLogFolder)"
    Write-Log INFO ("Settings: backups {0} days, connection record {1}, SSH transcripts {2} days, plain-text copy {3}, status check every {4} min, certificates warn {5} days / check every {6} h, update from '{7}'" -f
        $state.Settings.BackupDays, $(if ($state.Settings.AuditLog) { 'on' } else { 'off' }), $state.Settings.SshLogDays,
        $(if ($state.Settings.SshCleanCopy) { 'on' } else { 'off' }), $state.Settings.AutoCheckMinutes,
        $state.Settings.CertWarnDays, $state.Settings.CertCheckHours, $state.Settings.UpdateSource)
    Set-Status 'Settings saved.'
    $Set.Window.DialogResult = $true
}

# -----------------------------------------------------------------------------------------
# Show-SettingsWindow
# Opens the Settings window ("Settings" button in the header). Fills each row with the
# folder currently chosen and the other options with their current values (SSH transcript
# days and plain-text copy, backup days, certificate options, tray icon and hotkey,
# connection record, status check interval, update source), writes the default and a short explanation under each folder row, and
# notes when a chosen folder was not available at start-up (so this session is using the
# default instead). Waits until the window is closed; Save-SettingsWindow does the work.
# Every button handler goes through Invoke-Safely. The row buttons read their row's setting
# name from $sender.Tag, so one handler serves all three rows.
# -----------------------------------------------------------------------------------------
function Show-SettingsWindow {
    $w = New-Window $SettingsXaml
    $Set.Window = $w.Window
    $Set.C      = $w.Controls
    $Set.Window.Owner = $window
    $Set.Window.MaxHeight = [System.Windows.SystemParameters]::WorkArea.Height - 40

    foreach ($key in $SetRows.Keys) { $Set.C[$SetRows[$key].Box].Text = Get-ConfiguredFolder $key }
    $Set.C.txtSshLogDays.Text       = [string]$state.Settings.SshLogDays
    $Set.C.chkSshCleanCopy.IsChecked = [bool]$state.Settings.SshCleanCopy
    $Set.C.txtBackupDays.Text       = [string]$state.Settings.BackupDays
    $Set.C.chkAuditLog.IsChecked    = [bool]$state.Settings.AuditLog
    $Set.C.txtAutoCheck.Text        = [string]$state.Settings.AutoCheckMinutes
    $Set.C.txtCertWarn.Text         = [string]$state.Settings.CertWarnDays
    $Set.C.txtCertHours.Text        = [string]$state.Settings.CertCheckHours
    $Set.C.chkAskToolCreds.IsChecked = [bool]$state.Settings.AskToolCredentials
    $Set.C.chkClassicTools.IsChecked = [bool]$state.Settings.ShowClassicTools
    $Set.C.txtCaDays.Text           = [string]$state.Settings.CaDays
    $Set.C.txtHealthDisk.Text       = [string]$state.Settings.HealthDiskPercent
    $Set.C.txtHealthUptime.Text     = [string]$state.Settings.HealthUptimeDays
    $Set.C.txtHealthPatch.Text      = [string]$state.Settings.HealthPatchDays
    $Set.C.txtHealthIgnore.Text     = [string]$state.Settings.HealthIgnoreServices
    $Set.C.chkTrayIcon.IsChecked    = [bool]$state.Settings.TrayIcon
    $Set.C.chkMinToTray.IsChecked   = [bool]$state.Settings.MinimizeToTray
    $Set.C.txtHotKey.Text           = [string]$state.Settings.HotKey
    $Set.C.txtUpdateSource.Text     = [string]$state.Settings.UpdateSource

    $dataHint = "Default: $(Get-DefaultFolder 'DataFolder'). Point this at a shared folder (for example \\server\share\RDP Launcher) and a team can use one server list: it refreshes by itself when someone else changes it, and changes are combined safely. People who only connect need read access; people who edit need modify access."
    if (-not (Test-SameFolder (Split-Path -Parent $ServersFile) (Get-ConfiguredFolder 'DataFolder'))) {
        $dataHint += " NOTE: this folder was not available when the app started, so this session is using $(Split-Path -Parent $ServersFile)."
    }
    $logHint = "Default: $(Get-DefaultFolder 'LogFolder'). The log continues in the new folder; the old log file stays where it is."
    if (-not (Test-SameFolder $LogFolderInUse (Get-ConfiguredFolder 'LogFolder'))) {
        $logHint += " NOTE: this folder was not available when the app started, so this session is logging to $LogFolderInUse."
    }
    $Set.C.hintDataFolder.Text = $dataHint
    $Set.C.hintLogFolder.Text  = $logHint
    $Set.C.hintSshFolder.Text  = "Default: $(Get-DefaultFolder 'SshLogFolder'). Existing transcripts stay where they are; new SSH sessions are saved in the new folder. %USERNAME% can be used in any of these paths."
    $Set.C.txtFixedFiles.Text  = "Always kept in $AppDir (cannot be moved): settings.json - your usernames, preferences and these choices; the app has to read it before it knows any other location, and it stays personal even if the server list is shared. personal.json - your favorites and your own usernames / key files per server. history.json - when you last connected to each server. error.log - start-up errors."

    foreach ($name in 'btnBrowseData', 'btnBrowseLog', 'btnBrowseSsh') {
        $Set.C[$name].add_Click({ param($sender, $e) Invoke-Safely 'Browse for folder' { Select-SettingsFolder $sender.Tag } })
    }
    foreach ($name in 'btnDefaultData', 'btnDefaultLog', 'btnDefaultSsh') {
        $Set.C[$name].add_Click({ param($sender, $e) Invoke-Safely 'Use default folder' { $Set.C[$SetRows[$sender.Tag].Box].Text = Get-DefaultFolder $sender.Tag } })
    }
    foreach ($name in 'btnOpenData', 'btnOpenAppLog', 'btnOpenSsh') {
        $Set.C[$name].add_Click({ param($sender, $e) Invoke-Safely 'Open folder' { Open-FolderInExplorer $Set.C[$SetRows[$sender.Tag].Box].Text } })
    }
    # Backups: open the folder, or restore one (the list in use, not the folder typed above).
    $Set.C.btnOpenBackups.add_Click({ Invoke-Safely 'Open backups' {
        $backupFolder = Join-Path (Split-Path -Parent $ServersFile) 'Backups'
        if (Test-Path -LiteralPath $backupFolder) { Open-FolderInExplorer $backupFolder }
        else {
            [System.Windows.MessageBox]::Show($Set.Window, "No backups have been made yet. The first one is made the first time the server list is changed (on each day it is changed).",
                'Backups', 'OK', 'Information') | Out-Null
        }
    } })
    $Set.C.btnRestoreBackup.add_Click({ Invoke-Safely 'Restore a backup' {
        if (-not (Test-ListWritable)) { return }
        $picker = New-Object Microsoft.Win32.OpenFileDialog
        $picker.Title  = 'Choose a server list backup to restore'
        $picker.Filter = 'Server list backups (servers_*.json)|servers_*.json|All JSON files (*.json)|*.json'
        $backupFolder = Join-Path (Split-Path -Parent $ServersFile) 'Backups'
        if (Test-Path -LiteralPath $backupFolder) { $picker.InitialDirectory = $backupFolder }
        if (-not $picker.ShowDialog($Set.Window)) { return }
        $answer = [System.Windows.MessageBox]::Show($Set.Window,
            "Replace the WHOLE server list with this backup?`n`n$($picker.FileName)`n`nEveryone using this list will see the change. A copy of the current list is kept in the Backups folder first.",
            'Restore a backup', 'YesNo', 'Warning', 'No')
        if ($answer -ne 'Yes') { return }
        $count = Restore-ServerBackup $picker.FileName
        [System.Windows.MessageBox]::Show($Set.Window, "The server list was restored: $count servers.", 'Restore a backup', 'OK', 'Information') | Out-Null
    } })
    # Update source: pick the master copy of the script.
    $Set.C.btnBrowseUpdate.add_Click({ Invoke-Safely 'Choose update source' {
        $picker = New-Object Microsoft.Win32.OpenFileDialog
        $picker.Title  = 'Choose the master copy of RDP-Launcher.ps1'
        $picker.Filter = 'PowerShell script (*.ps1)|*.ps1'
        if ($picker.ShowDialog($Set.Window)) { $Set.C.txtUpdateSource.Text = $picker.FileName }
    } })
    $Set.C.btnSetSave.add_Click({ Invoke-Safely 'Save settings' { Save-SettingsWindow } })
    # Cancel needs no handler: IsCancel="True" closes the window without saving.

    [void]$Set.Window.ShowDialog()
}

# =========================================================================================
# 6. MAIN WINDOW LOGIC
# =========================================================================================

# Build the main window from its XAML.
#   $window - the Window object itself
#   $ui     - hashtable of its named controls, e.g. $ui.gridServers, $ui.txtUser
$main   = New-Window $MainXaml
$window = $main.Window
$ui     = $main.Controls

# The entries of the two menus (the server list's right-click menu and the Import... menu)
# are looked up separately and added to $ui. A ContextMenu is not part of the window's
# visual tree, so depending on the Windows/.NET version FindName in New-Window may not find
# them. Taking them straight from the menu always works. Named separators are included,
# because Update-ContextMenu hides one of them.
$ui['ctxServer'] = $ui.gridServers.ContextMenu
$ui['ctxImport'] = $ui.btnImport.ContextMenu
$ui['ctxColumns'] = $window.FindResource('ColumnMenu')   # the column header menu (a resource)
foreach ($menu in $ui.ctxServer, $ui.ctxImport) {
    foreach ($item in $menu.Items) {
        if ($item -is [System.Windows.FrameworkElement] -and $item.Name) { $ui[$item.Name] = $item }
    }
}

# Shows a message in the status bar at the bottom left.
function Set-Status([string]$Text) { $ui.txtStatus.Text = $Text }

# -----------------------------------------------------------------------------------------
# Invoke-Safely
# Runs the code behind a button, key or other event, and catches any unexpected error.
# Nearly every event handler goes through this: section 7, the add/edit dialog, the
# Settings window and the Active Directory import window. The exceptions are the two
# one-line handlers that only grey out the width/height boxes, the "put the cursor here"
# ContentRendered handlers, the dialog's Resolve button (it has its own try/catch), the
# Cancel button of the AD window (one line), the timers (each has its own try/catch and
# only logs, because a message box every few seconds would be worse than the error) and
# the WPF safety net (which logs on its own).
#
# Why: when code inside a WPF event handler fails, PowerShell only prints the error to the
# console, and the console is hidden when the app is started from the desktop shortcut.
# The action would just silently not happen. With Invoke-Safely the error is:
#   - written to the log as ERROR, with the script line where it happened,
#   - shown to the user in a message box that points them to the log.
# The mouse cursor is also reset, in case the failed action had set a "busy" cursor.
#
# While the code runs, $state.Busy is raised by one (and always lowered again afterwards),
# so the automatic refresh never reloads the list in the middle of something the user is
# doing - for example while the Edit dialog or a question box is open.
#
# $Action is a short description used in the log and the message, e.g. 'Connect'.
# $Code is the script block to run. It can still use the handler's $sender and $e,
# because PowerShell looks up variables through the calling scopes.
# -----------------------------------------------------------------------------------------
function Invoke-Safely([string]$Action, [scriptblock]$Code) {
    $state.Busy++
    try {
        & $Code
    } catch {
        Write-Log ERROR "$Action failed: $(Format-ErrorDetail $_)"
        try { $window.Cursor = $null } catch { }
        [System.Windows.MessageBox]::Show(
            "Something went wrong ($Action):`n`n$($_.Exception.Message)`n`nThe details were saved to the log. Click 'Open log folder' at the top right to find it.",
            'RDP Launcher', 'OK', 'Error') | Out-Null
    } finally {
        $state.Busy--
    }
}

# -----------------------------------------------------------------------------------------
# Update-UI
# WPF only redraws the window when our code is idle. During a longer piece of work (such as
# opening several connections one after another, or searching Active Directory) the window
# would not update until it finished. Invoking an empty action at Background priority makes
# WPF process all pending redraws first, so the status bar and "Searching..." text appear
# straight away. (The status check no longer needs this: it runs in the background.)
# -----------------------------------------------------------------------------------------
function Update-UI {
    # Let WPF repaint during long-running work (status checks).
    $window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
}

# The server currently highlighted in the list, or $null if none.
function Get-Selected { $ui.gridServers.SelectedItem }

# -----------------------------------------------------------------------------------------
# Get-SelectedServers
# All highlighted servers (Ctrl+click / Shift+click select several), in list order. The
# leading comma stops PowerShell from unrolling a one-item list into a single object.
# Get-Selected (above) returns just the first one; it is used by everything that works on
# one server (edit, the right-hand panel, the right-click tools).
# -----------------------------------------------------------------------------------------
function Get-SelectedServers {
    $picked = @($ui.gridServers.SelectedItems)
    $ordered = @(@($ui.gridServers.ItemsSource) | Where-Object { $picked -contains $_ })
    return ,$ordered
}

# -----------------------------------------------------------------------------------------
# Test-ListWritable
# Returns $true if the server list can be changed. In read-only mode (Update-ReadOnlyState)
# it explains why not and returns $false. Called at the start of every action that changes
# the list, so keyboard shortcuts (Ctrl+N, F2, Delete) behave like the greyed-out buttons.
# -----------------------------------------------------------------------------------------
function Test-ListWritable {
    if (-not $state.ReadOnly) { return $true }
    Set-Status 'The server list is read-only for you, so it cannot be changed here.'
    [System.Windows.MessageBox]::Show($window,
        "You can connect to every server, but you cannot change the server list:`n$ServersFile`n`nYou do not have write access to its folder. Ask someone who has to make the change.",
        'Read-only server list', 'OK', 'Information') | Out-Null
    return $false
}

# -----------------------------------------------------------------------------------------
# Test-RecentlyUsed
# $true if this user connected to the server within the last $Days days (personal history,
# see Set-LastConnected). Used by the "Recent (last 7 days)" entry in the Group drop-down.
# -----------------------------------------------------------------------------------------
function Test-RecentlyUsed($Server, [int]$Days = 7) {
    $when = [datetime]::MinValue
    if (-not [datetime]::TryParse([string]$Server.LastConnected, [Globalization.CultureInfo]::InvariantCulture,
                                  [Globalization.DateTimeStyles]::None, [ref]$when)) { return $false }
    return ($when -ge (Get-Date).AddDays(-$Days))
}

# -----------------------------------------------------------------------------------------
# Get-Target
# Decides which address to connect to for a server, based on the "Connect using" choice.
# If the preferred address is blank for this server (e.g. "IP address" is chosen but the
# server only has a DNS name), it falls back to the other one so the connection still works.
# -----------------------------------------------------------------------------------------
function Get-Target($Server) {
    # Returns the address to connect to, honouring the DNS/IP toggle with a fallback.
    $preferIp = [bool]$ui.rbIp.IsChecked
    $first  = if ($preferIp) { $Server.IP }  else { $Server.DNS }
    $second = if ($preferIp) { $Server.DNS } else { $Server.IP }
    if (-not [string]::IsNullOrWhiteSpace($first)) { return $first.Trim() }
    return ([string]$second).Trim()
}

# -----------------------------------------------------------------------------------------
# Test-Contains
# Case-insensitive "does $Text contain $Find?". An empty $Find always matches, which is
# what makes an empty search or filter box mean "no filter".
# IndexOf is used instead of -like so that characters such as [ ] * ? typed by the user are
# treated as plain text rather than wildcards.
# -----------------------------------------------------------------------------------------
function Test-Contains([string]$Text, [string]$Find) {
    if (-not $Find) { return $true }
    return ([string]$Text).IndexOf($Find, [StringComparison]::OrdinalIgnoreCase) -ge 0
}

# -----------------------------------------------------------------------------------------
# Test-TypeFilter
# Returns $true if a server matches the entry chosen in the Type drop-down.
# The entries come from $TypeFilters (section 2); keep both in step.
# -----------------------------------------------------------------------------------------
function Test-TypeFilter($Server, [string]$Choice) {
    switch ($Choice) {
        'Windows (RDP)'           { return [bool]$Server.IsRdp }
        'Windows - admin session' { return ($Server.IsRdp -and $Server.Admin) }
        'Linux (SSH)'             { return [bool]$Server.IsSsh }
        'Web only'                { return [bool]$Server.IsWeb }
        'Has a web page'          { return [bool]$Server.HasWeb }   # any type with a web page
        # A certificate that has expired or expires within CertWarnDays (Settings).
        'Certificate expiring soon' { return ($Server.CertSort -le [int]$state.Settings.CertWarnDays) }
        'Has a management controller' { return [bool]$Server.MgmtAddress }
        default                   { return $true }   # 'All types'
    }
}

# -----------------------------------------------------------------------------------------
# Test-FiltersActive
# Returns $true if the search box or any filter is in use. Used for the "x of y servers"
# count in the status bar.
# -----------------------------------------------------------------------------------------
function Test-FiltersActive {
    return [bool]($ui.txtSearch.Text.Trim() -or $ui.txtFName.Text.Trim() -or $ui.txtFDns.Text.Trim() -or
                  $ui.txtFIp.Text.Trim() -or $ui.cbGroup.SelectedIndex -gt 0 -or $ui.cbType.SelectedIndex -gt 0)
}

# -----------------------------------------------------------------------------------------
# Update-GroupFilter
# Refills the Group drop-down from the groups that currently exist in the server list:
#   "All groups", "* Favorites" (your starred servers), "Recent (last 7 days)" (servers
#   you connected to in the last week), then each group name in alphabetical order
#   (duplicates removed, ignoring upper/lower case), then "(No group)" if any server has an
#   empty group.
# Called at start-up and whenever servers are added, edited, removed or imported, because
# any of those can create or remove a group.
# The previous choice is kept if that group still exists; otherwise it resets to
# "All groups". $state.Suppress stops the SelectionChanged handler from refreshing the list
# while the items are being replaced; the caller refreshes it afterwards.
# -----------------------------------------------------------------------------------------
function Update-GroupFilter {
    $current = [string]$ui.cbGroup.SelectedItem
    $groups  = @($state.Servers | ForEach-Object { $_.Group } | Where-Object { $_ } | Sort-Object -Unique)
    $items   = @($AllGroups, $FavoritesGroup, $RecentGroup) + $groups
    if (@($state.Servers | Where-Object { -not $_.Group }).Count -gt 0) { $items += $NoGroup }

    $state.Suppress = $true
    try {
        $ui.cbGroup.ItemsSource = $items
        if ($current -and ($items -contains $current)) { $ui.cbGroup.SelectedItem = $current }
        else { $ui.cbGroup.SelectedIndex = 0 }
    } finally {
        $state.Suppress = $false
    }
}

# -----------------------------------------------------------------------------------------
# Clear-Filters
# Empties the search box and all three text filters, and sets both drop-downs back to
# "All ...". Used by the Clear button in the filter bar, and before selecting a newly added
# server (so it is guaranteed to be visible). Suppress is used so the list is rebuilt once
# at the end instead of once per control.
# -----------------------------------------------------------------------------------------
function Clear-Filters {
    $state.Suppress = $true
    try {
        $ui.txtSearch.Text = ''
        $ui.txtFName.Text  = ''
        $ui.txtFDns.Text   = ''
        $ui.txtFIp.Text    = ''
        $ui.cbGroup.SelectedIndex = 0
        $ui.cbType.SelectedIndex  = 0
    } finally {
        $state.Suppress = $false
    }
    Update-Grid
}

# -----------------------------------------------------------------------------------------
# Update-Hints
# Shows or hides the grey placeholder text in the search box and the three text filters.
# WPF text boxes have no built-in placeholder, so each box has a TextBlock laid over it
# (see the XAML); it is visible only while its box is empty.
# The pairs below are: text box name = placeholder name.
# -----------------------------------------------------------------------------------------
$HintPairs = @{
    txtSearch = 'txtSearchHint'
    txtFName  = 'hintFName'
    txtFDns   = 'hintFDns'
    txtFIp    = 'hintFIp'
}
# Update-Hints itself (described in the block above $HintPairs):
function Update-Hints {
    foreach ($box in $HintPairs.Keys) {
        $ui[$HintPairs[$box]].Visibility = $(if ($ui[$box].Text) { 'Collapsed' } else { 'Visible' })
    }
}

# -----------------------------------------------------------------------------------------
# Update-Grid
# Rebuilds what the server list shows. Called on start-up, whenever the search box or any
# filter changes, and after any add / edit / remove / import.
#   1. Sorts all servers: favorites first, then by Group, then Name (the default order).
#   2. Keeps only the servers that pass EVERY active check (they all combine with "and"):
#        - Search box:  text appears anywhere in name, DNS name, IP, group, notes or web path
#        - Name / DNS name / IP filters:  that one field contains the text
#        - Group drop-down:  exact group, "(No group)" for servers with no group,
#                            "* Favorites" or "Recent (last 7 days)"
#        - Type drop-down:  see Test-TypeFilter
#      All text matching is case-insensitive "contains" (Test-Contains).
#   3. Applies the column sort the user chose, if any (Set-GridSort).
#   4. Keeps the current selection (all selected servers that are still visible, matched by
#      Id); otherwise selects the first row so there is always something ready to connect to.
#   5. Shows the "No servers to show" message if nothing is left, and updates the count in
#      the status bar ("x of y servers" while filtering, "y servers" otherwise).
# Clicking a column header sorts by that column (see the Sorting handler in section 7); the
# choice is kept through rebuilds and saved when the app closes.
# -----------------------------------------------------------------------------------------
function Update-Grid {
    $q     = $ui.txtSearch.Text.Trim()
    $fName = $ui.txtFName.Text.Trim()
    $fDns  = $ui.txtFDns.Text.Trim()
    $fIp   = $ui.txtFIp.Text.Trim()
    $group = [string]$ui.cbGroup.SelectedItem
    $type  = [string]$ui.cbType.SelectedItem

    $all = @($state.Servers | Sort-Object @{ Expression = { [bool]$_.IsFavorite }; Descending = $true }, Group, Name)
    $items = @($all | Where-Object {
        $srv = $_
        (Test-Contains ("{0} {1} {2} {3} {4} {5}" -f $srv.Name, $srv.DNS, $srv.IP, $srv.Group, $srv.Notes, $srv.WebPath) $q) -and
        (Test-Contains $srv.Name $fName) -and
        (Test-Contains $srv.DNS  $fDns)  -and
        (Test-Contains $srv.IP   $fIp)   -and
        ( (-not $group) -or ($group -eq $AllGroups) -or
          ($group -eq $FavoritesGroup -and $srv.IsFavorite) -or
          ($group -eq $RecentGroup -and (Test-RecentlyUsed $srv)) -or
          ($group -eq $NoGroup -and -not $srv.Group) -or
          ($srv.Group -eq $group) ) -and
        (Test-TypeFilter $srv $type)
    })

    $keepIds = @($ui.gridServers.SelectedItems | ForEach-Object { $_.Id })
    $ui.gridServers.ItemsSource = $items
    Set-GridSort
    foreach ($srv in $items) {
        if ($keepIds -contains $srv.Id) { [void]$ui.gridServers.SelectedItems.Add($srv) }
    }
    if ($items.Count -gt 0 -and -not $ui.gridServers.SelectedItem) { $ui.gridServers.SelectedIndex = 0 }

    $ui.pnlEmpty.Visibility = $(if ($items.Count -eq 0) { 'Visible' } else { 'Collapsed' })
    $ui.txtCount.Text = $(if (Test-FiltersActive) { "$($items.Count) of $($state.Servers.Count) servers" } else { "$($state.Servers.Count) servers" })
    Update-Selection
}

# -----------------------------------------------------------------------------------------
# Set-GridSort
# Applies the column sort chosen by clicking a header ($state.Sort: Path = the property,
# Direction = Ascending/Descending; a blank Path means the default order from Update-Grid).
# Favorites stay at the top whatever column is sorted, because "IsFavorite, newest
# first" is always added as the first sort rule. The arrow in the column header is set to
# match. Sorting is done by WPF on the list's view, so no data is changed.
# Groups view (the "Groups" switch): the view is also grouped by GroupLabel, and sorted by
# it first, so the groups appear in alphabetical order with the chosen sort inside each
# group (favorites still first within their group). Set-GroupExpansion then collapses the
# groups that were collapsed before, once WPF has built the group headers.
# -----------------------------------------------------------------------------------------
function Set-GridSort {
    $view = [System.Windows.Data.CollectionViewSource]::GetDefaultView($ui.gridServers.ItemsSource)
    if (-not $view) { return }
    $view.SortDescriptions.Clear()
    $view.GroupDescriptions.Clear()
    foreach ($col in $ui.gridServers.Columns) { $col.SortDirection = $null }
    if ($state.Settings.GroupView) {
        $view.GroupDescriptions.Add((New-Object System.Windows.Data.PropertyGroupDescription 'GroupLabel'))
        $view.SortDescriptions.Add((New-Object System.ComponentModel.SortDescription 'GroupLabel', ([System.ComponentModel.ListSortDirection]::Ascending)))
        # Run after WPF has drawn the groups (Loaded priority comes after layout).
        [void]$window.Dispatcher.BeginInvoke([System.Action] { try { Set-GroupExpansion } catch { Write-Log WARN "Could not restore collapsed groups: $(Format-ErrorDetail $_)" } },
                                             [System.Windows.Threading.DispatcherPriority]::Loaded)
    }
    if (-not $state.Sort.Path) {
        if ($state.Settings.GroupView) {
            # Default order inside each group: favorites, then name.
            $view.SortDescriptions.Add((New-Object System.ComponentModel.SortDescription 'IsFavorite', ([System.ComponentModel.ListSortDirection]::Descending)))
            $view.SortDescriptions.Add((New-Object System.ComponentModel.SortDescription 'Name', ([System.ComponentModel.ListSortDirection]::Ascending)))
        }
        return
    }
    $dir = $(if ($state.Sort.Direction -eq 'Descending') { [System.ComponentModel.ListSortDirection]::Descending } else { [System.ComponentModel.ListSortDirection]::Ascending })
    if ($state.Sort.Path -ne 'IsFavorite') {
        $view.SortDescriptions.Add((New-Object System.ComponentModel.SortDescription 'IsFavorite', ([System.ComponentModel.ListSortDirection]::Descending)))
    }
    $view.SortDescriptions.Add((New-Object System.ComponentModel.SortDescription $state.Sort.Path, $dir))
    $col = @($ui.gridServers.Columns | Where-Object { $_.SortMemberPath -eq $state.Sort.Path }) | Select-Object -First 1
    if ($col) { $col.SortDirection = $dir }
}

# -----------------------------------------------------------------------------------------
# Set-GroupExpansion / Set-AllGroups
# Groups view: the group headers are created by WPF from the GroupStyle in the XAML, so
# they cannot be set up directly. Set-GroupExpansion finds them (every Expander inside the
# server list whose data is a group) and collapses the ones listed in
# $state.CollapsedGroups, expanding the rest. It runs each time the list is rebuilt.
# When the user clicks a group header, the Expanded/Collapsed handler in section 7 updates
# $state.CollapsedGroups, which is saved in settings.json (CollapsedGroups) on close.
# Set-AllGroups expands or collapses every group ("Expand all groups" / "Collapse all
# groups" in the column header menu).
# -----------------------------------------------------------------------------------------
function Get-GroupExpanders {
    $found = @()
    $todo = New-Object System.Collections.Generic.Stack[object]
    $todo.Push($ui.gridServers)
    while ($todo.Count -gt 0) {
        $node = $todo.Pop()
        if ($node -is [System.Windows.Controls.Expander] -and $node.DataContext -is [System.Windows.Data.CollectionViewGroup]) { $found += $node }
        $n = [System.Windows.Media.VisualTreeHelper]::GetChildrenCount($node)
        for ($i = 0; $i -lt $n; $i++) { $todo.Push([System.Windows.Media.VisualTreeHelper]::GetChild($node, $i)) }
    }
    return ,$found
}
# (Set-GroupExpansion - see the comment block above Get-GroupExpanders.)
function Set-GroupExpansion {
    if (-not $state.Settings.GroupView) { return }
    foreach ($exp in (Get-GroupExpanders)) {
        $want = -not $state.CollapsedGroups.ContainsKey([string]$exp.DataContext.Name)
        if ($exp.IsExpanded -ne $want) { $exp.IsExpanded = $want }
    }
}
# (Set-AllGroups - see the comment block above Get-GroupExpanders.)
function Set-AllGroups([bool]$Expand) {
    if (-not $state.Settings.GroupView) { Set-Status 'Turn on "Groups" in the filter bar first.'; return }
    $state.CollapsedGroups = @{}
    if (-not $Expand) { foreach ($srv in $state.Servers) { $state.CollapsedGroups[$srv.GroupLabel] = $true } }
    Set-GroupExpansion
}

# -----------------------------------------------------------------------------------------
# Sync-ServerList
# Re-reads servers.json and shows the latest list (keeping the selection, filters and
# status dots - see Set-ServerList). Used by:
#   - the automatic refresh timer (section 7), when it sees the file has changed, and
#   - the Refresh button / Ctrl+R (-Manual).
# If the file cannot be read right now (for example another app is in the middle of saving
# it, or the share is briefly unavailable), an automatic refresh just tries again on the
# next tick; a manual refresh shows the error.
# -----------------------------------------------------------------------------------------
function Sync-ServerList([switch]$Manual) {
    $stamp = Get-FileStamp $ServersFile
    try {
        $fresh = Read-ServerFile
    } catch {
        if ($Manual) { throw }
        Write-Log DEBUG "Automatic refresh skipped, will retry (file busy or unreadable): $($_.Exception.Message)"
        return
    }
    $state.FileStamp = $stamp
    Set-ServerList $fresh
    if ($Manual) {
        Write-Log INFO "Server list reloaded by the user: $($state.Servers.Count) server(s)"
        Set-Status "Server list reloaded: $($state.Servers.Count) servers."
    } else {
        Write-Log INFO "Server list changed on disk (another user or window); reloaded $($state.Servers.Count) server(s)"
        Set-Status "Server list updated by another user or window at $(Get-Date -Format 'HH:mm:ss')."
    }
}

# -----------------------------------------------------------------------------------------
# Enter-ServerFileLock / Exit-ServerFileLock
# A small lock file (servers.json.lock, next to servers.json) makes sure only one person's
# app saves the list at a time, so two saves can never mix. It holds who created it.
#   Enter: tries to create the lock file; Windows only lets ONE process create a file that
#          does not exist yet ("CreateNew"), so whoever succeeds holds the lock. If it
#          exists, waits a quarter of a second and tries again, for up to 8 seconds.
#          A lock older than 30 seconds is treated as left over from a crashed app and
#          removed (a save takes well under a second). Returns the lock file's path.
#          Throws a plain-English error if the lock cannot be taken. Other errors, such as
#          "access denied" for someone with read-only access, are passed straight on.
#   Exit:  deletes the lock file.
# The lock is held only while re-reading and writing the file - never while a question is
# shown to the user - so it is never held for more than a moment.
# -----------------------------------------------------------------------------------------
function Enter-ServerFileLock {
    $lockPath = "$ServersFile.lock"
    $deadline = (Get-Date).AddSeconds(8)
    while ($true) {
        try {
            $stream = [System.IO.File]::Open($lockPath, [System.IO.FileMode]::CreateNew, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None)
            $bytes  = [System.Text.Encoding]::UTF8.GetBytes("$env:USERDOMAIN\$env:USERNAME on $env:COMPUTERNAME at $(Get-Date -Format 's')")
            $stream.Write($bytes, 0, $bytes.Length)
            $stream.Close()
            return $lockPath
        } catch [System.IO.IOException] {
            # The lock file already exists (someone else is saving), or the share hiccupped.
            try {
                $age = (Get-Date) - (Get-Item -LiteralPath $lockPath -ErrorAction Stop).LastWriteTime
                if ($age.TotalSeconds -gt 30) {
                    Write-Log WARN "Removing a stale server list lock ($([int]$age.TotalSeconds) s old): $lockPath"
                    Remove-Item -LiteralPath $lockPath -Force -ErrorAction Stop
                    continue
                }
            } catch { }
            if ((Get-Date) -gt $deadline) {
                $holder = ''
                try { $holder = ' (' + [System.IO.File]::ReadAllText($lockPath) + ')' } catch { }
                throw "The server list is being saved by someone else$holder. Please try again in a moment."
            }
            Start-Sleep -Milliseconds 250
        }
    }
}
# (Exit-ServerFileLock - see the comment block above Enter-ServerFileLock.)
function Exit-ServerFileLock([string]$LockPath) {
    if ($LockPath) { Remove-Item -LiteralPath $LockPath -Force -ErrorAction SilentlyContinue }
}

# -----------------------------------------------------------------------------------------
# Set-ServerList
# Replaces the list on screen with a freshly read list (after a save or a refresh), while
# keeping the user's place:
#   - the selected server(s) stay selected (found by Id); if $SelectId is given, that
#     server is selected instead,
#   - status dots from the last status check, and certificate results, are kept for
#     servers that are still there,
#   - personal "last connected" times, favorites, own usernames and key files are applied
#     (Merge-ConnectionHistory, Merge-PersonalData),
#   - the search box and filters stay as they are (Update-Grid re-applies them),
#   - the Group drop-down is refilled in case groups were added or removed.
#   - the column sort stays as it is (Update-Grid re-applies it, see Set-GridSort).
# -----------------------------------------------------------------------------------------
function Set-ServerList($List, [string]$SelectId) {
    $keepId = $SelectId
    $current = Get-Selected
    if (-not $keepId -and $current) { $keepId = $current.Id }
    $oldStatus = @{}; $oldMgmt = @{}
    foreach ($old in $state.Servers) { $oldStatus[$old.Id] = $old.Status; $oldMgmt[$old.Id] = $old.MgmtStatus }

    $script:HistoryChanged = $false
    $state.Servers.Clear()
    foreach ($srv in $List) {
        Merge-ConnectionHistory $srv
        Merge-PersonalData $srv
        if ($oldStatus.ContainsKey($srv.Id)) { Set-ServerStatus $srv $oldStatus[$srv.Id] }
        if ($oldMgmt.ContainsKey($srv.Id))   { Set-MgmtStatus $srv $oldMgmt[$srv.Id] }
        if ($state.CertResults.ContainsKey($srv.Id)) { Set-CertDisplay $srv $state.CertResults[$srv.Id] }
        $state.Servers.Add($srv)
    }
    if ($script:HistoryChanged) { Save-History }

    Update-GroupFilter
    Update-Grid
    # Update-Grid has already re-selected the servers that were selected (by Id), so a
    # multiple selection survives a refresh. A server named by -SelectId (e.g. one just
    # added) becomes the only selected one.
    if ($keepId) {
        $match = @($ui.gridServers.ItemsSource) | Where-Object { $_.Id -eq $keepId } | Select-Object -First 1
        if ($match) {
            if ($SelectId -or -not $ui.gridServers.SelectedItems.Contains($match)) { $ui.gridServers.SelectedItem = $match }
            $ui.gridServers.ScrollIntoView($match)
        }
    }
}

# -----------------------------------------------------------------------------------------
# Update-ServerFile
# THE safe way to change the server list (used by add, edit, remove, every import and
# Restore a backup).
# Instead of writing out the copy of the list this app has in memory - which may be minutes
# old and would wipe out anyone else's changes made since - it:
#   1. takes the lock (Enter-ServerFileLock),
#   2. re-reads the latest servers.json from disk (Read-ServerFile),
#   3. runs $Change on that fresh list. $Change is a script block that receives the list,
#      makes ONE change (e.g. adds a server, or edits the server with a given Id) and
#      returns a status word:
#        'save'      the change was made: write the file
#        anything else (e.g. 'conflict', 'missing', 'none'): write nothing; the caller
#                    decides what to do (usually asks the user, then tries again)
#   4. writes the file if the status was 'save' (Write-ServerFile),
#   5. releases the lock - always, even if something failed (finally),
#   6. shows the fresh list on screen (Set-ServerList), so the user also sees everyone
#      else's latest changes, and selects $SelectId if given.
# Returns the status word. Any error (lock timeout, access denied, unreadable file) is
# passed on to the caller, so the user sees it through Invoke-Safely. Access denied also
# switches on read-only mode ($state.ReadOnly), and nothing is attempted while it is on.
# The script block can use the caller's variables (PowerShell looks them up through the
# calling scopes); this function's own variables start with "usf" so they never hide the
# caller's.
# -----------------------------------------------------------------------------------------
function Update-ServerFile([scriptblock]$Change, [string]$Description, [string]$SelectId) {
    if ($state.ReadOnly) { throw 'The server list is read-only for you (no write access to its folder), so it cannot be changed.' }
    try {
        $usfLock = Enter-ServerFileLock
    } catch [System.UnauthorizedAccessException] {
        # No write access: switch to read-only mode so the editing buttons are greyed out.
        $state.ReadOnly = $true
        try { Update-Selection } catch { }
        throw 'You do not have write access to the server list folder, so the list is read-only for you.'
    }
    try {
        $usfList   = Read-ServerFile
        $usfStatus = @(& $Change $usfList)[-1]
        if ($usfStatus -eq 'save') {
            Write-ServerFile $usfList
            Write-Log INFO "Server list saved ($Description): $($usfList.Count) server(s) in $ServersFile"
        } else {
            $state.FileStamp = Get-FileStamp $ServersFile
        }
    } finally {
        Exit-ServerFileLock $usfLock
    }
    $null = Set-ServerList $usfList $SelectId   # $null = keeps any stray output out of the return value
    return $usfStatus
}

# -----------------------------------------------------------------------------------------
# Restore-ServerBackup
# Replaces the server list with a backup file (Settings > Restore a backup...). The backup
# is read first, so a damaged file is reported before anything changes. The current list
# is copied to Backups\servers_before-restore_<date-time>.json first, so a restore can
# itself be undone. The replacement goes through Update-ServerFile (lock, write, refresh).
# -----------------------------------------------------------------------------------------
function Restore-ServerBackup([string]$Path) {
    $fromBackup = Read-ServerFile -Path $Path
    $folder = Join-Path (Split-Path -Parent $ServersFile) 'Backups'
    if (-not (Test-Path -LiteralPath $folder)) { New-Item -ItemType Directory -Path $folder -Force | Out-Null }
    if (Test-Path -LiteralPath $ServersFile) {
        $safety = Join-Path $folder ("servers_before-restore_{0}.json" -f (Get-Date -Format 'yyyyMMdd-HHmmss'))
        Copy-Item -LiteralPath $ServersFile -Destination $safety -ErrorAction Stop
        Write-Log INFO "Before restoring, the current server list was copied to $safety"
    }
    [void](Update-ServerFile -Description "restore backup $([IO.Path]::GetFileName($Path))" -Change {
        param($list)
        $list.Clear()
        foreach ($srv in $fromBackup) { $list.Add($srv) }
        'save'
    })
    Write-Log INFO "Server list restored from $Path ($($fromBackup.Count) servers)"
    Set-Status "Server list restored from $([IO.Path]::GetFileName($Path)): $($fromBackup.Count) servers."
    return $fromBackup.Count
}

# -----------------------------------------------------------------------------------------
# Get-ServerSnapshot
# A one-line text version of a server's shared (saved) details, used to tell whether
# someone else changed a server while this user was editing it: the snapshot taken when the
# Edit dialog opened is compared with the snapshot of the same server re-read from disk.
# "Last connected", favorites, own username, key file and the status dot are not included
# (they are personal or not saved).
# -----------------------------------------------------------------------------------------
function Get-ServerSnapshot($Server) {
    return (@($Server.Name, $Server.DNS, $Server.IP, $Server.Group, $Server.Notes, $Server.Type, $Server.Port,
              $Server.Admin, $Server.WebEnabled, $Server.WebScheme, $Server.WebPort, $Server.WebPath,
              $Server.Gateway, $Server.JumpHost, $Server.CertPorts, $Server.MgmtType, $Server.MgmtAddress, $Server.MgmtPort) -join '|')
}

# -----------------------------------------------------------------------------------------
# Set-ServerFields
# Copies the values entered in the add/edit dialog ($Values, from Show-ServerDialog) onto a
# server object, applying the same rules as New-ServerObject (admin and RD Gateway only for
# RDP; jump host only for SSH; Web-only servers always have a web page; https unless http
# was chosen), then recalculates the display properties. The personal fields (own username,
# key file) are not set here; they are saved separately with Set-PersonalData.
# -----------------------------------------------------------------------------------------
function Set-ServerFields($Server, $Values) {
    $Server.Name  = $Values.Name;  $Server.DNS   = $Values.DNS;   $Server.IP = $Values.IP
    $Server.Group = $Values.Group; $Server.Notes = $Values.Notes
    $Server.Type  = $Values.Type;  $Server.Port  = $Values.Port
    $Server.Admin = ($Values.Type -eq 'RDP') -and [bool]$Values.Admin
    $Server.WebEnabled = ($Values.Type -eq 'WEB') -or [bool]$Values.WebEnabled
    $Server.WebScheme  = $(if ($Values.WebScheme -eq 'http') { 'http' } else { 'https' })
    $Server.WebPort    = $Values.WebPort
    $Server.WebPath    = $Values.WebPath
    $Server.Gateway    = $(if ($Values.Type -eq 'RDP') { [string]$Values.Gateway } else { '' })
    $Server.JumpHost   = $(if ($Values.Type -eq 'SSH') { [string]$Values.JumpHost } else { '' })
    $Server.CertPorts  = [string]$Values.CertPorts
    $Server.MgmtType    = [string]$Values.MgmtType
    $Server.MgmtAddress = [string]$Values.MgmtAddress
    $Server.MgmtPort    = [string]$Values.MgmtPort
    Update-ServerDerived $Server
}

# -----------------------------------------------------------------------------------------
# Update-Selection
# Runs whenever the highlighted server changes. It:
#   - enables/disables Edit, Remove and Connect (at least one server selected; with
#     several, Edit says "Edit N" and opens the bulk edit), and in read-only mode greys out Add, Edit, Remove and Import and shows the
#     READ-ONLY tag,
#   - shows the Windows (RDP) options or the Linux (SSH) options, depending on the type,
#     plus the web page section if the server has one, and the TOOLS buttons that apply
#     to that type (Windows tools for Windows servers, WinSCP for Linux servers), and the
#     SERVER INFO section if "Server info" was read for this server (Update-ServerInfoPanel),
#   - sets the Connect button's text ("Open in browser" for Web-only servers),
#   - fills the "Selected server" details in the right-hand panel (for the first selected
#     server; with several selected, Connect says how many it will open),
#   - sets the "Admin session" switch to that server's saved Admin setting,
#   - refreshes the preview line above the Connect button.
# Note: because the admin switch is reset here, a one-off change to it is lost if the
# selection changes (or the list is refreshed) before clicking Connect. That is intended:
# each server starts from its own saved setting.
# -----------------------------------------------------------------------------------------
function Update-Selection {
    $s = Get-Selected
    $has = [bool]$s
    $count = @($ui.gridServers.SelectedItems).Count
    $canChange = -not $state.ReadOnly
    $ui.btnAdd.IsEnabled    = $canChange
    $ui.btnImport.IsEnabled = $canChange
    $ui.btnEdit.IsEnabled   = $canChange -and $count -ge 1
    $ui.btnEdit.Content     = $(if ($count -gt 1) { "Edit $count" } else { 'Edit' })
    $ui.btnRemove.IsEnabled = $canChange -and $has
    $ui.btnConnect.IsEnabled = $has
    $ui.bdgReadOnly.Visibility = $(if ($state.ReadOnly) { 'Visible' } else { 'Collapsed' })

    if ($has) {
        $ui.txtSelName.Text = $s.Name
        $ui.chkAdminSession.IsChecked = [bool]$s.Admin

        # Show only the options that apply to this kind of server.
        $ui.pnlRdpOptions.Visibility = $(if ($s.IsRdp)  { 'Visible' } else { 'Collapsed' })
        $ui.pnlSshOptions.Visibility = $(if ($s.IsSsh)  { 'Visible' } else { 'Collapsed' })
        $ui.pnlWebOptions.Visibility = $(if ($s.HasWeb) { 'Visible' } else { 'Collapsed' })
        # For Web-only servers Connect already opens the page, so the extra button is hidden.
        $ui.btnOpenWeb.Visibility    = $(if ($s.IsWeb)  { 'Collapsed' } else { 'Visible' })
        $ui.txtConnectLabel.Text     = $(if ($count -gt 1) { "Connect to $count servers" } elseif ($s.IsWeb) { 'Open in browser' } else { 'Connect' })

        # TOOLS section: only the buttons that apply to this type of server.
        $ui.pnlTools.Visibility = 'Visible'
        $winVis = $(if ($s.IsRdp) { 'Visible' } else { 'Collapsed' })
        foreach ($name in 'btnToolShare', 'btnToolServices', 'btnToolEvents', 'btnToolPsRemote', 'btnToolInfo', 'btnToolShadow', 'btnToolCerts') { $ui[$name].Visibility = $winVis }
        $ui.btnToolCompMgmt.Visibility = $(if ($s.IsRdp -and $state.Settings.ShowClassicTools) { 'Visible' } else { 'Collapsed' })
        $ui.btnToolWinScp.Visibility = $(if ($s.IsSsh) { 'Visible' } else { 'Collapsed' })
        $ui.btnToolFavorite.Content = $(if ($s.IsFavorite) { 'Unfavorite' } else { 'Favorite' })
        $mgmtVis = $(if ($s.MgmtAddress) { 'Visible' } else { 'Collapsed' })
        $ui.btnToolMgmtWeb.Visibility = $mgmtVis; $ui.btnToolMgmtSsh.Visibility = $mgmtVis
        if ($s.MgmtAddress) { $ui.btnToolMgmtWeb.Content = "Open $(Get-MgmtLabel $s)"; $ui.btnToolMgmtSsh.Content = "SSH to $(Get-MgmtLabel $s)" }

        # Build the detail text one line at a time, skipping anything that is blank.
        $lines = @()
        if ($s.DNS)   { $lines += "DNS:  $($s.DNS)" }
        if ($s.IP)    { $lines += "IP:     $($s.IP)" }
        if ($s.IsSsh)     { $lines += "Type:  Linux (SSH), port $(Get-Port $s)" }
        elseif ($s.IsWeb) { $lines += "Type:  Web only, port $(Get-Port $s)" }
        else              { $lines += "Type:  Windows (RDP), port $(Get-Port $s)" }
        if ($s.HasWeb -and -not $s.IsWeb) { $lines += "Web:   $($s.WebScheme), port $(Get-WebPort $s)" }
        if ($s.Group) { $lines += "Group: $($s.Group)" }
        if ($s.Admin) { $lines += 'Mode:  Admin session (/admin)' }
        if ($s.Gateway)    { $lines += "Gateway: $($s.Gateway)" }
        if ($s.JumpHost)   { $lines += "Jump host: $($s.JumpHost)" }
        if ($s.MyUsername) { $lines += "Your username: $($s.MyUsername)" }
        if ($s.KeyFile)    { $lines += "Key file: $(Split-Path -Leaf $s.KeyFile)" }
        if ($s.Display -and $s.IsRdp) { $lines += "Display: $(Get-DisplayText $s.Display)" }
        if ($state.Health.ContainsKey($s.Id) -and -not $state.Health[$s.Id].Loading) {
            $hv = Get-HealthVerdict $state.Health[$s.Id]
            $lines += "Health: $($hv.Result)$(if ($hv.Problems) { " - $($hv.Problems)" })"
        }
        if ($s.MgmtAddress) { $lines += "Management: $($s.MgmtType) $($s.MgmtAddress)$(if ($s.MgmtPort) { ":$($s.MgmtPort)" }) ($(if ($s.MgmtStatus) { $s.MgmtStatus.ToLower() } else { 'not checked' }))" }
        if ($s.CertText)   { $lines += "Certificate: $(($s.CertTip -split "`n")[0])" }
        if ($s.Notes) { $lines += ''; $lines += $s.Notes }
        $ui.txtSelDetail.Text = $lines -join "`n"
    } else {
        $ui.txtSelName.Text = 'None selected'
        $ui.chkAdminSession.IsChecked = $false
        $ui.pnlRdpOptions.Visibility = 'Visible'
        $ui.pnlSshOptions.Visibility = 'Collapsed'
        $ui.pnlWebOptions.Visibility = 'Collapsed'
        $ui.txtConnectLabel.Text     = 'Connect'
        $ui.pnlTools.Visibility      = 'Collapsed'
        $ui.txtSelDetail.Text = 'Pick a server from the list.'
    }
    Update-ServerInfoPanel
    Update-Preview
}

# -----------------------------------------------------------------------------------------
# Update-Preview
# Writes the one-line summary above the Connect button, e.g.
#   "Connects to dc01.contoso.local as CONTOSO\jdoe in an admin session (/admin)"
#   "Opens PuTTY to web01.contoso.local:22 as mray, with a session log"
#   "Opens https://esxi01.contoso.local/ui in your browser"   (Web-only servers)
#   "Connects to 3 servers, each with its own saved settings"  (several selected)
# The username shown is the server's own username (personal.json) if it has one, otherwise
# the one in the side panel.
# so the user can see exactly what will happen before clicking. Called whenever the
# selection, either username (Windows or SSH), the DNS/IP choice or the admin switch changes.
# It also refreshes the link shown in the WEB PAGE section, because that link depends on
# the DNS/IP choice too.
# -----------------------------------------------------------------------------------------
function Update-Preview {
    $s = Get-Selected
    if (-not $s) { $ui.txtPreview.Text = 'Select a server to connect.'; return }
    $target = Get-Target $s
    $count  = @($ui.gridServers.SelectedItems).Count

    # Link shown in the WEB PAGE section (only visible when the server has a web page).
    $ui.txtWebUrl.Text = [string](Get-WebUrl $s)

    if ($count -gt 1) {
        $ui.txtPreview.Text = "Connects to $count servers, each with its own saved settings"
        return
    }

    if ($s.IsWeb) {
        $ui.txtPreview.Text = "Opens $(Get-WebUrl $s) in your browser"
        return
    }

    if ($s.IsSsh) {
        $sshUser = $(if ($s.MyUsername) { $s.MyUsername } else { $ui.txtSshUser.Text.Trim() })
        $as = if ($sshUser) { "as $sshUser" } else { '(PuTTY will ask for your username)' }
        $via = if ($s.JumpHost) { " via $($s.JumpHost)" } else { '' }
        $key = if ($s.KeyFile) { ' with your key file' } else { '' }
        $logNote = if ($ui.chkSshLog.IsChecked) { ', with a session log' } else { '' }
        $ui.txtPreview.Text = "Opens PuTTY to ${target}:$(Get-Port $s)$via $as$key$logNote"
        return
    }

    $user = $(if ($s.MyUsername) { $s.MyUsername } else { $ui.txtUser.Text.Trim() })
    $as = if ($user) { "as $user" } else { '(Windows will ask for your username)' }
    $mode = if ($ui.chkAdminSession.IsChecked) { ' in an admin session (/admin)' } else { '' }
    $gw = if ($s.Gateway) { " through gateway $($s.Gateway)" } else { '' }
    $disp = Get-DisplayText $s.Display
    $ui.txtPreview.Text = "Connects to $target$gw $as$mode$(if ($disp) { ", $disp" })"
}

# -----------------------------------------------------------------------------------------
# Connect-Server
# The main job of the tool: opens ONE server's MAIN connection.
#   -Server     the server to connect to (default: the selected one)
#   -Admin      $true/$false for an admin session; when not given, the server's own saved
#               Admin setting is used. Connect-Selected passes the panel's switch when one
#               server is selected, so a one-off change to the switch is honoured.
#   -NoHistory  do not record "last connected" (quick connect to an address that is not in
#               the list)
# Linux (SSH) servers are handed to Connect-Ssh, which opens PuTTY; Web-only servers are
# handed to Open-WebPage, which opens the browser. Everything below the web/SSH branches is
# for Remote Desktop.
# Steps for Windows (RDP) servers:
#   1. Work out the address (DNS or IP) and save the current settings.
#   2. Delete every saved Remote Desktop password (Clear-SavedRdpPasswords).
#   3. Pre-fill the username in the Windows sign-in prompt (registry UsernameHint). The
#      username is the server's own username (personal.json) if it has one, otherwise the
#      one in the side panel.
#   4. Start mstsc.exe with command-line switches. The display (full screen, window size,
#      all monitors) is the server's own choice if it has one (personal, Add/Edit),
#      otherwise the side panel's.
#   5. Record "last connected" in the personal history (never in servers.json), and a line
#      in the shared connection record (Write-ConnectionRecord).
# -----------------------------------------------------------------------------------------
function Connect-Server {
    param($Server = (Get-Selected), $Admin = $null, [switch]$NoHistory)
    $s = $Server
    if (-not $s) { return }
    $target = Get-Target $s
    if (-not $target) { Set-Status 'This server has no DNS name or IP address.'; return }

    # Save first so $state.Settings holds exactly what is on screen right now, and so the
    # username is remembered even if the app is closed straight after connecting.
    Save-Settings
    $set  = $state.Settings
    $user = $(if ($s.MyUsername) { [string]$s.MyUsername } else { [string]$set.Username })
    $admin = $(if ($null -eq $Admin) { [bool]$s.Admin } else { [bool]$Admin })

    # Web-only servers: open the web page (Open-WebPage records the connection itself).
    if ($s.IsWeb) { Open-WebPage $s -NoHistory:$NoHistory; return }

    # Linux servers: open PuTTY instead of Remote Desktop, then record the connection.
    if ($s.IsSsh) {
        if (Connect-Ssh $s $target) {
            if (-not $NoHistory) { Set-LastConnected $s }
            Set-Status "Opened PuTTY for $($s.Name) (${target}:$(Get-Port $s)).$(if ($state.Settings.SshLogEnabled) { ' Session log is on.' })"
        }
        return
    }

    # A custom RDP port is given to mstsc as "server:port". For the standard port 3389 the
    # plain address is used, exactly as before.
    $port    = Get-Port $s
    $address = if ($port -ne 3389) { "${target}:$port" } else { $target }

    # Remove EVERY saved Remote Desktop password (for any server, under any name) before
    # connecting, so nothing saved can be used and nothing is left behind. See
    # Clear-SavedRdpPasswords. Together with /prompt below, Windows must ask every time.
    [void](Clear-SavedRdpPasswords 'before connecting')

    # Pre-fill the username in the Windows sign-in prompt. This is the same registry value
    # mstsc itself uses to remember the last username per server. It never holds a password.
    # Without an .rdp file there is no other supported way to pass a username to mstsc.
    if ($user) {
        try {
            # mstsc looks the hint up by the address exactly as passed to /v, so when a
            # custom port is used both "server" and "server:port" keys are written.
            foreach ($hintTarget in @($target, $address) | Select-Object -Unique) {
                $key = "HKCU:\Software\Microsoft\Terminal Server Client\Servers\$hintTarget"
                if (-not (Test-Path -LiteralPath $key)) { New-Item -Path $key -Force | Out-Null }
                Set-ItemProperty -LiteralPath $key -Name 'UsernameHint' -Value $user -Force
                Write-Log DEBUG "UsernameHint for $hintTarget set to $user"
            }
        } catch {
            # Not fatal: the user simply types their username in the prompt. Logged as WARN.
            Write-Log WARN "Could not pre-fill the username for $target : $(Format-ErrorDetail $_)"
        }
    }

    # Launch mstsc directly with command-line switches (no .rdp file), so it works even when
    # Group Policy blocks .rdp files from unknown publishers.
    # mstsc switches used:
    #   /v:<server>   address to connect to (server or server:port)
    #   /admin        connect to the administrative (console) session; on an RDS session host
    #                 this bypasses the Connection Broker and does not use an RDS user licence
    #   /f            full screen
    #   /w:<n> /h:<n> window width and height in pixels (when not full screen)
    #   /multimon     span all local monitors
    #   /g:<gateway>  connect through this Remote Desktop Gateway (only when the server has
    #                 one set). Any gateway password Windows saves is removed by the same
    #                 clean-up as server passwords (see Clear-SavedRdpPasswords).
    #   /prompt       ALWAYS show the sign-in prompt. Clearing saved passwords (cmdkey above)
    #                 is not enough on its own: Windows can also sign in silently with the
    #                 credentials of the account running the app (single sign-on, when Group
    #                 Policy allows "delegating default credentials" - common in domains), or
    #                 with a saved credential stored under another name (e.g. TERMSRV/*).
    #                 /prompt makes mstsc ask every time, whatever the policy or saved
    #                 credentials say. (Added in 1.19.)
    # All other settings (clipboard, drives, sound...) come from the user's Default.rdp.
    $mstscArgs = @("/v:$address", '/prompt')
    if ($admin) { $mstscArgs += '/admin' }
    # Display: the server's own choice (personal, set in Add/Edit) if it has one,
    # otherwise the side panel's settings.
    $display = [string]$s.Display
    if ($display -eq 'Full') {
        $mstscArgs += '/f'
    } elseif ($display -eq 'Multi') {
        $mstscArgs += '/f'
        $mstscArgs += '/multimon'
    } elseif ($display -match '^Window:(\d+)x(\d+)$') {
        $mstscArgs += "/w:$($Matches[1])"
        $mstscArgs += "/h:$($Matches[2])"
    } else {
        if ($set.FullScreen) {
            $mstscArgs += '/f'
        } else {
            $mstscArgs += "/w:$($set.Width)"
            $mstscArgs += "/h:$($set.Height)"
        }
        if ($set.MultiMonitor) { $mstscArgs += '/multimon' }
    }
    if ($s.Gateway) { $mstscArgs += "/g:$($s.Gateway)" }

    Write-Log INFO ("Connect RDP: {0} -> {1} as {2} (admin session: {3}{4})" -f $s.Name, $address, $(if ($user) { $user } else { '(Windows will ask)' }), $admin, $(if ($s.Gateway) { ", gateway $($s.Gateway)" } else { '' }))
    Write-Log DEBUG "Command: mstsc.exe $($mstscArgs -join ' ')"
    try {
        # Full path to mstsc so a different program named mstsc.exe elsewhere in PATH
        # can never be picked up by mistake.
        Start-Process -FilePath "$env:SystemRoot\System32\mstsc.exe" -ArgumentList $mstscArgs
    } catch {
        Write-Log ERROR "Could not start Remote Desktop: $(Format-ErrorDetail $_)"
        [System.Windows.MessageBox]::Show("Could not start Remote Desktop:`n$($_.Exception.Message)",
            'RDP Launcher', 'OK', 'Error') | Out-Null
        return
    }

    # Record when we last connected - in the personal history only (Set-LastConnected), so
    # connecting never writes to a possibly shared servers.json - and in the connection record.
    if (-not $NoHistory) { Set-LastConnected $s }
    Write-ConnectionRecord $s 'RDP' $address ((@($(if ($admin) { 'admin' }), $(if ($s.Gateway) { "gateway $($s.Gateway)" })) | Where-Object { $_ }) -join ', ')
    $modeText = if ($admin) { ', admin session' } else { '' }
    Set-Status "Launched Remote Desktop for $($s.Name) ($target$modeText)."
}

# -----------------------------------------------------------------------------------------
# Connect-Selected
# What Connect, Enter, double-click and the right-click "Connect" do.
#   - One server selected: connect to it, using the panel's "Admin session" switch.
#   - Several selected (Ctrl+click / Shift+click): connect to each in turn, each with its
#     own saved settings (admin flag, username, gateway...). Above 5 servers the user is
#     asked first, to avoid opening dozens of windows by accident. A short pause between
#     them lets each Remote Desktop / PuTTY window start cleanly.
# -----------------------------------------------------------------------------------------
function Connect-Selected {
    $chosen = Get-SelectedServers
    if ($chosen.Count -eq 0) { return }
    if ($chosen.Count -eq 1) { Connect-Server -Server $chosen[0] -Admin ([bool]$ui.chkAdminSession.IsChecked); return }
    if ($chosen.Count -gt 5) {
        $answer = [System.Windows.MessageBox]::Show($window, "Open $($chosen.Count) connections at once?", 'Connect to several servers', 'YesNo', 'Question', 'No')
        if ($answer -ne 'Yes') { return }
    }
    Write-Log INFO ("Connecting to {0} servers: {1}" -f $chosen.Count, (($chosen | ForEach-Object { $_.Name }) -join ', '))
    foreach ($srv in $chosen) {
        Connect-Server -Server $srv
        Update-UI
        Start-Sleep -Milliseconds 400
    }
    Set-Status "Started connections to $($chosen.Count) servers."
}

# -----------------------------------------------------------------------------------------
# ConvertFrom-QuickAddress
# Turns what was typed in the search box into a temporary server object for quick connect:
#   ssh [user@]host[:port]     -> Linux (SSH); "user" becomes this connection's username
#   http(s)://host[:port]/path -> Web only
#   host[:port]                -> Windows (RDP)
# An IPv4 address goes in the IP field, anything else in the DNS field. Returns $null if
# the text does not look like an address (e.g. it contains spaces).
# The object is made with New-ServerObject, so it can be connected to like any server and
# used to pre-fill the Add dialog if the user chooses to save it.
# -----------------------------------------------------------------------------------------
function ConvertFrom-QuickAddress([string]$Text) {
    $text = $Text.Trim()
    $type = 'RDP'; $user = ''; $port = ''
    $web = $false; $scheme = 'https'; $webPort = ''; $webPath = ''
    if ($text -match '^(?i)https?://') {
        $uri = $null
        if (-not [Uri]::TryCreate($text, [UriKind]::Absolute, [ref]$uri)) { return $null }
        $type = 'WEB'; $web = $true; $scheme = $uri.Scheme.ToLower()
        $hostName = $uri.Host
        if (-not $uri.IsDefaultPort) { $webPort = [string]$uri.Port }
        $webPath = $uri.PathAndQuery.TrimStart('/')
    } else {
        if ($text -match '^(?i)ssh\s+(\S+)$') { $type = 'SSH'; $text = $Matches[1] }
        if ($text -notmatch '^(?:([^@\s]+)@)?([^@\s:]+)(?::(\d{1,5}))?$') { return $null }
        $user = [string]$Matches[1]; $hostName = $Matches[2]; $port = [string]$Matches[3]
    }
    $isIp = [bool]($hostName -as [System.Net.IPAddress]) -and $hostName.Contains('.')
    $srv = New-ServerObject $hostName $(if ($isIp) { '' } else { $hostName }) $(if ($isIp) { $hostName } else { '' }) `
                            '' '' '' $false $type $port $web $scheme $webPort $webPath
    $srv.MyUsername = $user
    return $srv
}

# -----------------------------------------------------------------------------------------
# Invoke-QuickConnect  (Enter in the search box)
#   1. A server whose name, DNS name or IP is exactly what was typed: connect to it.
#   2. Otherwise, if the search leaves exactly one server in the list: connect to it.
#   3. Several matches: nothing is opened; the list gets the focus so the user can pick one
#      with the arrow keys and press Enter.
#   4. No match: the text is treated as an address (ConvertFrom-QuickAddress) and connected
#      to straight away, without recording it in the history. Afterwards the user is asked
#      whether to save it to the list; Yes opens the Add dialog already filled in.
# -----------------------------------------------------------------------------------------
function Invoke-QuickConnect {
    $text = $ui.txtSearch.Text.Trim()
    if (-not $text) { return }
    $visible = @($ui.gridServers.ItemsSource)
    $exact = @($state.Servers | Where-Object { $_.Name -eq $text -or $_.DNS -eq $text -or $_.IP -eq $text }) | Select-Object -First 1
    $pick = $(if ($exact) { $exact } elseif ($visible.Count -eq 1) { $visible[0] } else { $null })
    if ($pick) {
        if ($visible -contains $pick) { $ui.gridServers.SelectedItem = $pick }
        Connect-Server -Server $pick
        return
    }
    if ($visible.Count -gt 1) {
        Set-Status "$($visible.Count) servers match '$text'. Pick one with the arrow keys and press Enter."
        $ui.gridServers.Focus() | Out-Null
        return
    }

    $temp = ConvertFrom-QuickAddress $text
    if (-not $temp) { Set-Status "No server matches '$text', and it does not look like an address to connect to."; return }
    Write-Log INFO "Quick connect to an address not in the list: $text"
    Connect-Server -Server $temp -NoHistory
    if ($state.ReadOnly) { return }
    $answer = [System.Windows.MessageBox]::Show($window, "Save '$text' to the server list?", 'Quick connect', 'YesNo', 'Question', 'No')
    if ($answer -eq 'Yes') { Add-Server -Prefill $temp }
}

# -----------------------------------------------------------------------------------------
# Get-DefaultFolder / Get-ConfiguredFolder
# The three movable folders are identified by their setting name:
#   'DataFolder'    servers.json         default: $AppDir
#   'LogFolder'     RDPLauncher.log      default: $AppDir
#   'SshLogFolder'  SSH transcripts      default: "RDP Launcher SSH Logs" in Documents
#                   (if Documents is redirected to a network share, the default is on that
#                   share too, so the transcripts are backed up with it)
# Get-DefaultFolder returns the default; Get-ConfiguredFolder returns the folder chosen in
# Settings, or the default if none was chosen (the setting is blank).
# Note: the folders actually IN USE can differ for one session if a chosen folder was not
# available at start-up ($ServersFile / $LogFile show what is really being used).
# -----------------------------------------------------------------------------------------
function Get-DefaultFolder([string]$Key) {
    switch ($Key) {
        'SshLogFolder' { return (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'RDP Launcher SSH Logs') }
        default        { return $AppDir }   # DataFolder and LogFolder
    }
}
# (Get-ConfiguredFolder - see the comment block above Get-DefaultFolder.)
function Get-ConfiguredFolder([string]$Key) {
    $chosen = ([string]$state.Settings.$Key).Trim()
    if ($chosen) { return $chosen }
    return (Get-DefaultFolder $Key)
}

# Where SSH session transcripts are saved (used by Get-SshLogPath and the SSH panel).
function Get-SshLogFolder { return (Get-ConfiguredFolder 'SshLogFolder') }

# -----------------------------------------------------------------------------------------
# Test-SameFolder
# Returns $true if two folder paths point to the same place, ignoring upper/lower case and
# a trailing "\". Used to tell whether a folder setting was actually changed, and whether
# the chosen folder is just the default.
# -----------------------------------------------------------------------------------------
function Test-SameFolder([string]$A, [string]$B) {
    $first  = ([string]$A).Trim().TrimEnd('\')
    $second = ([string]$B).Trim().TrimEnd('\')
    return ($first -eq $second)   # -eq ignores case in PowerShell
}

# -----------------------------------------------------------------------------------------
# Test-FolderWritable
# Checks that a folder can be used: creates it if it does not exist, then writes and
# deletes a small temporary file to prove the current user can save files there.
# Returns $null if everything worked, or a plain-English error message if not.
# Used by the Settings window before any location is changed, so a typo or a folder
# without write permission is caught before anything is moved.
# -----------------------------------------------------------------------------------------
function Test-FolderWritable([string]$Folder) {
    try {
        if (-not (Test-Path -LiteralPath $Folder)) { New-Item -ItemType Directory -Path $Folder -Force -ErrorAction Stop | Out-Null }
        $probe = Join-Path $Folder (".rdplauncher-write-test-{0}.tmp" -f [guid]::NewGuid().ToString('N'))
        [System.IO.File]::WriteAllText($probe, 'test')
        Remove-Item -LiteralPath $probe -Force -ErrorAction Stop
        return $null
    } catch {
        return $_.Exception.Message
    }
}

# -----------------------------------------------------------------------------------------
# Set-LogFolderInUse
# Switches the application log to a new folder from this point on. A line is written at
# the end of the old log saying where it continues, and the first line in the new log says
# where it came from, so the history can always be followed. Existing log files are not
# moved. $script: is needed to change the script-wide variables from inside a function.
# -----------------------------------------------------------------------------------------
function Set-LogFolderInUse([string]$Folder) {
    $oldFile = $LogFile
    $newFile = Join-Path $Folder 'RDPLauncher.log'
    if (Test-SameFolder $oldFile $newFile) { return }
    Write-Log INFO "Application log continues in $newFile"
    $script:LogFolderInUse = $Folder
    $script:LogFile        = $newFile
    $script:LogBackup      = Join-Path $Folder 'RDPLauncher.log.1'
    Write-Log INFO "Application log continued from $oldFile"
}

# -----------------------------------------------------------------------------------------
# Move-ServerList
# Switches the server list to servers.json in a new folder. Returns $true if the switch
# happened, $false if the user cancelled.
#   - No servers.json in the new folder yet: the current list is saved there.
#   - A servers.json already exists there (for example a team's shared list): the user is
#     asked whether to
#       Yes    = switch to that existing list (it is loaded and shown), or
#       No     = replace it with the current list (the existing file is first copied to
#                servers.json.bak-<date-time> in that folder, so nothing is lost), or
#       Cancel = change nothing.
# The old servers.json is left where it was (not deleted), so going back is easy.
# -----------------------------------------------------------------------------------------
function Move-ServerList([string]$Folder) {
    $newFile = Join-Path $Folder 'servers.json'
    if (Test-SameFolder $newFile $ServersFile) { return $true }

    if (Test-Path -LiteralPath $newFile) {
        # Count the servers in the existing file, for the question below. (foreach is used
        # because Windows PowerShell 5.1 returns a JSON array as one object; see Import-Servers.)
        $count = '?'
        try { $count = 0; foreach ($item in (Get-Content -LiteralPath $newFile -Raw | ConvertFrom-Json)) { $count++ } } catch { $count = 'an unreadable number of' }
        $answer = [System.Windows.MessageBox]::Show($Set.Window,
            "A server list already exists in that folder ($count servers):`n$newFile`n`n" +
            "Yes = switch to that list`nNo = replace it with your current list ($($state.Servers.Count) servers; a backup of the existing file is kept)`nCancel = change nothing",
            'Server list already exists', 'YesNoCancel', 'Question', 'Cancel')
        if ($answer -eq 'Cancel') { return $false }
        if ($answer -eq 'Yes') {
            $script:ServersFile = $newFile
            Import-Servers
            Write-Log INFO "Server list switched to the existing list in $newFile ($($state.Servers.Count) servers)"
        } else {
            $backup = "$newFile.bak-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
            Copy-Item -LiteralPath $newFile -Destination $backup -ErrorAction Stop
            $script:ServersFile = $newFile
            Save-Servers
            Write-Log INFO "Server list moved to $newFile, replacing the list there (backup: $backup)"
        }
    } else {
        $script:ServersFile = $newFile
        Save-Servers
        Write-Log INFO "Server list moved to $newFile ($($state.Servers.Count) servers)"
    }
    Update-GroupFilter
    Update-Grid
    return $true
}

# -----------------------------------------------------------------------------------------
# Get-SshLogPath
# Returns the full path of today's SSH transcript for a server, creating the folder if it
# does not exist yet. File name format:   <host>_<yyyy-MM-dd>_SSH.log
#   e.g.  esxi01.contoso.local_2026-12-03_SSH.log
#   <host> is the server's DNS name, or its IP if it has no DNS name. The DNS name is used
#   even when connecting by IP, so one server's logs always have the same name. Characters
#   that are not allowed in file names (such as the ":" in an IPv6 address) become "-".
#   The date is year-month-day so the files sort in date order.
# One file per server per day: every SSH session to that server on the same day is added
# to the end of the same file (PuTTY's -logappend), each one starting with PuTTY's own
# "PuTTY log <date> <time>" header line, so sessions are easy to tell apart.
# Throws an error if the folder cannot be created (for example a network share is offline);
# Connect-Ssh catches that and asks whether to connect without a log.
# -----------------------------------------------------------------------------------------
function Get-SshLogPath($Server) {
    $folder = Get-SshLogFolder
    if (-not (Test-Path -LiteralPath $folder)) { New-Item -ItemType Directory -Path $folder -Force -ErrorAction Stop | Out-Null }
    $hostName = @($Server.DNS, $Server.IP) | Where-Object { ([string]$_).Trim() } | Select-Object -First 1
    $safeHost = ([string]$hostName).Trim()
    foreach ($bad in [System.IO.Path]::GetInvalidFileNameChars()) { $safeHost = $safeHost.Replace([string]$bad, '-') }
    return (Join-Path $folder ("{0}_{1}_SSH.log" -f $safeHost, (Get-Date -Format 'yyyy-MM-dd')))
}

# -----------------------------------------------------------------------------------------
# Select-SshLogFolder
# "Change folder..." button: lets the user pick where SSH transcripts are saved, using the
# standard Windows folder picker (from Windows Forms, because WPF has no folder picker).
# The choice is saved in settings.json. Cancelling leaves the folder unchanged.
# -----------------------------------------------------------------------------------------
function Select-SshLogFolder {
    Add-Type -AssemblyName System.Windows.Forms
    $picker = New-Object System.Windows.Forms.FolderBrowserDialog
    $picker.Description  = 'Choose the folder for SSH session logs (transcripts)'
    $picker.SelectedPath = Get-SshLogFolder
    $picker.ShowNewFolderButton = $true
    if ($picker.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }
    # Choosing the default folder stores "" so the setting keeps following the default.
    $state.Settings.SshLogFolder = $(if (Test-SameFolder $picker.SelectedPath (Get-DefaultFolder 'SshLogFolder')) { '' } else { $picker.SelectedPath })
    Save-Settings
    $ui.txtSshLogFolder.Text = "Saved in: $(Get-SshLogFolder)"
    Write-Log INFO "SSH log folder changed to $($picker.SelectedPath)"
    Set-Status "SSH session logs will be saved in $($picker.SelectedPath)"
}

# -----------------------------------------------------------------------------------------
# Open-SshLogFolder
# "Open folder" button: opens the SSH transcript folder in File Explorer, creating it first
# if no SSH session has been logged yet.
# -----------------------------------------------------------------------------------------
function Open-SshLogFolder {
    $folder = Get-SshLogFolder
    if (-not (Test-Path -LiteralPath $folder)) { New-Item -ItemType Directory -Path $folder -Force | Out-Null }
    Start-Process -FilePath (Join-Path $env:SystemRoot 'explorer.exe') -ArgumentList "`"$folder`""
}

# -----------------------------------------------------------------------------------------
# Find-Putty
# Returns the full path to putty.exe, or $null if the user could not or did not locate it.
# Looks in this order:
#   1. The path remembered in settings.json from a previous run
#   2. Anywhere on the PATH (e.g. installed with winget/MSI, which adds it to PATH)
#   3. C:\Program Files\PuTTY and C:\Program Files (x86)\PuTTY (default install folders)
#   4. The same folder as this script (handy if putty.exe is kept on the share with it)
# If none of these exist, the user is asked to browse to putty.exe. The chosen location is
# saved so they are only asked once.
# -----------------------------------------------------------------------------------------
function Find-Putty {
    $candidates = @($state.Settings.PuttyPath)
    $cmd = Get-Command putty.exe -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($cmd) { $candidates += $cmd.Source }
    if ($env:ProgramFiles)        { $candidates += (Join-Path $env:ProgramFiles 'PuTTY\putty.exe') }
    if (${env:ProgramFiles(x86)}) { $candidates += (Join-Path ${env:ProgramFiles(x86)} 'PuTTY\putty.exe') }
    if ($PSScriptRoot)            { $candidates += (Join-Path $PSScriptRoot 'putty.exe') }

    foreach ($c in $candidates) {
        if ($c -and (Test-Path -LiteralPath $c)) {
            # Remember where it was found so the search is instant next time.
            if ($state.Settings.PuttyPath -ne $c) {
                Write-Log INFO "PuTTY found at $c"
                $state.Settings.PuttyPath = $c; Save-Settings
            }
            Write-Log DEBUG "Using PuTTY at $c"
            return $c
        }
    }

    # Not found anywhere: ask the user to locate it.
    Write-Log WARN ("PuTTY not found. Looked in: {0}" -f (($candidates | Where-Object { $_ }) -join '; '))
    $answer = [System.Windows.MessageBox]::Show(
        "PuTTY (putty.exe) could not be found on this PC.`n`nWould you like to browse to it now? " +
        "If PuTTY is not installed, you can download it from https://www.putty.org.",
        'PuTTY not found', 'YesNo', 'Question')
    if ($answer -ne 'Yes') { return $null }

    $dlg = New-Object Microsoft.Win32.OpenFileDialog
    $dlg.Title    = 'Locate putty.exe'
    $dlg.Filter   = 'PuTTY (putty.exe)|putty.exe|Programs (*.exe)|*.exe'
    $dlg.FileName = 'putty.exe'
    if (-not $dlg.ShowDialog($window)) { return $null }

    $state.Settings.PuttyPath = $dlg.FileName
    Save-Settings
    Write-Log INFO "PuTTY location chosen by user: $($dlg.FileName)"
    return $dlg.FileName
}

# -----------------------------------------------------------------------------------------
# Connect-Ssh
# Opens PuTTY to a Linux server. Returns $true if PuTTY was started, $false otherwise.
# Command line used:   putty.exe -ssh [user@]<server> -P <port> [-i <key>] [-proxycmd ...]
#   -ssh       use the SSH protocol (rather than whatever PuTTY's default profile uses)
#   -P         port (capital P in PuTTY)
#   -i         the server's SSH key file (.ppk), if you set one (personal.json)
#   -proxycmd  only for servers with a jump host - see Get-JumpProxyCommand
# The SSH username is the server's own username (personal.json) if it has one, otherwise
# the "SSH username" box. If both are blank, PuTTY asks for it.
# The password is never passed (-pw is deliberately not used): PuTTY prompts for it, or
# signs in with a key if Pageant is running. Host key warnings (first connection to a new
# server) are shown by PuTTY itself as normal.
#
# Session log (transcript), when "Save a transcript" is ticked:
#   -sessionlog "<file>"  PuTTY's "All session output" logging: everything shown in the
#                         PuTTY window is also written to the file (see Get-SshLogPath for
#                         the file name). Useful as a config backup (e.g. run "show run" or
#                         "cat" a config file) and as a record of what was done.
#   -logappend            if today's file already exists, add to the end instead of PuTTY
#                         asking whether to overwrite it.
#   The path is wrapped in quotes because folders such as "My Documents" contain spaces.
#   Passwords typed at prompts (login, sudo) are not shown on screen by the server, so they
#   are not in the transcript. Anything that IS shown on screen is recorded, so be aware
#   that e.g. "cat" of a file containing secrets ends up in the log.
#   "All session output" also records terminal control codes (colours, cursor moves), so a
#   few lines may contain odd characters when opened in Notepad; the text itself is intact.
#   If the log folder cannot be created (e.g. the network share is offline), the user is
#   asked whether to connect without a log.
#   When PuTTY closes, a plain-text copy (.txt) of the transcript is made if that is turned
#   on in Settings (see Update-SshTranscripts); the PuTTY process is remembered for that.
# -----------------------------------------------------------------------------------------
function Connect-Ssh($Server, [string]$Target) {
    $putty = Find-Putty
    if (-not $putty) { Set-Status 'PuTTY was not found, so the SSH connection was not started.'; return $false }

    $sshUser = $(if ($Server.MyUsername) { [string]$Server.MyUsername } else { [string]$state.Settings.SshUsername })
    if ($Server.PSObject.Properties['AskUser'] -and $Server.AskUser) { $sshUser = '' }   # e.g. SSH to a management controller
    $dest    = if ($sshUser) { "$sshUser@$Target" } else { $Target }
    $puttyArgs = @('-ssh', $dest, '-P', (Get-Port $Server))
    if ($Server.KeyFile) {
        if (-not (Test-Path -LiteralPath $Server.KeyFile)) {
            Set-Status "Your SSH key file for $($Server.Name) was not found: $($Server.KeyFile). Use Edit to fix it."
            Write-Log WARN "SSH key file not found for $($Server.Name): $($Server.KeyFile)"
            return $false
        }
        $puttyArgs += @('-i', "`"$($Server.KeyFile)`"")
    }
    if ($Server.JumpHost) {
        try {
            $proxy = Get-JumpProxyCommand $Server $putty $sshUser
        } catch {
            Write-Log WARN "Jump host for $($Server.Name) not usable: $($_.Exception.Message)"
            [System.Windows.MessageBox]::Show($window, "Cannot go through the jump host $($Server.JumpHost):`n`n$($_.Exception.Message)",
                'Jump host', 'OK', 'Warning') | Out-Null
            return $false
        }
        $puttyArgs += @('-proxycmd', "`"$proxy`"")
    }

    # Session transcript
    $logPath = $null
    if ($state.Settings.SshLogEnabled) {
        try {
            $logPath = Get-SshLogPath $Server
            $puttyArgs += @('-sessionlog', "`"$logPath`"", '-logappend')
        } catch {
            Write-Log WARN "Could not prepare the SSH session log in $(Get-SshLogFolder): $(Format-ErrorDetail $_)"
            $answer = [System.Windows.MessageBox]::Show($window,
                "The SSH session log could not be created in:`n$(Get-SshLogFolder)`n`n$($_.Exception.Message)`n`nConnect anyway WITHOUT a session log?",
                'SSH session log', 'YesNo', 'Warning', 'No')
            if ($answer -ne 'Yes') {
                Write-Log INFO "SSH connection to $($Server.Name) cancelled because the session log could not be created"
                Set-Status 'SSH connection cancelled: the session log folder is not available.'
                return $false
            }
            Write-Log INFO "User chose to connect to $($Server.Name) without a session log"
        }
    }

    Write-Log INFO ("Connect SSH: {0} -> {1}:{2} as {3}{4}" -f $Server.Name, $Target, (Get-Port $Server), $(if ($sshUser) { $sshUser } else { '(PuTTY will ask)' }), $(if ($Server.JumpHost) { " via $($Server.JumpHost)" } else { '' }))
    if ($logPath) { Write-Log INFO "SSH session log: $logPath" }
    Write-Log DEBUG "Command: `"$putty`" $($puttyArgs -join ' ')"
    try {
        $proc = Start-Process -FilePath $putty -ArgumentList $puttyArgs -PassThru
        if ($logPath -and $state.Settings.SshCleanCopy -and $proc) {
            $state.PuttySessions.Add([pscustomobject]@{ Process = $proc; Log = $logPath })
        }
        Write-ConnectionRecord $Server 'SSH' "${Target}:$(Get-Port $Server)" $(if ($Server.JumpHost) { "via $($Server.JumpHost)" } else { '' })
        return $true
    } catch {
        Write-Log ERROR "Could not start PuTTY ($putty): $(Format-ErrorDetail $_)"
        [System.Windows.MessageBox]::Show("Could not start PuTTY:`n$($_.Exception.Message)",
            'RDP Launcher', 'OK', 'Error') | Out-Null
        return $false
    }
}

# -----------------------------------------------------------------------------------------
# ConvertFrom-JumpHost
# Splits a jump host written as [user@]host[:port] into its parts. The user defaults to
# $DefaultUser (the SSH username used for the server itself) and the port to 22.
# Returns $null if the text is not in that form.
# -----------------------------------------------------------------------------------------
function ConvertFrom-JumpHost([string]$Text, [string]$DefaultUser) {
    if ($Text.Trim() -notmatch '^(?:([^@\s]+)@)?([^@\s:]+)(?::(\d{1,5}))?$') { return $null }
    return [pscustomobject]@{
        User = $(if ($Matches[1]) { $Matches[1] } else { $DefaultUser })
        Host = $Matches[2]
        Port = $(if ($Matches[3]) { $Matches[3] } else { '22' })
    }
}

# -----------------------------------------------------------------------------------------
# Get-ShortPath
# The old-style 8.3 short form of a file path (e.g. C:\PROGRA~1\PuTTY\plink.exe), which has
# no spaces. Used inside PuTTY's proxy command, where a path with spaces cannot be quoted
# reliably. If the short form is not available (short names can be turned off on a
# drive), the normal path is returned.
# -----------------------------------------------------------------------------------------
function Get-ShortPath([string]$Path) {
    try { return (New-Object -ComObject Scripting.FileSystemObject).GetFile($Path).ShortPath } catch { return $Path }
}

# -----------------------------------------------------------------------------------------
# Get-JumpProxyCommand
# Builds the PuTTY "local proxy command" that goes through a server's jump host (bastion):
#   plink.exe -batch -P <jump port> [-i <key>] -nc %host:%port [user@]<jump host>
# PuTTY starts this instead of connecting directly. plink signs in to the jump host and
# "-nc" asks the jump host to open a plain connection on to the real server (%host and
# %port are filled in by PuTTY), and PuTTY then runs the normal SSH session through it -
# the real server's login prompt appears in the PuTTY window as usual.
# Rules and limits (also explained in the Add/Edit dialog):
#   - plink.exe must be in the same folder as putty.exe (it is part of the PuTTY install).
#   - -batch: plink cannot ask anything, so the jump host login must use an SSH key, either
#     loaded in Pageant or the server's key file (-i). No password is ever passed.
#   - plink must already trust the jump host's host key: connect to the jump host once
#     with PuTTY and accept its key.
#   - PuTTY treats backslashes in the proxy command as escape characters, so every "\" is
#     doubled, and paths are given in short (8.3) form so they contain no spaces.
# Throws an error with a readable message if it cannot be built.
# -----------------------------------------------------------------------------------------
function Get-JumpProxyCommand($Server, [string]$Putty, [string]$User) {
    $jump = ConvertFrom-JumpHost $Server.JumpHost $User
    if (-not $jump) { throw "'$($Server.JumpHost)' is not in the form [user@]host[:port]." }
    $plink = Join-Path (Split-Path -Parent $Putty) 'plink.exe'
    if (-not (Test-Path -LiteralPath $plink)) { throw "plink.exe was not found next to PuTTY:`n$plink`n`nIt is installed with the full PuTTY package." }
    $parts = @((Get-ShortPath $plink), '-batch', '-P', $jump.Port)
    if ($Server.KeyFile) { $parts += @('-i', (Get-ShortPath $Server.KeyFile)) }
    $parts += @('-nc', '%host:%port', $(if ($jump.User) { "$($jump.User)@$($jump.Host)" } else { $jump.Host }))
    foreach ($part in $parts) {
        if ($part.Contains(' ')) { throw "The path '$part' contains spaces and has no short (8.3) form, so it cannot be used in PuTTY's proxy command. Move the file to a folder without spaces." }
    }
    return (($parts -join ' ').Replace('\', '\\'))
}

# -----------------------------------------------------------------------------------------
# Find-WinScp
# Returns the full path to WinSCP.exe, or $null. Same idea as Find-Putty: the remembered
# path, then PATH, then the usual install folders (all users and per-user), then the
# script's own folder; if none exists the user may browse to it. The choice is saved.
# -----------------------------------------------------------------------------------------
function Find-WinScp {
    $candidates = @($state.Settings.WinScpPath)
    $cmd = Get-Command WinSCP.exe -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($cmd) { $candidates += $cmd.Source }
    if ($env:ProgramFiles)        { $candidates += (Join-Path $env:ProgramFiles 'WinSCP\WinSCP.exe') }
    if (${env:ProgramFiles(x86)}) { $candidates += (Join-Path ${env:ProgramFiles(x86)} 'WinSCP\WinSCP.exe') }
    if ($env:LOCALAPPDATA)        { $candidates += (Join-Path $env:LOCALAPPDATA 'Programs\WinSCP\WinSCP.exe') }
    if ($PSScriptRoot)            { $candidates += (Join-Path $PSScriptRoot 'WinSCP.exe') }
    foreach ($c in $candidates) {
        if ($c -and (Test-Path -LiteralPath $c)) {
            if ($state.Settings.WinScpPath -ne $c) { Write-Log INFO "WinSCP found at $c"; $state.Settings.WinScpPath = $c; Save-Settings }
            return $c
        }
    }
    Write-Log WARN 'WinSCP not found'
    $answer = [System.Windows.MessageBox]::Show($window,
        "WinSCP (WinSCP.exe) could not be found on this PC.`n`nWould you like to browse to it now? If it is not installed, it can be downloaded from https://winscp.net.",
        'WinSCP not found', 'YesNo', 'Question')
    if ($answer -ne 'Yes') { return $null }
    $dlg = New-Object Microsoft.Win32.OpenFileDialog
    $dlg.Title = 'Locate WinSCP.exe'; $dlg.Filter = 'WinSCP (WinSCP.exe)|WinSCP.exe|Programs (*.exe)|*.exe'; $dlg.FileName = 'WinSCP.exe'
    if (-not $dlg.ShowDialog($window)) { return $null }
    $state.Settings.WinScpPath = $dlg.FileName; Save-Settings
    Write-Log INFO "WinSCP location chosen by user: $($dlg.FileName)"
    return $dlg.FileName
}

# -----------------------------------------------------------------------------------------
# Open-WinScp  (right-click menu and TOOLS button, Linux servers)
# Opens WinSCP's file manager on the server over SFTP:
#   WinSCP.exe sftp://[user@]<server>:<port>/ [/privatekey="<key>"]
#              [/rawsettings Tunnel=1 TunnelHostName=... TunnelPortNumber=... TunnelUserName=...]
# Same username, key file and jump host as PuTTY uses. No password is ever passed: WinSCP
# asks for it (or uses the key / Pageant).
# -----------------------------------------------------------------------------------------
function Open-WinScp($Server = (Get-Selected)) {
    if (-not $Server -or -not $Server.IsSsh) { return }
    $target = Get-Target $Server
    if (-not $target) { Set-Status 'This server has no DNS name or IP address.'; return }
    $winscp = Find-WinScp
    if (-not $winscp) { Set-Status 'WinSCP was not found, so it was not opened.'; return }

    $user = $(if ($Server.MyUsername) { [string]$Server.MyUsername } else { [string]$state.Settings.SshUsername })
    $hostPart = $(if ($target.Contains(':')) { "[$target]" } else { $target })
    $url = 'sftp://' + $(if ($user) { [Uri]::EscapeDataString($user) + '@' } else { '' }) + "${hostPart}:$(Get-Port $Server)/"
    $winArgs = @($url)
    if ($Server.KeyFile) { $winArgs += "/privatekey=`"$($Server.KeyFile)`"" }
    if ($Server.JumpHost) {
        $jump = ConvertFrom-JumpHost $Server.JumpHost $user
        if ($jump) {
            $winArgs += @('/rawsettings', 'Tunnel=1', "TunnelHostName=$($jump.Host)", "TunnelPortNumber=$($jump.Port)")
            if ($jump.User)      { $winArgs += "TunnelUserName=$($jump.User)" }
            if ($Server.KeyFile) { $winArgs += "TunnelPublicKeyFile=`"$($Server.KeyFile)`"" }
        }
    }
    Write-Log INFO "Open WinSCP: $($Server.Name) -> $url$(if ($Server.JumpHost) { " via $($Server.JumpHost)" })"
    Write-Log DEBUG "Command: `"$winscp`" $($winArgs -join ' ')"
    try {
        Start-Process -FilePath $winscp -ArgumentList $winArgs
    } catch {
        Write-Log ERROR "Could not start WinSCP: $(Format-ErrorDetail $_)"
        [System.Windows.MessageBox]::Show("Could not start WinSCP:`n$($_.Exception.Message)", 'RDP Launcher', 'OK', 'Error') | Out-Null
        return
    }
    Set-LastConnected $Server
    Write-ConnectionRecord $Server 'SFTP' "${target}:$(Get-Port $Server)"
    Set-Status "Opened WinSCP for $($Server.Name)."
}

# -----------------------------------------------------------------------------------------
# Get-ToolUserName / Get-ToolCredential
# The Windows tools (Computer Management, Services, Event Viewer, C$ share, PowerShell,
# Server info, Shadow, server certificate stores, the CA) can run with a DIFFERENT account
# from the one running this app - typically your admin account - when Settings "Ask for
# credentials when opening Windows tools" is on (the default).
# Passwords are NEVER saved and never written anywhere:
#   - Computer Management, Services and Event Viewer are started through Windows' own
#     "runas /netonly", which asks for the password in its own window; this app never
#     sees it. /savecred is never used.
#   - The C$ share is opened after "net use ... /persistent:no", which asks for the
#     password itself; nothing is stored in Credential Manager (/savecred is not used).
#     The connection lasts until you sign out.
#   - PowerShell remote sessions ask with Get-Credential inside the new PowerShell window.
#   - Server info, Shadow, server certificate stores, the CA view and the Services and
#     Event log windows ask with the standard Windows credential box (Get-ToolCredential). The answer is kept in memory only, for
#     that one action, and then dropped. It is never logged or saved.
# Get-ToolUserName returns the username to suggest: the server's own username (Add/Edit),
# otherwise the Windows username in the side panel, otherwise it asks for one. Returns ''
# if the user cancels.
# Get-ToolCredential returns an object: Ask ($false = setting off, use your current
# account), Cancelled ($true = the user cancelled the prompt), Credential (a PSCredential).
# -----------------------------------------------------------------------------------------
function Get-ToolUserName($Server) {
    $user = $(if ($Server.MyUsername) { [string]$Server.MyUsername } else { $ui.txtUser.Text.Trim() })
    if ($user) { return $user }
    Add-Type -AssemblyName Microsoft.VisualBasic
    return ([Microsoft.VisualBasic.Interaction]::InputBox("Which account should be used on $($Server.Name)?`n`nFor example DOMAIN\admin-user. The password is asked for next and is never saved.",
                                                          'Account for Windows tools', '')).Trim()
}
# (Get-ToolCredential - see the comment block above Get-ToolUserName.)
function Get-ToolCredential($Server, [string]$Purpose) {
    if (-not $state.Settings.AskToolCredentials) { return [pscustomobject]@{ Ask = $false; Cancelled = $false; Credential = $null } }
    $prompt = @{ Message = "$Purpose`nUsed only for this and never saved." }
    $user = $(if ($Server) { $(if ($Server.MyUsername) { [string]$Server.MyUsername } else { $ui.txtUser.Text.Trim() }) } else { $ui.txtUser.Text.Trim() })
    if ($user) { $prompt.UserName = $user }
    $cred = $null
    try { $cred = Get-Credential @prompt } catch { $cred = $null }
    if (-not $cred) { Set-Status 'Cancelled - no credentials were entered.' }
    return [pscustomobject]@{ Ask = $true; Cancelled = (-not $cred); Credential = $cred }
}

# -----------------------------------------------------------------------------------------
# Invoke-WindowsTool  (right-click menu and TOOLS buttons, Windows servers; Ping for all)
# Opens a standard Windows admin tool pointed at the server:
#   Share        File Explorer at \\<server>\c$
#   CompMgmt     Computer Management   (mmc compmgmt.msc /computer=\\<server>)
#   Services     Services console      (mmc services.msc /computer=\\<server>)
#   Events       Event Viewer          (eventvwr.exe <server>)
#                These three classic MMC tools talk to the server over RPC, which needs
#                extra firewall rules (Remote Event Log Management, Remote Service
#                Management...). They are only offered when Settings "Also show the
#                classic MMC tools" is on; the Services and Event log windows
#                (Show-ServicesWindow, Show-EventLogWindow) do the same over PowerShell
#                remoting instead.
#   PowerShell   a new PowerShell window running Enter-PSSession -ComputerName <server>
#                (needs PowerShell remoting - WinRM - on the server)
#   Ping         a command window running "ping -t <server>" (close it to stop; no
#                credentials needed)
# With "Ask for credentials when opening Windows tools" on (Settings, default), each tool
# asks for the password of the account to use, every time (see Get-ToolUserName above for
# how, and why nothing is saved):
#   CompMgmt / Services / Events:  runas /netonly /user:<account> "<tool>" - a small
#       window asks for the password, then the tool opens. /netonly means the account is
#       used for everything the tool does ON THE SERVER; on this PC it still runs as you.
#   Share:  net use \\<server>\c$ * /user:<account> /persistent:no - a small window asks
#       for the password, then File Explorer opens the share. If Windows says you are
#       already connected to that server with another account (error 1219), close other
#       connections to it or use its IP address instead of its name.
#   PowerShell:  Enter-PSSession -Credential (Get-Credential ...) in the new window.
# With the setting off, the tools run as the account running this app, as before 2.5.
# -----------------------------------------------------------------------------------------
function Invoke-WindowsTool([string]$Tool, $Server = (Get-Selected)) {
    if (-not $Server) { return }
    $target = Get-Target $Server
    if (-not $target) { Set-Status 'This server has no DNS name or IP address.'; return }
    $sys = Join-Path $env:SystemRoot 'System32'
    $ask = [bool]$state.Settings.AskToolCredentials
    $user = ''
    if ($ask -and $Tool -ne 'Ping') {
        $user = Get-ToolUserName $Server
        if (-not $user) { Set-Status 'Cancelled - no account was given.'; return }
        if ($user -match '"') { Set-Status 'The account name cannot contain quotes.'; return }
    }
    Write-Log INFO ("Windows tool '{0}' for {1} ({2}){3}" -f $Tool, $Server.Name, $target, $(if ($user) { " as $user" } else { '' }))

    # The command line of each MMC-based tool (used directly, or inside runas).
    $toolCommand = switch ($Tool) {
        'CompMgmt' { "$sys\mmc.exe $sys\compmgmt.msc /computer=\\$target" }
        'Services' { "$sys\mmc.exe $sys\services.msc /computer=\\$target" }
        'Events'   { "$sys\eventvwr.exe $target" }
        default    { '' }
    }
    switch ($Tool) {
        { $_ -in 'CompMgmt', 'Services', 'Events' } {
            if ($ask) {
                # runas asks for the password in its own window; /savecred is never used.
                Start-Process -FilePath "$sys\runas.exe" -ArgumentList @('/netonly', "/user:$user", "`"$toolCommand`"")
            } else {
                $exe, $rest = $toolCommand -split ' ', 2
                Start-Process -FilePath $exe -ArgumentList $rest
            }
        }
        'Share' {
            if ($ask) {
                # net use asks for the password (*). /persistent:no and no /savecred: nothing
                # is remembered after you sign out. If it fails, the window pauses so the
                # reason can be read.
                $cmd = "/c net use \\$target\c$ * /user:$user /persistent:no && (start `"`" explorer.exe \\$target\c$) || pause"
                Start-Process -FilePath "$sys\cmd.exe" -ArgumentList $cmd
            } else {
                Start-Process -FilePath (Join-Path $env:SystemRoot 'explorer.exe') -ArgumentList "\\$target\c$"
            }
        }
        'Ping' { Start-Process -FilePath "$sys\cmd.exe" -ArgumentList "/k ping -t $target" }
        'PowerShell' {
            $hostQuoted = $target.Replace("'", "''")
            $command = "Enter-PSSession -ComputerName '$hostQuoted'"
            $who = $(if ($user) { $user } else { $(if ($Server.MyUsername) { [string]$Server.MyUsername } else { $ui.txtUser.Text.Trim() }) })
            if ($ask -or $who) {
                $command += " -Credential (Get-Credential" + $(if ($who) { " -UserName '$($who.Replace("'", "''"))'" } else { '' }) +
                            " -Message 'Password for $hostQuoted - it is not saved')"
            }
            Start-Process -FilePath "$sys\WindowsPowerShell\v1.0\powershell.exe" -ArgumentList @('-NoExit', '-Command', "`"$command`"")
        }
    }
    Set-Status "Opened $Tool for $($Server.Name)$(if ($ask -and $Tool -ne 'Ping') { ' - enter the password in the window that opened' })."
}

# -----------------------------------------------------------------------------------------
# $ServiceListProbe / $ServiceActionProbe / $EventLogProbe  (background work - see
# Start-BackgroundWork)
# All three run on the server through PowerShell remoting (Invoke-Command over WinRM),
# the same channel as Server info and the certificate stores - no RPC/MMC firewall rules
# are needed. With $Credential they use that account, otherwise your Windows account.
#   $ServiceListProbe    every service: Name, DisplayName, State, StartMode, DelayedAutoStart,
#                        StartName (the account it runs as), Description (Win32_Service).
#   $ServiceActionProbe  Start, Stop or Restart the named services one by one, returning
#                        for each: Name, Ok, Error, Status afterwards. Stopping a service
#                        that others depend on fails with Windows' own message (nothing is
#                        forced).
#   $EventLogProbe       Get-WinEvent with a filter (log, levels, start time, event IDs,
#                        source) and a maximum number of events, newest first. Returns Time,
#                        Id, Level, LevelName, Source, Message. "No events found" is not an
#                        error, just an empty list.
# Each returns Ok, Error and Items.
# -----------------------------------------------------------------------------------------
$ServiceListProbe = {
    param([string]$Computer, $Credential)
    $remote = @{ ComputerName = $Computer; ErrorAction = 'Stop'; ScriptBlock = {
        Get-CimInstance -ClassName Win32_Service | ForEach-Object {
            [pscustomobject]@{ Name = $_.Name; DisplayName = $_.DisplayName; State = $_.State; StartMode = $_.StartMode
                               DelayedAutoStart = $_.DelayedAutoStart; StartName = $_.StartName; Description = $_.Description }
        }
    } }
    if ($Credential) { $remote.Credential = $Credential }
    try { return [pscustomobject]@{ Ok = $true; Error = ''; Items = @(Invoke-Command @remote) } }
    catch { return [pscustomobject]@{ Ok = $false; Error = $_.Exception.Message; Items = @() } }
}
$ServiceActionProbe = {
    param([string]$Computer, $Credential, [string[]]$Names, [string]$Action)
    $remote = @{ ComputerName = $Computer; ErrorAction = 'Stop'; ArgumentList = @($Names, $Action); ScriptBlock = {
        param($Names, $Action)
        foreach ($n in $Names) {
            try {
                switch ($Action) {
                    'Start'   { Start-Service -Name $n -ErrorAction Stop }
                    'Stop'    { Stop-Service -Name $n -ErrorAction Stop }
                    'Restart' { Restart-Service -Name $n -ErrorAction Stop }
                }
                [pscustomobject]@{ Name = $n; Ok = $true; Error = ''; Status = [string](Get-Service -Name $n).Status }
            } catch {
                [pscustomobject]@{ Name = $n; Ok = $false; Error = $_.Exception.Message; Status = '' }
            }
        }
    } }
    if ($Credential) { $remote.Credential = $Credential }
    try { return [pscustomobject]@{ Ok = $true; Error = ''; Items = @(Invoke-Command @remote) } }
    catch { return [pscustomobject]@{ Ok = $false; Error = $_.Exception.Message; Items = @() } }
}
$EventLogProbe = {
    param([string]$Computer, $Credential, [hashtable]$Filter, [int]$Max)
    $remote = @{ ComputerName = $Computer; ErrorAction = 'Stop'; ArgumentList = @($Filter, $Max); ScriptBlock = {
        param($Filter, $Max)
        try {
            Get-WinEvent -FilterHashtable $Filter -MaxEvents $Max -ErrorAction Stop | ForEach-Object {
                [pscustomobject]@{ Time = $_.TimeCreated; Id = $_.Id; Level = $_.Level; LevelName = $_.LevelDisplayName
                                   Source = $_.ProviderName; Message = $_.Message }
            }
        } catch {
            if ($_.FullyQualifiedErrorId -notmatch 'NoMatchingEventsFound') { throw }
        }
    } }
    if ($Credential) { $remote.Credential = $Credential }
    try { return [pscustomobject]@{ Ok = $true; Error = ''; Items = @(Invoke-Command @remote) } }
    catch { return [pscustomobject]@{ Ok = $false; Error = $_.Exception.Message; Items = @() } }
}

# -----------------------------------------------------------------------------------------
# Show-ServicesWindow / Update-ServicesList / Invoke-ServiceAction
# "Services" (TOOLS button and right-click, Windows servers): the server's services over
# PowerShell remoting, replacing the classic Services console (which needs RPC firewall
# rules).
#   - Asks for an account once when the window opens (Get-ToolCredential). The credential
#     stays in memory ($Svc.Cred) only while the window is open and is dropped when it
#     closes; it is never saved.
#   - The list loads in the background. Show: All services / Running / Stopped /
#     "Automatic but not running" (often the interesting ones); the search box looks in the
#     name, service name, description and account (0.3 s after typing stops).
#   - Start / Stop / Restart act on the selected services after a confirmation that lists
#     them; the result for each (or Windows' error, e.g. dependent services) is shown and
#     logged, then the list is reloaded.
# One Services window at a time: opening it for another server replaces it.
# -----------------------------------------------------------------------------------------
function Show-ServicesWindow($Server = (Get-Selected)) {
    if (-not $Server -or -not $Server.IsRdp) { return }
    $target = Get-Target $Server
    if (-not $target) { Set-Status 'This server has no DNS name or IP address.'; return }
    if ($Svc.Window) { $Svc.Window.Close() }
    $login = Get-ToolCredential $Server "Account to manage the services on $($Server.Name):"
    if ($login.Cancelled) { return }
    $w = New-Window $ServicesXaml
    $Svc.Window = $w.Window; $Svc.C = $w.Controls; $Svc.Server = $Server; $Svc.Target = $target
    $Svc.Cred = $login.Credential; $Svc.Rows = $null; $Svc.Busy = $false
    $Svc.Window.Owner = $window
    $Svc.Window.Title = "Services - $($Server.Name)"
    $Svc.C.lblSvcTitle.Text = "Services on $($Server.Name)"
    $Svc.C.cbSvcShow.ItemsSource = @('All services', 'Running', 'Stopped', 'Automatic but not running')
    $Svc.C.cbSvcShow.SelectedIndex = 0
    $Svc.SearchTimer = New-Object System.Windows.Threading.DispatcherTimer
    $Svc.SearchTimer.Interval = [TimeSpan]::FromMilliseconds(300)
    $Svc.SearchTimer.add_Tick({ $Svc.SearchTimer.Stop(); try { Update-ServicesList } catch { Write-Log WARN "Services filter: $(Format-ErrorDetail $_)" } })

    $Svc.Load = {
        $Svc.C.lblSvcSummary.Text = "Reading the services on $($Svc.Target)..."
        $Svc.C.btnSvcRefresh.IsEnabled = $false
        Start-BackgroundWork $ServiceListProbe @($Svc.Target, $Svc.Cred) {
            param($Output, $Failure, $Context)
            if (-not $Svc.Window) { return }
            $res = $null; foreach ($o in $Output) { $res = $o }
            $Svc.C.btnSvcRefresh.IsEnabled = $true
            if (-not $res -or -not $res.Ok) {
                $err = $(if ($res) { $res.Error } elseif ($Failure) { $Failure } else { 'no answer' })
                $Svc.C.lblSvcSummary.Text = "Could not read the services: $err"
                Write-Log WARN "Services of $($Svc.Server.Name) could not be read: $err"
                return
            }
            $rows = New-Object System.Collections.Generic.List[object]
            foreach ($item in ($res.Items | Sort-Object DisplayName)) {
                $startType = switch ([string]$item.StartMode) { 'Auto' { $(if ($item.DelayedAutoStart) { 'Automatic (delayed)' } else { 'Automatic' }) } 'Manual' { 'Manual' } 'Disabled' { 'Disabled' } default { [string]$item.StartMode } }
                $color = switch ([string]$item.State) { 'Running' { $CertColors.Good } 'Stopped' { $CertColors.Error } default { $CertColors.Warn } }
                $rows.Add([pscustomobject]@{
                    Name = $item.Name; DisplayName = $item.DisplayName; State = $item.State; StartMode = [string]$item.StartMode
                    StartType = $startType; Account = $item.StartName; Description = $item.Description; Color = $color
                    Search = ("$($item.DisplayName) $($item.Name) $($item.Description) $($item.StartName)").ToLowerInvariant()
                })
            }
            $Svc.Rows = $rows
            $Svc.LoadedAt = Get-Date
            Update-ServicesList
        } $null
    }

    $Svc.C.cbSvcShow.add_SelectionChanged({ Invoke-Safely 'Services filter' { Update-ServicesList } })
    $Svc.C.txtSvcSearch.add_TextChanged({
        $Svc.C.hintSvcSearch.Visibility = $(if ($Svc.C.txtSvcSearch.Text) { 'Collapsed' } else { 'Visible' })
        $Svc.SearchTimer.Stop(); $Svc.SearchTimer.Start()
    })
    $Svc.C.gridSvc.add_SelectionChanged({
        $any = ($Svc.C.gridSvc.SelectedItems.Count -gt 0) -and -not $Svc.Busy
        foreach ($b in 'btnSvcStart', 'btnSvcStop', 'btnSvcRestart') { $Svc.C[$b].IsEnabled = $any }
    })
    $Svc.C.btnSvcRefresh.add_Click({ Invoke-Safely 'Refresh services' { & $Svc.Load } })
    $Svc.C.btnSvcStart.add_Click({   Invoke-Safely 'Start service'   { Invoke-ServiceAction 'Start' } })
    $Svc.C.btnSvcStop.add_Click({    Invoke-Safely 'Stop service'    { Invoke-ServiceAction 'Stop' } })
    $Svc.C.btnSvcRestart.add_Click({ Invoke-Safely 'Restart service' { Invoke-ServiceAction 'Restart' } })
    $Svc.C.btnSvcClose.add_Click({ $Svc.Window.Close() })
    $Svc.Window.add_Closed({ $Svc.SearchTimer.Stop(); $Svc.Cred = $null; $Svc.Rows = $null; $Svc.Window = $null })   # drop the credential
    $Svc.Window.add_ContentRendered({ Invoke-Safely 'Read services' { & $Svc.Load } })
    Write-Log INFO ("Services window for {0} ({1}){2}" -f $Server.Name, $target, $(if ($Svc.Cred) { " as $($Svc.Cred.UserName)" } else { '' }))
    $Svc.Window.Show()
}
# (Update-ServicesList - see the comment block above Show-ServicesWindow.)
function Update-ServicesList {
    if (-not $Svc.Window -or -not $Svc.Rows) { return }
    $show = $Svc.C.cbSvcShow.SelectedIndex
    $find = $Svc.C.txtSvcSearch.Text.Trim().ToLowerInvariant()
    $shown = New-Object System.Collections.Generic.List[object]
    $running = 0; $autoStopped = 0
    foreach ($row in $Svc.Rows) {
        if ($row.State -eq 'Running') { $running++ }
        $isAutoStopped = ($row.StartMode -eq 'Auto' -and $row.State -ne 'Running')
        if ($isAutoStopped) { $autoStopped++ }
        if ($show -eq 1 -and $row.State -ne 'Running') { continue }
        if ($show -eq 2 -and $row.State -ne 'Stopped') { continue }
        if ($show -eq 3 -and -not $isAutoStopped) { continue }
        if ($find -and $row.Search.IndexOf($find, [StringComparison]::Ordinal) -lt 0) { continue }
        $shown.Add($row)
    }
    $Svc.C.gridSvc.ItemsSource = $shown
    $Svc.C.lblSvcSummary.Text = "$($shown.Count) of $($Svc.Rows.Count) services shown - $running running, $autoStopped set to Automatic but not running.  Read at $($Svc.LoadedAt.ToString('HH:mm:ss'))."
}
# (Invoke-ServiceAction - see the comment block above Show-ServicesWindow.)
function Invoke-ServiceAction([string]$Action) {
    $picked = @(); foreach ($row in $Svc.C.gridSvc.SelectedItems) { $picked += $row }
    if ($picked.Count -eq 0 -or $Svc.Busy) { return }
    $list = (($picked | Select-Object -First 15 | ForEach-Object { "  $($_.DisplayName)  ($($_.State))" }) -join "`n") +
            $(if ($picked.Count -gt 15) { "`n  ... and $($picked.Count - 15) more" } else { '' })
    $answer = [System.Windows.MessageBox]::Show($Svc.Window, "$Action these service(s) on $($Svc.Server.Name)?`n`n$list", "$Action service", 'YesNo', 'Warning', 'No')
    if ($answer -ne 'Yes') { return }
    $names = [string[]]@($picked | ForEach-Object { $_.Name })
    $Svc.Busy = $true
    foreach ($b in 'btnSvcStart', 'btnSvcStop', 'btnSvcRestart', 'btnSvcRefresh') { $Svc.C[$b].IsEnabled = $false }
    $Svc.C.lblSvcSummary.Text = "${Action}: $($names -join ', ')..."
    Write-Log INFO ("Service {0} on {1}: {2}{3}" -f $Action.ToLower(), $Svc.Server.Name, ($names -join ', '), $(if ($Svc.Cred) { " (as $($Svc.Cred.UserName))" } else { '' }))
    Start-BackgroundWork $ServiceActionProbe @($Svc.Target, $Svc.Cred, $names, $Action) {
        param($Output, $Failure, $Context)
        if (-not $Svc.Window) { return }
        $Svc.Busy = $false
        $Svc.C.btnSvcRefresh.IsEnabled = $true
        $res = $null; foreach ($o in $Output) { $res = $o }
        $lines = @()
        if (-not $res -or -not $res.Ok) {
            $lines += "Failed: $(if ($res) { $res.Error } elseif ($Failure) { $Failure } else { 'no answer' })"
        } else {
            foreach ($item in $res.Items) {
                if ($item.Ok) { $lines += "$($item.Name): done, now $($item.Status)" }
                else          { $lines += "$($item.Name): FAILED - $($item.Error)" }
            }
        }
        foreach ($l in $lines) { Write-Log INFO "Service $($Context.ToLower()) on $($Svc.Server.Name): $l" }
        [System.Windows.MessageBox]::Show($Svc.Window, ($lines -join "`n"), "$Context service", 'OK', 'Information') | Out-Null
        & $Svc.Load
    } $Action
}

# The logs offered in the Event log window, and its time ranges (in hours).
$EventLogNames = @('System', 'Application', 'Security', 'Setup',
                   'Microsoft-Windows-TerminalServices-LocalSessionManager/Operational',
                   'Microsoft-Windows-TerminalServices-RemoteConnectionManager/Operational',
                   'Microsoft-Windows-GroupPolicy/Operational',
                   'Microsoft-Windows-WindowsUpdateClient/Operational',
                   'Microsoft-Windows-TaskScheduler/Operational')
$EventPeriods = [ordered]@{ 'Last hour' = 1; 'Last 24 hours' = 24; 'Last 7 days' = 168; 'Last 30 days' = 720 }

# -----------------------------------------------------------------------------------------
# Show-EventLogWindow / Start-EventLogLoad / Update-EventLogList / Export-EventLog
# "Event log" (TOOLS button and right-click, Windows servers): reads the server's event
# logs over PowerShell remoting, replacing the classic Event Viewer (which needs RPC
# firewall rules).
#   - Asks for an account once when the window opens (Get-ToolCredential); kept in memory
#     ($Evt.Cred) only while the window is open, never saved.
#   - Choose the log (System, Application, Security, Setup and common operational logs for
#     Remote Desktop, Group Policy, Windows Update and Task Scheduler), the levels, how far
#     back, event IDs (comma-separated) and the source (its exact name), then Load events.
#     Only matching events are sent back - newest first, at most "Max
#     events" (default 500, up to 10,000).
#   - The search box filters the loaded events (message, source, ID) 0.3 s after typing
#     stops; the full message of the selected event is shown under the list.
#   - Export CSV saves the events shown.
# The first load (System, last 24 hours, critical + errors + warnings) starts when the
# window opens. One Event log window at a time: opening it for another server replaces it.
# -----------------------------------------------------------------------------------------
function Show-EventLogWindow($Server = (Get-Selected)) {
    if (-not $Server -or -not $Server.IsRdp) { return }
    $target = Get-Target $Server
    if (-not $target) { Set-Status 'This server has no DNS name or IP address.'; return }
    if ($Evt.Window) { $Evt.Window.Close() }
    $login = Get-ToolCredential $Server "Account to read the event logs of $($Server.Name):"
    if ($login.Cancelled) { return }
    $w = New-Window $EventLogXaml
    $Evt.Window = $w.Window; $Evt.C = $w.Controls; $Evt.Server = $Server; $Evt.Target = $target
    $Evt.Cred = $login.Credential; $Evt.Rows = $null; $Evt.Shown = $null
    $Evt.Window.Owner = $window
    $Evt.Window.Title = "Event log - $($Server.Name)"
    $Evt.C.lblEvtTitle.Text = "Event log of $($Server.Name)"
    $Evt.C.cbEvtLog.ItemsSource = $EventLogNames; $Evt.C.cbEvtLog.SelectedIndex = 0
    $Evt.C.cbEvtPeriod.ItemsSource = @($EventPeriods.Keys); $Evt.C.cbEvtPeriod.SelectedIndex = 1
    $Evt.SearchTimer = New-Object System.Windows.Threading.DispatcherTimer
    $Evt.SearchTimer.Interval = [TimeSpan]::FromMilliseconds(300)
    $Evt.SearchTimer.add_Tick({ $Evt.SearchTimer.Stop(); try { Update-EventLogList } catch { Write-Log WARN "Event log filter: $(Format-ErrorDetail $_)" } })

    # Placeholder texts of the three text boxes.
    foreach ($pair in @(@('txtEvtIds', 'hintEvtIds'), @('txtEvtSource', 'hintEvtSource'), @('txtEvtSearch', 'hintEvtSearch'))) {
        $box = $Evt.C[$pair[0]]; $box.Tag = $pair[1]
        $box.add_TextChanged({ param($sender, $e) $Evt.C[$sender.Tag].Visibility = $(if ($sender.Text) { 'Collapsed' } else { 'Visible' }) })
    }
    $Evt.C.txtEvtSearch.add_TextChanged({ $Evt.SearchTimer.Stop(); $Evt.SearchTimer.Start() })
    $Evt.C.gridEvt.add_SelectionChanged({
        $row = $Evt.C.gridEvt.SelectedItem
        $Evt.C.txtEvtMessage.Text = $(if ($row) { "$($row.TimeText)   $($row.LevelName)   $($row.Source)   ID $($row.Id)`r`n`r`n$($row.Message)" } else { '' })
    })
    $Evt.C.btnEvtLoad.add_Click({ Invoke-Safely 'Load events' { Start-EventLogLoad } })
    $Evt.C.btnEvtExport.add_Click({ Invoke-Safely 'Export events' { Export-EventLog } })
    $Evt.C.btnEvtClose.add_Click({ $Evt.Window.Close() })
    $Evt.Window.add_Closed({ $Evt.SearchTimer.Stop(); $Evt.Cred = $null; $Evt.Rows = $null; $Evt.Shown = $null; $Evt.Window = $null })   # drop the credential
    $Evt.Window.add_ContentRendered({ Invoke-Safely 'Load events' { Start-EventLogLoad } })
    Write-Log INFO ("Event log window for {0} ({1}){2}" -f $Server.Name, $target, $(if ($Evt.Cred) { " as $($Evt.Cred.UserName)" } else { '' }))
    $Evt.Window.Show()
}
# (Start-EventLogLoad - see the comment block above Show-EventLogWindow.) Builds the
# filter from the controls and loads the events in the background.
function Start-EventLogLoad {
    $c = $Evt.C
    $levels = @()
    if ($c.chkEvtCritical.IsChecked) { $levels += 1 }
    if ($c.chkEvtError.IsChecked)    { $levels += 2 }
    if ($c.chkEvtWarning.IsChecked)  { $levels += 3 }
    if ($c.chkEvtInfo.IsChecked)     { $levels += 4; $levels += 0 }   # 0 = "LogAlways", shown as Information
    if ($levels.Count -eq 0) { $c.lblEvtSummary.Text = 'Tick at least one level.'; return }
    $max = 0
    if (-not [int]::TryParse($c.txtEvtMax.Text.Trim(), [ref]$max) -or $max -lt 1 -or $max -gt 10000) { $c.lblEvtSummary.Text = 'Max events must be a number from 1 to 10000.'; return }
    $hours = $EventPeriods[[string]$c.cbEvtPeriod.SelectedItem]
    $filter = @{ LogName = [string]$c.cbEvtLog.SelectedItem; Level = [int[]]$levels; StartTime = (Get-Date).AddHours(-$hours) }
    $idText = $c.txtEvtIds.Text.Trim()
    if ($idText) {
        $ids = @()
        foreach ($part in ($idText -split '[,; ]+')) { $n = 0; if ([int]::TryParse($part, [ref]$n)) { $ids += $n } else { $c.lblEvtSummary.Text = "'$part' is not an event ID."; return } }
        $filter.Id = [int[]]$ids
    }
    if ($c.txtEvtSource.Text.Trim()) { $filter.ProviderName = $c.txtEvtSource.Text.Trim() }
    $c.btnEvtLoad.IsEnabled = $false
    $Evt.LastMax = $max
    $c.lblEvtSummary.Text = "Reading $($filter.LogName) from $($Evt.Target)..."
    Write-Log INFO ("Event log read: {0} {1}, {2}, levels {3}{4}{5}" -f $Evt.Server.Name, $filter.LogName, $c.cbEvtPeriod.SelectedItem, ($levels -join ','),
        $(if ($filter.Id) { ", IDs $($filter.Id -join ',')" } else { '' }), $(if ($filter.ProviderName) { ", source $($filter.ProviderName)" } else { '' }))
    Start-BackgroundWork $EventLogProbe @($Evt.Target, $Evt.Cred, $filter, $max) {
        param($Output, $Failure, $Context)
        if (-not $Evt.Window) { return }
        $Evt.C.btnEvtLoad.IsEnabled = $true
        $res = $null; foreach ($o in $Output) { $res = $o }
        if (-not $res -or -not $res.Ok) {
            $err = $(if ($res) { $res.Error } elseif ($Failure) { $Failure } else { 'no answer' })
            $Evt.C.lblEvtSummary.Text = "Could not read the event log: $err"
            Write-Log WARN "Event log of $($Evt.Server.Name) could not be read: $err"
            return
        }
        $rows = New-Object System.Collections.Generic.List[object]
        foreach ($item in $res.Items) {
            $message = $(if ($item.Message) { [string]$item.Message } else { '(This event has no message text on the server.)' })
            $firstLine = ($message -split "`r?`n", 2)[0]
            $color = switch ([int]$item.Level) { 1 { $CertColors.Expired } 2 { $CertColors.Expired } 3 { $CertColors.Warn } default { $CertColors.Info } }
            $rows.Add([pscustomobject]@{
                Time = $item.Time; TimeText = $(if ($item.Time) { ([datetime]$item.Time).ToString('yyyy-MM-dd HH:mm:ss') } else { '' })
                Id = $item.Id; Level = [int]$item.Level; LevelName = $(if ($item.LevelName) { $item.LevelName } else { 'Information' })
                Source = $item.Source; Message = $message; FirstLine = $firstLine; Color = $color
                Search = ("$($item.Source) $($item.Id) $message").ToLowerInvariant()
            })
        }
        $Evt.Rows = $rows
        $Evt.LoadedText = "$($Context.LogName), $($Evt.C.cbEvtPeriod.SelectedItem.ToString().ToLower()), read at $((Get-Date).ToString('HH:mm:ss'))"
        Update-EventLogList
    } $filter
}
# (Update-EventLogList - see the comment block above Show-EventLogWindow.)
function Update-EventLogList {
    if (-not $Evt.Window -or -not $Evt.Rows) { return }
    $find = $Evt.C.txtEvtSearch.Text.Trim().ToLowerInvariant()
    $shown = New-Object System.Collections.Generic.List[object]
    $errors = 0; $warnings = 0
    foreach ($row in $Evt.Rows) {
        if ($find -and $row.Search.IndexOf($find, [StringComparison]::Ordinal) -lt 0) { continue }
        $shown.Add($row)
        if ($row.Level -le 2 -and $row.Level -ge 1) { $errors++ } elseif ($row.Level -eq 3) { $warnings++ }
    }
    $Evt.Shown = $shown
    $Evt.C.gridEvt.ItemsSource = $shown
    $more = $(if ($Evt.Rows.Count -ge $Evt.LastMax) { ' (the maximum - there may be more; narrow the filter or raise Max events)' } else { '' })
    $Evt.C.lblEvtSummary.Text = "$($shown.Count) of $($Evt.Rows.Count) event(s) shown$more - $errors critical/error, $warnings warning.  $($Evt.LoadedText)"
}
# (Export-EventLog - see the comment block above Show-EventLogWindow.)
function Export-EventLog {
    if (-not $Evt.Shown -or $Evt.Shown.Count -eq 0) { return }
    $dlg = New-Object Microsoft.Win32.SaveFileDialog
    $dlg.Filter   = 'CSV files (*.csv)|*.csv'
    $dlg.FileName = ("events_{0}_{1}.csv" -f ($Evt.Server.Name -replace '[^\w.-]', '_'), (Get-Date -Format 'yyyy-MM-dd'))
    if (-not $dlg.ShowDialog($Evt.Window)) { return }
    try {
        $Evt.Shown.ToArray() | Select-Object TimeText, LevelName, Source, Id, Message |
            Export-Csv -Path $dlg.FileName -NoTypeInformation -Encoding UTF8
        Write-Log INFO "Events of $($Evt.Server.Name) exported to $($dlg.FileName)"
        Set-Status "Events saved to $($dlg.FileName)"
    } catch {
        Write-Log ERROR "Event export failed: $(Format-ErrorDetail $_)"
        [System.Windows.MessageBox]::Show($Evt.Window, "Export failed:`n$($_.Exception.Message)", 'Event log', 'OK', 'Error') | Out-Null
    }
}

# -----------------------------------------------------------------------------------------
# Test-ServerPort  (right-click menu "Test a port..." and the TOOLS button "Test port...")
# Asks for a port number (default: the server's main port) and tests it right away with
# Test-TcpPort on the address Connect would use, with a 3 second timeout. The answer is
# shown in a message box and the log. Handy for checking a firewall rule or a service.
# -----------------------------------------------------------------------------------------
function Test-ServerPort($Server = (Get-Selected)) {
    if (-not $Server) { return }
    $target = Get-Target $Server
    if (-not $target) { Set-Status 'This server has no DNS name or IP address.'; return }
    Add-Type -AssemblyName Microsoft.VisualBasic
    $text = [Microsoft.VisualBasic.Interaction]::InputBox("Port to test on ${target}:", 'Test a port', [string](Get-Port $Server))
    if (-not $text) { return }   # cancelled
    $port = 0
    if (-not [int]::TryParse($text.Trim(), [ref]$port) -or $port -lt 1 -or $port -gt 65535) {
        Set-Status "'$text' is not a port number (1-65535)."; return
    }
    $window.Cursor = [System.Windows.Input.Cursors]::Wait
    try { $open = Test-TcpPort $target $port 3000 } finally { $window.Cursor = $null }
    $result = $(if ($open) { "Port $port on $target is OPEN (something answered)." } else { "Port $port on $target did NOT answer within 3 seconds (closed, filtered or the server is down)." })
    Write-Log INFO "Port test: $result"
    Set-Status $result
    [System.Windows.MessageBox]::Show($window, $result, 'Test a port', 'OK', $(if ($open) { 'Information' } else { 'Warning' })) | Out-Null
}

# -----------------------------------------------------------------------------------------
# Open-WebPage
# Opens a server's web page in the default browser. Used by Connect (Web-only servers), the
# "Open web page" button, clicking the link in the panel, Ctrl+Enter and the right-click
# menu. With no argument it uses the selected server.
# Start-Process with an https:// address asks Windows to open it with whatever browser is
# set as default, the same as clicking a link in an email.
# The visit counts as a connection: the personal "Last connected" is updated (not the
# shared server list; skipped with -NoHistory, used by quick connect), and it is logged and
# added to the connection record.
# -----------------------------------------------------------------------------------------
function Open-WebPage {
    param($Server = (Get-Selected), [switch]$NoHistory)
    if (-not $Server) { return }
    $url = Get-WebUrl $Server
    if (-not $url) {
        Set-Status "$($Server.Name) has no web page set up. Use Edit to add one."
        return
    }
    Write-Log INFO "Open web page: $($Server.Name) -> $url"
    try {
        Start-Process -FilePath $url
    } catch {
        Write-Log ERROR "Could not open $url : $(Format-ErrorDetail $_)"
        [System.Windows.MessageBox]::Show("Could not open the web page:`n$url`n`n$($_.Exception.Message)",
            'RDP Launcher', 'OK', 'Error') | Out-Null
        return
    }
    if (-not $NoHistory) { Set-LastConnected $Server }
    Write-ConnectionRecord $Server 'WEB' $url
    Set-Status "Opened $url in your browser."
}

# -----------------------------------------------------------------------------------------
# Copy-ToClipboard
# Puts text on the Windows clipboard and confirms it in the status bar. Used by "Copy link"
# and the right-click menu's Copy entries. $What is a short description for the message,
# e.g. 'web link'. Nothing is copied (and the user is told) if the text is empty.
# -----------------------------------------------------------------------------------------
function Copy-ToClipboard([string]$Text, [string]$What) {
    if (-not $Text) { Set-Status "Nothing to copy: this server has no $What."; return }
    [System.Windows.Clipboard]::SetText($Text)
    Write-Log DEBUG "Copied $What to clipboard: $Text"
    Set-Status "Copied $What`: $Text"
}

# -----------------------------------------------------------------------------------------
# Update-ContextMenu
# Prepares the right-click menu for the selected server just before it opens:
#   - the first entry says what the main connection will do (Remote Desktop / PuTTY /
#     browser),
#   - "Open web page" is shown only for RDP/SSH servers that also have a web page (for
#     Web-only servers the first entry already does that),
#   - Copy entries are greyed out when there is nothing to copy,
#   - "Open files with WinSCP" appears only for Linux servers, and the Windows tools
#     (C$ share, Services, Event log, PowerShell, Server info, Shadow, Server certificates
#     - and the classic MMC tools when Settings allows them) only for Windows servers,
#   - the favorite entry says "Add to" or "Remove from" favorites,
#   - Edit and Remove are greyed out in read-only mode; with several servers selected, Edit
#     becomes "Edit N servers together..." (bulk edit).
# With several servers selected, "Connect" connects to all of them and the favorite entry
# and Remove act on all of them; the other entries act on the first one.
# -----------------------------------------------------------------------------------------
function Update-ContextMenu {
    $s = Get-Selected
    if (-not $s) { return }
    $count = @($ui.gridServers.SelectedItems).Count
    $ui.mnuConnect.Header = $(if ($count -gt 1) { "Connect to $count servers" } elseif ($s.IsWeb) { 'Open in browser' } elseif ($s.IsSsh) { 'Connect with PuTTY (SSH)' } else { 'Connect with Remote Desktop' })
    $ui.mnuWinScp.Visibility = $(if ($s.IsSsh) { 'Visible' } else { 'Collapsed' })
    $mgmtVis = $(if ($s.MgmtAddress) { 'Visible' } else { 'Collapsed' })
    $ui.mnuMgmtWeb.Visibility = $mgmtVis; $ui.mnuMgmtSsh.Visibility = $mgmtVis
    if ($s.MgmtAddress) { $ui.mnuMgmtWeb.Header = "Open $(Get-MgmtLabel $s) ($($s.MgmtAddress))"; $ui.mnuMgmtSsh.Header = "SSH to $(Get-MgmtLabel $s)" }
    $winVis = $(if ($s.IsRdp) { 'Visible' } else { 'Collapsed' })
    foreach ($name in 'sepWinTools', 'mnuShare', 'mnuServices', 'mnuEvents', 'mnuPsRemote', 'mnuServerInfo', 'mnuShadow', 'mnuServerCerts') { $ui[$name].Visibility = $winVis }
    $classicVis = $(if ($s.IsRdp -and $state.Settings.ShowClassicTools) { 'Visible' } else { 'Collapsed' })
    foreach ($name in 'mnuCompMgmt', 'mnuServicesClassic', 'mnuEventsClassic') { $ui[$name].Visibility = $classicVis }
    $picked = Get-SelectedServers   # (assigned first: piping the function directly would pass the whole list as one item)
    $ui.mnuFavorite.Header = $(if (@($picked | Where-Object { -not $_.IsFavorite }).Count) { 'Add to favorites' } else { 'Remove from favorites' })
    $ui.mnuEdit.IsEnabled   = (-not $state.ReadOnly) -and $count -ge 1
    $ui.mnuEdit.Header      = $(if ($count -gt 1) { "Edit $count servers together..." } else { 'Edit...' })
    $ui.mnuRemove.IsEnabled = -not $state.ReadOnly
    $ui.mnuOpenWeb.Visibility = $(if ($s.HasWeb -and -not $s.IsWeb) { 'Visible' } else { 'Collapsed' })
    $ui.mnuCopyUrl.IsEnabled  = [bool]$s.HasWeb
    $ui.mnuCopyDns.IsEnabled  = [bool]$s.DNS
    $ui.mnuCopyIp.IsEnabled   = [bool]$s.IP
}

# -----------------------------------------------------------------------------------------
# Add-Server
# Opens the dialog empty (or pre-filled from -Prefill, used by quick connect's "save this
# server?"); if the user saves, adds the new server to the LATEST server list on disk
# (Update-ServerFile), clears the search and all filters (so the new server is definitely
# visible) and selects the new row. The personal values (own username, key file, display) are saved
# in personal.json BEFORE the list is written, so the refreshed row already shows them.
# If the new server has certificates to check, they are checked straight away.
# -----------------------------------------------------------------------------------------
function Add-Server {
    param($Prefill)
    if (-not (Test-ListWritable)) { return }
    $r = Show-ServerDialog -Prefill $Prefill
    if (-not $r) { return }   # cancelled
    $new = New-ServerObject $r.Name $r.DNS $r.IP $r.Group $r.Notes '' $r.Admin $r.Type $r.Port `
                            $r.WebEnabled $r.WebScheme $r.WebPort $r.WebPath '' $r.Gateway $r.JumpHost $r.CertPorts `
                            $r.MgmtType $r.MgmtAddress $r.MgmtPort
    Set-PersonalData $new.Id $r.MyUsername $r.KeyFile $r.Display
    Clear-Filters
    [void](Update-ServerFile -Description "add '$($new.Name)'" -SelectId $new.Id -Change {
        param($list)
        $list.Add($new)
        'save'
    })
    $added = @($state.Servers | Where-Object { $_.Id -eq $new.Id })
    if ($added.Count -and (Get-CertTargets $added[0]).Count) { Start-CertCheck -Only $added }
    Write-Log INFO ("Added server: {0} (DNS {1}, IP {2}, group '{3}', type {4}, port '{5}', admin {6}, web {7})" -f $new.Name, $new.DNS, $new.IP, $new.Group, $new.Type, $new.Port, $new.Admin, $(if ($new.HasWeb) { Get-WebUrl $new } else { 'none' }))
    Set-Status "Added $($r.Name)."
}

# -----------------------------------------------------------------------------------------
# Edit-Server
# With several servers selected, Edit-ServersBulk is used instead (bulk edit).
# Opens the dialog pre-filled with the selected server. On save, the change is applied to
# the same server (found by its Id) in the LATEST list on disk (Update-ServerFile).
# Protection against overwriting someone else's work on a shared list:
#   - Before the dialog opens, a snapshot of the server's details is taken
#     (Get-ServerSnapshot). If the copy on disk no longer matches it when saving, someone
#     else changed this server in the meantime. The user is shown that and asked:
#       Yes = save my version anyway (overwrites their change to this server),
#       No  = keep their version (my edit is discarded; the list shows their version).
#   - If the server was removed by someone else meanwhile, the user is asked whether to
#     add it back with the edited details (Yes) or leave it removed (No).
# Changes to OTHER servers made by other people are always kept.
# Your own username and key file are saved to personal.json straight away (Set-PersonalData);
# they are yours alone, so even "keep their version" keeps them.
# The status dot is reset to "Not checked" because the address may have changed, and the
# server's certificates are checked again in the background (Start-CertCheck -Only).
# If the edited server no longer matches the current filters it drops out of the list, as
# you would expect from a filter.
# -----------------------------------------------------------------------------------------
function Edit-Server {
    # Several servers selected: edit them together.
    if (@($ui.gridServers.SelectedItems).Count -gt 1) { Edit-ServersBulk; return }
    $s = Get-Selected
    if (-not $s) { return }
    if (-not (Test-ListWritable)) { return }
    $id      = $s.Id
    $oldName = $s.Name
    $snap    = Get-ServerSnapshot $s          # what the server looked like when editing began
    $r = Show-ServerDialog -Server $s
    if (-not $r) { return }   # cancelled
    Set-ServerStatus $s 'Not checked'         # carried over to the fresh copy by Set-ServerList
    $s.MgmtStatus = ''                        # likewise for the management controller
    # Personal values (own username, key file) are only in personal.json on this PC, so they
    # never conflict with anyone else; save them first so the refreshed list shows them.
    Set-PersonalData $id $r.MyUsername $r.KeyFile $r.Display

    $force = $false                           # $true once the user has said "save mine anyway"
    while ($true) {
        $result = Update-ServerFile -Description "edit '$($r.Name)'" -SelectId $id -Change {
            param($list)
            $target = $list | Where-Object { $_.Id -eq $id } | Select-Object -First 1
            if (-not $target) {
                if (-not $force) { return 'missing' }
                $again = New-ServerObject $r.Name $r.DNS $r.IP $r.Group $r.Notes '' $r.Admin $r.Type $r.Port `
                                          $r.WebEnabled $r.WebScheme $r.WebPort $r.WebPath $id $r.Gateway $r.JumpHost $r.CertPorts `
                                          $r.MgmtType $r.MgmtAddress $r.MgmtPort
                $list.Add($again)
                return 'save'
            }
            if (-not $force -and (Get-ServerSnapshot $target) -ne $snap) { return 'conflict' }
            Set-ServerFields $target $r
            return 'save'
        }

        if ($result -eq 'save') { break }

        if ($result -eq 'conflict') {
            $theirs = $state.Servers | Where-Object { $_.Id -eq $id } | Select-Object -First 1
            $answer = [System.Windows.MessageBox]::Show($window,
                "Someone else changed '$oldName' while you were editing it.`n`n" +
                "Their version now:  $($theirs.Name)  ($(@($theirs.DNS, $theirs.IP) -join ', '))`n" +
                "Your version:       $($r.Name)  ($(@($r.DNS, $r.IP) -join ', '))`n`n" +
                "Yes = save your version anyway (replaces their change to this server)`nNo = keep their version (your edit is discarded)",
                'Server changed by someone else', 'YesNo', 'Warning', 'No')
            Write-Log WARN "Edit conflict on '$oldName' (Id $id); user chose $(if ($answer -eq 'Yes') { 'to save their own version' } else { 'to keep the other version' })"
            if ($answer -ne 'Yes') { Set-Status "Kept the other person's version of '$($theirs.Name)'."; return }
            $force = $true
            continue
        }

        if ($result -eq 'missing') {
            $answer = [System.Windows.MessageBox]::Show($window,
                "'$oldName' was removed from the server list by someone else while you were editing it.`n`nYes = add it back with your changes`nNo = leave it removed",
                'Server removed by someone else', 'YesNo', 'Warning', 'No')
            Write-Log WARN "Edit of '$oldName' (Id $id): server was removed by someone else; user chose $(if ($answer -eq 'Yes') { 'to add it back' } else { 'to leave it removed' })"
            if ($answer -ne 'Yes') { Set-Status "'$oldName' had been removed by someone else; it was left removed."; return }
            $force = $true
            continue
        }
        return   # any other status: nothing to do
    }

    $s = $state.Servers | Where-Object { $_.Id -eq $id } | Select-Object -First 1
    if ($s) { Start-CertCheck -Only @($s) }   # its certificate ports or address may have changed
    Write-Log INFO ("Edited server: {0}{1} (DNS {2}, IP {3}, group '{4}', type {5}, port '{6}', admin {7}, web {8})" -f $s.Name, $(if ($oldName -ne $s.Name) { " (was '$oldName')" } else { '' }), $s.DNS, $s.IP, $s.Group, $s.Type, $s.Port, $s.Admin, $(if ($s.HasWeb) { Get-WebUrl $s } else { 'none' }))
    Set-Status "Saved changes to $($r.Name)."
}


# -----------------------------------------------------------------------------------------
# Edit-ServersBulk  (Edit / F2 / right-click Edit with several servers selected)
# Changes the same fields on several servers at once. The window ($BulkXaml) lists the
# fields; only the ticked ones are changed:
#   shared (servers.json): Group, Type, Port, Admin session, RD Gateway, Jump host,
#                          Certificate ports, Notes (added to the end, or replacing them)
#   personal (personal.json, this PC only): Favorite, Your username, Display (Windows
#                          servers only)
# The values are checked like in the Add/Edit dialog (port number, jump host form, port
# list). Then ONE safe save (Update-ServerFile) applies the shared changes to the selected
# servers in the latest copy of the list (Set-BulkFields), so other people's changes - to
# other servers, or to fields not ticked here - are kept. Type-specific options follow the
# same rules as single edits: admin session and RD Gateway only on Windows servers, jump
# host only on Linux servers (servers of other types are left alone for those fields).
# Changing the Type also clears options that no longer apply, like a single edit does.
# Afterwards certificates are re-checked if the certificate ports changed, and everything
# is logged.
# -----------------------------------------------------------------------------------------
function Edit-ServersBulk {
    $chosen = Get-SelectedServers
    if ($chosen.Count -lt 2) { return }
    if (-not (Test-ListWritable)) { return }
    $w = New-Window $BulkXaml
    $Bulk.Window = $w.Window; $Bulk.C = $w.Controls; $Bulk.Changes = $null
    $Bulk.Window.Owner = $window
    $Bulk.C.lblBulkTitle.Text = "Edit $($chosen.Count) servers"
    $Bulk.C.cbBType.ItemsSource  = @('Windows (RDP)', 'Linux (SSH)', 'Web only'); $Bulk.C.cbBType.SelectedIndex = 0
    $Bulk.C.cbBAdmin.ItemsSource = @('On - connect as an admin session', 'Off'); $Bulk.C.cbBAdmin.SelectedIndex = 0
    $Bulk.C.cbBFav.ItemsSource   = @('Add to favorites', 'Remove from favorites'); $Bulk.C.cbBFav.SelectedIndex = 0
    $Bulk.C.cbBDisplay.ItemsSource = @('Use the side panel setting', 'Full screen', 'Full screen on all monitors', 'Window'); $Bulk.C.cbBDisplay.SelectedIndex = 0

    $Bulk.C.btnBulkSave.add_Click({ Invoke-Safely 'Bulk edit' {
        $c = $Bulk.C
        $v = @{}; $err = ''
        if ($c.chkBGroup.IsChecked)   { $v.Group = $c.txtBGroup.Text.Trim() }
        if ($c.chkBType.IsChecked)    { $v.Type = @('RDP', 'SSH', 'WEB')[$c.cbBType.SelectedIndex] }
        if ($c.chkBPort.IsChecked) {
            $port = $c.txtBPort.Text.Trim(); $n = 0
            if ($port -and (-not [int]::TryParse($port, [ref]$n) -or $n -lt 1 -or $n -gt 65535)) { $err = 'Port must be a number from 1 to 65535, or blank for the default.' }
            $v.Port = $port
        }
        if ($c.chkBAdmin.IsChecked)   { $v.Admin = ($c.cbBAdmin.SelectedIndex -eq 0) }
        if ($c.chkBGateway.IsChecked) { $v.Gateway = $c.txtBGateway.Text.Trim() }
        if ($c.chkBJump.IsChecked) {
            $jump = $c.txtBJump.Text.Trim()
            if ($jump -and $jump -notmatch '^([^@\s]+@)?[^@\s:]+(:\d{1,5})?$') { $err = "The jump host '$jump' is not in the form [user@]host[:port]." }
            $v.JumpHost = $jump
        }
        if ($c.chkBCert.IsChecked) {
            $ports = $c.txtBCert.Text.Trim()
            if ($ports -and -not (Test-PortList $ports)) { $err = 'Certificate ports must be port numbers separated by commas, e.g. 636, 8443.' }
            $v.CertPorts = (ConvertTo-PortList $ports) -join ', '
        }
        if ($c.chkBNotes.IsChecked)   { $v.Notes = $c.txtBNotes.Text.Trim(); $v.NotesMode = $(if ($c.rbBNotesReplace.IsChecked) { 'Replace' } else { 'Add' }) }
        $personal = @{}
        if ($c.chkBFav.IsChecked)     { $personal.Favorite = ($c.cbBFav.SelectedIndex -eq 0) }
        if ($c.chkBUser.IsChecked)    { $personal.Username = $c.txtBUser.Text.Trim() }
        if ($c.chkBDisplay.IsChecked) {
            if ($c.cbBDisplay.SelectedIndex -eq 3 -and -not ((Test-WindowSize $c.txtBDispW.Text 640) -and (Test-WindowSize $c.txtBDispH.Text 480))) {
                $err = 'The window size must be at least 640 x 480 (and at most 8192).'
            }
            $personal.Display = @('', 'Full', 'Multi', "Window:$($c.txtBDispW.Text.Trim())x$($c.txtBDispH.Text.Trim())")[$c.cbBDisplay.SelectedIndex]
        }
        if (-not $err -and $v.Count -eq 0 -and $personal.Count -eq 0) { $err = 'Tick at least one thing to change.' }
        if ($err) { $c.lblBulkError.Text = $err; $c.lblBulkError.Visibility = 'Visible'; return }
        $Bulk.Changes = @{ Shared = $v; Personal = $personal }
        $Bulk.Window.DialogResult = $true
    } })
    if (-not $Bulk.Window.ShowDialog()) { return }

    $v = $Bulk.Changes.Shared; $personal = $Bulk.Changes.Personal
    $ids = @($chosen | ForEach-Object { $_.Id })

    # Personal changes first (personal.json), so the refreshed list below already shows them.
    if ($personal.Count) {
        foreach ($id in $ids) {
            if ($personal.ContainsKey('Favorite')) {
                if ($personal.Favorite) { $state.Personal.Favorites[$id] = $true } else { $state.Personal.Favorites.Remove($id) }
            }
            if ($personal.ContainsKey('Username')) {
                if ($personal.Username) { $state.Personal.Usernames[$id] = $personal.Username } else { $state.Personal.Usernames.Remove($id) }
            }
            if ($personal.ContainsKey('Display')) {
                # Display only applies to Windows servers.
                $srv = @($chosen | Where-Object { $_.Id -eq $id })[0]
                if ($srv -and $srv.IsRdp -and $personal.Display) { $state.Personal.Displays[$id] = $personal.Display }
                elseif ($srv -and $srv.IsRdp) { $state.Personal.Displays.Remove($id) }
            }
        }
        Save-PersonalData
    }

    if ($v.Count) {
        [void](Update-ServerFile -Description "bulk edit of $($ids.Count) servers" -Change {
            param($list)
            $count = 0
            foreach ($target in $list) {
                if ($ids -contains $target.Id) { Set-BulkFields $target $v; $count = $count + 1 }
            }
            if ($count) { 'save' } else { 'none' }
        })
    } else {
        foreach ($srv in $state.Servers) { Merge-PersonalData $srv }
        Update-Grid
    }
    if ($v.ContainsKey('CertPorts') -or $v.ContainsKey('Type')) {
        Start-CertCheck -Only @($state.Servers | Where-Object { $ids -contains $_.Id })
    }
    $what = @($v.Keys | Where-Object { $_ -ne 'NotesMode' }) + @($personal.Keys)
    Write-Log INFO ("Bulk edit of {0} servers ({1}): changed {2}" -f $ids.Count, (($chosen | ForEach-Object { $_.Name }) -join ', '), ($what -join ', '))
    Set-Status "Changed $($what -join ', ') on $($ids.Count) servers."
}

# -----------------------------------------------------------------------------------------
# Set-BulkFields
# Applies the bulk edit's shared changes ($Values, only the ticked fields) to one server,
# following the same rules as New-ServerObject / Set-ServerFields:
#   Type first: a server that stops being Windows loses its admin flag and RD Gateway, one
#     that stops being Linux loses its jump host, and a Web-only server always has a web
#     page.
#   Admin and Gateway only change Windows servers; JumpHost only Linux servers.
#   Notes are either replaced, or the new text is added on a new line after the old notes.
# Then the display properties are recalculated (Update-ServerDerived).
# -----------------------------------------------------------------------------------------
function Set-BulkFields($Server, $Values) {
    if ($Values.ContainsKey('Type')) {
        $Server.Type = $Values.Type
        if ($Server.Type -ne 'RDP') { $Server.Admin = $false; $Server.Gateway = '' }
        if ($Server.Type -ne 'SSH') { $Server.JumpHost = '' }
        if ($Server.Type -eq 'WEB') { $Server.WebEnabled = $true }
    }
    if ($Values.ContainsKey('Group'))     { $Server.Group = $Values.Group }
    if ($Values.ContainsKey('Port'))      { $Server.Port = $Values.Port }
    if ($Values.ContainsKey('Admin')     -and $Server.Type -eq 'RDP') { $Server.Admin = [bool]$Values.Admin }
    if ($Values.ContainsKey('Gateway')   -and $Server.Type -eq 'RDP') { $Server.Gateway = $Values.Gateway }
    if ($Values.ContainsKey('JumpHost')  -and $Server.Type -eq 'SSH') { $Server.JumpHost = $Values.JumpHost }
    if ($Values.ContainsKey('CertPorts')) { $Server.CertPorts = $Values.CertPorts }
    if ($Values.ContainsKey('Notes')) {
        if ($Values.NotesMode -eq 'Replace' -or -not ([string]$Server.Notes).Trim()) { $Server.Notes = $Values.Notes }
        elseif ($Values.Notes) { $Server.Notes = ([string]$Server.Notes).TrimEnd() + "`r`n" + $Values.Notes }
    }
    Update-ServerDerived $Server
}

# -----------------------------------------------------------------------------------------
# Remove-Server
# Asks for confirmation, then removes the selected server(s) (by Id) from the LATEST list
# on disk (Update-ServerFile), all in one save. Several servers can be selected with
# Ctrl+click / Shift+click. If someone else already removed them, nothing is saved and the
# status bar says so. Other people's changes to other servers are kept.
# Your own favorite / username / key file entries for the removed servers are deleted
# from personal.json too.
# -----------------------------------------------------------------------------------------
function Remove-Server {
    $chosen = Get-SelectedServers
    if ($chosen.Count -eq 0) { return }
    if (-not (Test-ListWritable)) { return }
    $names = @($chosen | ForEach-Object { $_.Name })
    $question = $(if ($chosen.Count -eq 1) { "Remove '$($names[0])' from the list?" }
                  else { "Remove these $($chosen.Count) servers from the list?`n`n" + (($names | Select-Object -First 15) -join "`n") + $(if ($names.Count -gt 15) { "`n... and $($names.Count - 15) more" } else { '' }) })
    $answer = [System.Windows.MessageBox]::Show($window, $question, 'Remove server', 'YesNo', 'Question', 'No')
    if ($answer -ne 'Yes') { return }
    $ids = @($chosen | ForEach-Object { $_.Id })
    $result = Update-ServerFile -Description "remove $($chosen.Count) server(s)" -Change {
        param($list)
        $targets = @($list | Where-Object { $ids -contains $_.Id })
        if ($targets.Count -eq 0) { return 'none' }      # already removed by someone else
        foreach ($t in $targets) { [void]$list.Remove($t) }
        'save'
    }
    foreach ($id in $ids) {
        $state.Personal.Favorites.Remove($id); $state.Personal.Usernames.Remove($id); $state.Personal.KeyFiles.Remove($id)
    }
    Save-PersonalData
    if ($result -eq 'save') {
        foreach ($srv in $chosen) { Write-Log INFO "Removed server: $($srv.Name) (DNS $($srv.DNS), IP $($srv.IP))" }
        Set-Status $(if ($chosen.Count -eq 1) { "Removed $($names[0])." } else { "Removed $($chosen.Count) servers." })
    } else {
        Write-Log INFO "Remove $($names -join ', '): already removed by someone else"
        Set-Status 'Those servers had already been removed by someone else.'
    }
}

# -----------------------------------------------------------------------------------------
# Start-StatusCheck / Step-StatusCheck / Complete-StatusCheck
# Tests whether each server answers on its main connection port (3389 for RDP, 22 for
# SSH, 443/80 for Web only, or the server's custom port; see Get-Port) and colours the
# status dots. It runs in the BACKGROUND: the window stays fully usable while it runs.
#   Start-StatusCheck            "Check status" button / F5: the servers currently shown
#                                (so it respects the search box and filters). Their dots
#                                turn amber first and the status bar shows progress.
#   Start-StatusCheck -Automatic every few minutes (Settings: "Check server status
#                                automatically every ... minutes"; 0 = off) and once at start-up: ALL
#                                servers, quietly - dots keep their colour until the new
#                                result is in, and only changes (a server going offline or
#                                coming back) are written to the log.
# How: up to 32 connection attempts are started at once with TcpClient.BeginConnect, which
# does not wait. A timer ($checkTimer, every 200 ms) calls Step-StatusCheck, which looks at
# which attempts have finished, gives up on any that took longer than 1.5 seconds, tries a
# server's other address (DNS name or IP) if the first one failed, and starts the next
# attempts. When all are done, Complete-StatusCheck writes the summary and the "Last
# checked" time in the status bar.
# Servers with a management controller (iDRAC, iLO...) get a second attempt on the
# controller's web port; its result only colours the MGMT column (Set-MgmtStatus) and is
# not counted in "x of y reachable".
# Results are stored by server Id, so a list refresh in the middle of a check (someone else
# changed the list) does not lose them. Only one check runs at a time; pressing Check
# status during an automatic check simply lets that one finish.
# -----------------------------------------------------------------------------------------
function Start-StatusCheck([switch]$Automatic) {
    if ($state.Check) {
        if (-not $Automatic) { Set-Status 'A status check is already running.' }
        return
    }
    # .ToArray() is used for the List objects in this script (not @(...)): see the 2.0.2
    # note in the version history.
    if ($Automatic) { $items = $state.Servers.ToArray() }
    else            { $items = @($ui.gridServers.ItemsSource) }
    if ($items.Count -eq 0) { return }

    $queue = New-Object System.Collections.Generic.Queue[object]
    $before = @{}
    foreach ($srv in $items) {
        $port  = Get-Port $srv
        $first = Get-Target $srv
        $alt   = $(if ($first -eq $srv.IP) { $srv.DNS } else { $srv.IP })
        $addresses = @(@($first, $alt) | Where-Object { ([string]$_).Trim() } | ForEach-Object { ([string]$_).Trim() } | Select-Object -Unique)
        $queue.Enqueue(@{ Kind = 'Main'; Id = $srv.Id; Name = $srv.Name; Port = $port; Addresses = $addresses
                          AddrIndex = 0; Client = $null; Async = $null; Started = $null; Detail = '' })
        $before[$srv.Id] = $srv.Status
        if (-not $Automatic) { Set-ServerStatus $srv 'Checking...' }
        # The management controller (iDRAC, iLO...) is checked too, on its web port; its
        # result goes to the MGMT column only and does not count in the totals.
        if ($srv.MgmtAddress) {
            $queue.Enqueue(@{ Kind = 'Mgmt'; Id = $srv.Id; Name = "$($srv.Name) ($(Get-MgmtLabel $srv))"; Port = (Get-MgmtPort $srv)
                              Addresses = @($srv.MgmtAddress); AddrIndex = 0; Client = $null; Async = $null; Started = $null; Detail = '' })
            if (-not $Automatic) { Set-MgmtStatus $srv 'Checking...' }
        }
    }
    # The check and each attempt are plain hashtables, like $state.
    $running = New-Object System.Collections.Generic.List[object]
    $offline = New-Object System.Collections.Generic.List[string]
    $mgmtOffline = New-Object System.Collections.Generic.List[string]
    $state.Check = @{
        Automatic = [bool]$Automatic; Queue = $queue; Running = $running
        Total = $items.Count; Done = 0; Online = 0; Offline = $offline; Before = $before; Results = @{}
        MgmtOffline = $mgmtOffline
    }
    if (-not $Automatic) {
        $ui.btnCheck.IsEnabled = $false
        $ui.gridServers.Items.Refresh()
        Write-Log INFO "Status check started for $($items.Count) server(s)"
    } else {
        Write-Log DEBUG "Automatic status check started for $($items.Count) server(s)"
    }
    # If the first step fails, put everything back so the next check can start (otherwise
    # every later check would say "already running"); the error then goes to Invoke-Safely.
    try {
        Step-StatusCheck
    } catch {
        $state.Check = $null
        $ui.btnCheck.IsEnabled = $true
        throw
    }
    if ($state.Check) { $checkTimer.Start() }
}
# (Step-StatusCheck - see the comment block above Start-StatusCheck.)
function Step-StatusCheck {
    $chk = $state.Check
    if (-not $chk) { $checkTimer.Stop(); return }
    $changed = $false

    # 1. Look at the attempts in progress.
    foreach ($job in $chk.Running.ToArray()) {   # a copy, because finished attempts are removed
        $finished = $false; $ok = $false
        if ($job.Async -and $job.Async.IsCompleted) {
            try { $job.Client.EndConnect($job.Async); $ok = $true } catch { $ok = $false }
            $finished = $true
        } elseif (-not $job.Async -or ((Get-Date) - $job.Started).TotalMilliseconds -gt 1500) {
            $finished = $true   # timed out (or could not even start, e.g. a bad name)
        }
        if (-not $finished) { continue }
        try { $job.Client.Close() } catch { }
        $addr = $job.Addresses[$job.AddrIndex]
        $job.Detail = $job.Detail + "${addr}:$($job.Port) " + $(if ($ok) { 'open' } else { 'no answer' }) + '; '

        [void]$chk.Running.Remove($job)
        if (-not $ok -and ($job.AddrIndex + 1) -lt $job.Addresses.Count) {
            # Try the server's other address before calling it offline.
            $job.AddrIndex = $job.AddrIndex + 1
            $chk.Queue.Enqueue($job)
            continue
        }
        $status = $(if ($ok) { 'Online' } else { 'Offline' })
        if ($job.Kind -eq 'Mgmt') {
            # Management controller: only its MGMT column changes.
            $current = @($state.Servers | Where-Object { $_.Id -eq $job.Id }) | Select-Object -First 1
            if ($current) { Set-MgmtStatus $current $status }
            if (-not $ok) { $chk.MgmtOffline.Add([string]$job.Name) }
            Write-Log DEBUG "Status $($job.Name): $status ($($job.Detail.TrimEnd(' ', ';')))"
            $changed = $true
            continue
        }
        $chk.Done = $chk.Done + 1
        if ($ok)      { $chk.Online = $chk.Online + 1 }
        if (-not $ok) { $chk.Offline.Add([string]$job.Name) }
        $chk.Results[$job.Id] = $status
        $current = @($state.Servers | Where-Object { $_.Id -eq $job.Id }) | Select-Object -First 1
        if ($current) { Set-ServerStatus $current $status }
        Write-Log DEBUG "Status $($job.Name): $status ($($job.Detail.TrimEnd(' ', ';')))"
        $changed = $true
    }

    # 2. Start more attempts, up to 32 at a time.
    while ($chk.Running.Count -lt 32 -and $chk.Queue.Count -gt 0) {
        $job = $chk.Queue.Dequeue()
        if ($job.Addresses.Count -eq 0) {
            # No address at all: offline straight away.
            $chk.Done = $chk.Done + 1; $chk.Offline.Add([string]$job.Name); $chk.Results[$job.Id] = 'Offline'
            $current = @($state.Servers | Where-Object { $_.Id -eq $job.Id }) | Select-Object -First 1
            if ($current) { Set-ServerStatus $current 'Offline' }
            $changed = $true
            continue
        }
        $job.Client  = New-Object System.Net.Sockets.TcpClient
        $job.Started = Get-Date
        try { $job.Async = $job.Client.BeginConnect($job.Addresses[$job.AddrIndex], [int]$job.Port, $null, $null) }
        catch { $job.Async = $null }
        $chk.Running.Add($job)
    }

    if ($changed) {
        $ui.gridServers.Items.Refresh()
        if (-not $chk.Automatic) { Set-Status "Checking status... $($chk.Done) of $($chk.Total) done." }
    }
    if ($chk.Running.Count -eq 0 -and $chk.Queue.Count -eq 0) { Complete-StatusCheck }
}
# (Complete-StatusCheck - see the comment block above Start-StatusCheck.)
function Complete-StatusCheck {
    $chk = $state.Check
    $checkTimer.Stop()
    $state.Check = $null
    $state.LastCheck = Get-Date
    $ui.btnCheck.IsEnabled = $true
    $summary = "$($chk.Online) of $($chk.Total) reachable"
    $state.LastCheckSummary = $summary
    Update-LastCheckText
    if ($chk.Automatic) {
        # Log only servers whose state changed since the previous check.
        foreach ($id in $chk.Results.Keys) {
            $was = $chk.Before[$id]; $now = $chk.Results[$id]
            if ($was -in @('Online', 'Offline') -and $was -ne $now) {
                $name = (@($state.Servers | Where-Object { $_.Id -eq $id }) | Select-Object -First 1).Name
                Write-Log INFO "Automatic status check: $name is now $($now.ToLower()) (was $($was.ToLower()))"
            }
        }
        Write-Log DEBUG "Automatic status check finished: $summary"
    } else {
        Write-Log INFO ("Status check finished: $summary." + $(if ($chk.Offline.Count) { " Offline: $($chk.Offline -join ', ')" } else { '' }) +
                        $(if ($chk.MgmtOffline.Count) { " Management controllers not reachable: $($chk.MgmtOffline -join ', ')" } else { '' }))
        Set-Status "Status check finished: $summary."
    }
}

# -----------------------------------------------------------------------------------------
# ConvertTo-CleanTranscript
# Makes a plain-text copy of a PuTTY session log:  <host>_<date>_SSH.log  ->  ..._SSH.txt
# PuTTY's "All session output" log also contains the terminal's control codes (colours,
# cursor moves, backspaces), which look like rubbish in Notepad. The copy has them removed:
#   - escape sequences (ESC [ ... colours/cursor, ESC ] ... window titles, other ESC codes),
#   - a character followed by a backspace (what was typed and then deleted),
#   - other control characters except tab and line breaks.
# The original .log is never changed. Done when PuTTY closes (Update-SshTranscripts) and at
# start-up for any log whose copy is missing or older than the log.
# Settings: "Also save a plain-text copy (.txt)" (on by default).
# -----------------------------------------------------------------------------------------
function ConvertTo-CleanTranscript([string]$LogPath) {
    if (-not (Test-Path -LiteralPath $LogPath)) { return }
    $txtPath = [System.IO.Path]::ChangeExtension($LogPath, '.txt')
    # Open with FileShare ReadWrite so a log that PuTTY still has open can be read.
    $stream = New-Object System.IO.FileStream($LogPath, 'Open', 'Read', 'ReadWrite')
    try {
        $reader = New-Object System.IO.StreamReader($stream, [System.Text.Encoding]::UTF8)
        $text = $reader.ReadToEnd()
        $reader.Close()
    } finally { $stream.Close() }

    $text = [regex]::Replace($text, '\x1b\][^\x07\x1b]*(\x07|\x1b\\)', '')    # ESC ] ... (window title)
    $text = [regex]::Replace($text, '\x1b\[[0-?]*[ -/]*[@-~]', '')           # ESC [ ... (colours, cursor)
    $text = [regex]::Replace($text, '\x1b[()][0-9A-Za-z]', '')               # character set choice
    $text = [regex]::Replace($text, '\x1b.', '')                             # any other ESC code
    do { $before = $text; $text = [regex]::Replace($text, '[^\n\x08]\x08', '') } while ($text -ne $before)
    $text = [regex]::Replace($text, '\r+\n', "`n")                           # CR LF -> LF
    $text = [regex]::Replace($text, '\r', '')                                # stray CRs
    $text = [regex]::Replace($text, '[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]', '')  # other control characters
    [System.IO.File]::WriteAllText($txtPath, ($text -replace "`n", "`r`n"), [System.Text.Encoding]::UTF8)
    Write-Log DEBUG "Plain-text SSH transcript written: $txtPath"
}

# -----------------------------------------------------------------------------------------
# Update-SshTranscripts
# Housekeeping for SSH session logs (transcripts):
#   - Plain-text copies: for each PuTTY window this app opened with a log
#     ($state.PuttySessions, see Connect-Ssh), once PuTTY has closed the .txt copy is made
#     (ConvertTo-CleanTranscript). Called by the 10-second timer and when the app closes.
#   - With -Startup: also deletes transcripts (.log and .txt) older than "Keep SSH
#     transcripts for ... days" (Settings; 0 = keep forever), and makes any missing or
#     out-of-date .txt copies (e.g. PuTTY was still open when the app closed last time).
# Only files named *_SSH.log / *_SSH.txt in the SSH log folder are touched.
# Problems are logged as warnings and never stop the app.
# -----------------------------------------------------------------------------------------
function Update-SshTranscripts([switch]$Startup) {
    foreach ($session in $state.PuttySessions.ToArray()) {   # a copy, because finished ones are removed
        $exited = $true
        try { $exited = $session.Process.HasExited } catch { }
        if (-not $exited) { continue }
        [void]$state.PuttySessions.Remove($session)
        try { ConvertTo-CleanTranscript $session.Log } catch { Write-Log WARN "Could not make the plain-text copy of $($session.Log): $(Format-ErrorDetail $_)" }
    }
    if (-not $Startup) { return }

    $folder = Get-SshLogFolder
    if (-not (Test-Path -LiteralPath $folder)) { return }
    $days = [int]$state.Settings.SshLogDays
    if ($days -gt 0) {
        $cutoff = (Get-Date).AddDays(-$days)
        $old = @(Get-ChildItem -LiteralPath $folder -File -ErrorAction SilentlyContinue |
                 Where-Object { $_.Name -match '_SSH\.(log|txt)$' -and $_.LastWriteTime -lt $cutoff })
        foreach ($f in $old) {
            try { Remove-Item -LiteralPath $f.FullName -Force -ErrorAction Stop } catch { Write-Log WARN "Could not delete old SSH transcript $($f.FullName): $($_.Exception.Message)" }
        }
        if ($old.Count) { Write-Log INFO "Deleted $($old.Count) SSH transcript file(s) older than $days days from $folder" }
    }
    if ($state.Settings.SshCleanCopy) {
        foreach ($log in @(Get-ChildItem -LiteralPath $folder -Filter '*_SSH.log' -File -ErrorAction SilentlyContinue)) {
            $txt = [System.IO.Path]::ChangeExtension($log.FullName, '.txt')
            if (-not (Test-Path -LiteralPath $txt) -or (Get-Item -LiteralPath $txt).LastWriteTime -lt $log.LastWriteTime) {
                try { ConvertTo-CleanTranscript $log.FullName } catch { Write-Log WARN "Could not make the plain-text copy of $($log.FullName): $(Format-ErrorDetail $_)" }
            }
        }
    }
}

# The shared pool of background runspaces (see Start-BackgroundWork); created on first use.
$JobPool = $null

# -----------------------------------------------------------------------------------------
# Start-BackgroundWork / Step-BackgroundWork
# Runs slow work (certificate checks, "Server info", listing sessions for Shadow) on
# background threads, so the window never freezes while waiting for a server.
#   Start-BackgroundWork $Work $Arguments $OnDone $Context
#     $Work       a script block that does the work. It runs in a separate PowerShell
#                 runspace, so it can NOT use this script's functions, variables or window;
#                 everything it needs is passed in $Arguments, and it returns plain data.
#     $OnDone     a script block run back on the window's thread when the work has finished:
#                 & $OnDone <output> <error text or ''> <Context>. Only this part may touch
#                 the window.
#     $Context    anything the caller wants handed to $OnDone (e.g. which server it was).
# The runspaces come from one shared pool of up to 16 ($JobPool), created on first use and
# closed when the app closes. $jobTimer (section 7) calls Step-BackgroundWork every 250 ms
# while work is running; it collects finished work and calls its $OnDone. A failure in
# $OnDone is logged and does not stop the others.
# -----------------------------------------------------------------------------------------
function Start-BackgroundWork([scriptblock]$Work, [object[]]$Arguments, [scriptblock]$OnDone, $Context) {
    if (-not $script:JobPool) {
        $script:JobPool = [runspacefactory]::CreateRunspacePool(1, 16)
        $script:JobPool.Open()
    }
    $ps = [powershell]::Create()
    $ps.RunspacePool = $script:JobPool
    # The work is passed as text, so it is not tied to this (the window's) runspace.
    [void]$ps.AddScript($Work.ToString())
    foreach ($arg in $Arguments) { [void]$ps.AddArgument($arg) }
    $state.Jobs.Add(@{ PS = $ps; Handle = $ps.BeginInvoke(); OnDone = $OnDone; Context = $Context })
    $jobTimer.Start()
}
# (Step-BackgroundWork - see the comment block above Start-BackgroundWork.)
function Step-BackgroundWork {
    foreach ($job in $state.Jobs.ToArray()) {
        if (-not $job.Handle.IsCompleted) { continue }
        [void]$state.Jobs.Remove($job)
        $output = $null; $failure = ''
        try { $output = $job.PS.EndInvoke($job.Handle) } catch { $failure = $_.Exception.Message }
        if (-not $failure -and $job.PS.Streams.Error.Count -gt 0) { $failure = [string]$job.PS.Streams.Error[0] }
        $job.PS.Dispose()
        try { & $job.OnDone $output $failure $job.Context }
        catch { Write-Log WARN "Background work finished but its result could not be used: $(Format-ErrorDetail $_)" }
    }
    if ($state.Jobs.Count -eq 0) { $jobTimer.Stop() }
}

# -----------------------------------------------------------------------------------------
# $CertProbe  (background work - see Start-BackgroundWork)
# Reads the TLS certificate on one address and port: connects (giving up after $TimeoutMs),
# starts a TLS handshake asking for $Sni, and returns the certificate's details. The
# certificate is accepted whatever its state (self-signed, wrong name, expired), because
# the point is to READ it, not to trust it; nothing is sent after the handshake.
# Returns one object: Port, Address, Ok, Error, NotAfter, NotBefore, Subject, Issuer,
# Thumbprint, Names (the alternative names it is valid for).
# SslProtocols None = let Windows choose the TLS version, as a browser would.
# -----------------------------------------------------------------------------------------
$CertProbe = {
    param([string]$Address, [int]$Port, [string]$Sni, [int]$TimeoutMs)
    $result = [pscustomobject]@{ Port = $Port; Address = $Address; Ok = $false; Error = ''; NotAfter = $null; NotBefore = $null
                                 Subject = ''; Issuer = ''; Thumbprint = ''; Names = '' }
    $client = New-Object System.Net.Sockets.TcpClient
    try {
        $wait = $client.BeginConnect($Address, $Port, $null, $null)
        if (-not $wait.AsyncWaitHandle.WaitOne($TimeoutMs)) { $result.Error = 'no answer on this port'; return $result }
        $client.EndConnect($wait)
        $stream = $client.GetStream()
        $stream.ReadTimeout = $TimeoutMs; $stream.WriteTimeout = $TimeoutMs
        $acceptAny = [System.Net.Security.RemoteCertificateValidationCallback] { param($s, $c, $ch, $e) $true }
        $ssl = New-Object System.Net.Security.SslStream($stream, $false, $acceptAny)
        try {
            $ssl.AuthenticateAsClient($Sni, $null, [System.Security.Authentication.SslProtocols]::None, $false)
            $cert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($ssl.RemoteCertificate)
            $result.NotAfter   = $cert.NotAfter
            $result.NotBefore  = $cert.NotBefore
            $result.Subject    = $cert.Subject
            $result.Issuer     = $cert.Issuer
            $result.Thumbprint = $cert.Thumbprint
            foreach ($ext in $cert.Extensions) {
                if ($ext.Oid.Value -eq '2.5.29.17') { $result.Names = $ext.Format($false) }   # Subject Alternative Name
            }
            $result.Ok = $true
        } finally { $ssl.Dispose() }
    } catch {
        $inner = $_.Exception
        while ($inner.InnerException) { $inner = $inner.InnerException }
        $result.Error = $inner.Message
    } finally { $client.Close() }
    return $result
}

# -----------------------------------------------------------------------------------------
# Start-CertCheck / Receive-CertResult / Complete-CertCheck
# Checks the TLS certificates of the servers (see Get-CertTargets for which ports) in the
# background and shows the result in the CERT column, the side panel and the Certificates
# report.
#   Start-CertCheck              all servers: "Check now" in the Certificates window.
#   Start-CertCheck -Automatic   all servers, quietly: at start-up and every "CertCheckHours"
#                                hours (Settings; 0 = only at start-up).
#   Start-CertCheck -Only $list  just these servers, quietly, keeping everyone else's
#                                results (used after a server is added or edited).
# Each port is one piece of background work ($CertProbe, 4 second time-out); up to 16 run
# at once. Receive-CertResult collects each answer; when the last one is in,
# Complete-CertCheck stores the results ($state.CertResults, by server Id - they survive
# list refreshes, see Set-ServerList), updates the display and logs a summary: every
# expired certificate and every one expiring within the warning days is logged as WARN.
# Only one check runs at a time.
# -----------------------------------------------------------------------------------------
function Start-CertCheck([switch]$Automatic, $Only) {
    if ($state.CertCheck) {
        if (-not $Automatic -and -not $Only) { Set-Status 'A certificate check is already running.' }
        return
    }
    $servers = $(if ($Only) { $Only } else { $state.Servers.ToArray() })
    $targets = @()
    foreach ($srv in $servers) { foreach ($t in (Get-CertTargets $srv)) { $targets += $t } }
    if ($targets.Count -eq 0) {
        if ($Only) {
            # Nothing to check any more (e.g. its certificate ports were removed): clear it.
            foreach ($srv in $Only) { $state.CertResults.Remove($srv.Id); Set-CertDisplay $srv $null }
            $ui.gridServers.Items.Refresh()
        } else {
            $state.CertResults = @{}
            foreach ($srv in $state.Servers) { Set-CertDisplay $srv $null }
            $state.LastCertCheck = Get-Date
            Update-LastCheckText
            if (-not $Automatic) { Set-Status 'No servers have a certificate to check (an https web page or certificate ports).' }
        }
        return
    }
    $state.CertCheck = @{ Automatic = [bool]$Automatic; Only = $(if ($Only) { @($Only | ForEach-Object { $_.Id }) } else { $null })
                          Pending = $targets.Count; Total = $targets.Count; Results = @{} }
    if (-not $Automatic -and -not $Only) { Set-Status "Checking $($targets.Count) certificate(s)..." }
    Write-Log DEBUG "Certificate check started: $($targets.Count) port(s)"
    foreach ($t in $targets) {
        Start-BackgroundWork $CertProbe @($t.Address, [int]$t.Port, $t.Sni, 4000) {
            param($Output, $Failure, $Context)
            Receive-CertResult $Output $Failure $Context
        } $t
    }
    Update-LastCheckText
}
# (Receive-CertResult - see the comment block above Start-CertCheck.)
function Receive-CertResult($Output, [string]$Failure, $Target) {
    $chk = $state.CertCheck
    if (-not $chk) { return }
    $res = $null
    foreach ($o in $Output) { $res = $o }
    if (-not $res) {
        $res = [pscustomobject]@{ Port = $Target.Port; Address = $Target.Address; Ok = $false; NotAfter = $null; NotBefore = $null
                                  Error = $(if ($Failure) { $Failure } else { 'no result' }); Subject = ''; Issuer = ''; Thumbprint = ''; Names = '' }
    }
    $res | Add-Member -NotePropertyName Label -NotePropertyValue $Target.Label -Force
    if (-not $chk.Results.ContainsKey($Target.Id)) { $chk.Results[$Target.Id] = New-Object System.Collections.Generic.List[object] }
    $chk.Results[$Target.Id].Add($res)
    $chk.Pending = $chk.Pending - 1
    if ($chk.Pending -le 0) { Complete-CertCheck }
}
# (Complete-CertCheck - see the comment block above Start-CertCheck.)
function Complete-CertCheck {
    $chk = $state.CertCheck
    $state.CertCheck = $null
    if ($chk.Only) {
        foreach ($id in $chk.Only) {
            if ($chk.Results.ContainsKey($id)) { $state.CertResults[$id] = $chk.Results[$id] } else { $state.CertResults.Remove($id) }
        }
    } else {
        $state.CertResults = $chk.Results
        $state.LastCertCheck = Get-Date
    }
    foreach ($srv in $state.Servers) {
        Set-CertDisplay $srv $(if ($state.CertResults.ContainsKey($srv.Id)) { $state.CertResults[$srv.Id] } else { $null })
    }
    $ui.gridServers.Items.Refresh()
    Update-Selection
    Update-LastCheckText

    # Summary for the log and status bar (whole checks only).
    if (-not $chk.Only) {
        $warn = [int]$state.Settings.CertWarnDays
        $expired = @(); $soon = @(); $failed = 0; $read = 0
        foreach ($srv in $state.Servers) {
            if (-not $state.CertResults.ContainsKey($srv.Id)) { continue }
            foreach ($res in $state.CertResults[$srv.Id]) {
                if (-not $res.Ok) { $failed = $failed + 1; continue }
                $read = $read + 1
                $days = [int][math]::Floor(($res.NotAfter - (Get-Date)).TotalDays)
                $label = "$($srv.Name):$($res.Port) ($($res.NotAfter.ToString('yyyy-MM-dd')))"
                if ($days -lt 0) { $expired += $label } elseif ($days -le $warn) { $soon += $label }
            }
        }
        $summary = "Certificates checked: $read read, $($expired.Count) expired, $($soon.Count) expiring within $warn days, $failed could not be read."
        Write-Log INFO $summary
        if ($expired.Count) { Write-Log WARN "EXPIRED certificates: $($expired -join ', ')" }
        if ($soon.Count)    { Write-Log WARN "Certificates expiring within $warn days: $($soon -join ', ')" }
        if (-not $chk.Automatic) { Set-Status $summary }
    }
    Request-CertReportRefresh
}

# -----------------------------------------------------------------------------------------
# Update-LastCheckText
# The text at the bottom right of the window: when the status dots and the certificates
# were last checked, e.g. "Status 10:42 - 38 of 40 reachable | Certificates 08:05".
# -----------------------------------------------------------------------------------------
function Update-LastCheckText {
    $parts = @()
    if ($state.LastCheck) { $parts += "Status $($state.LastCheck.ToString('HH:mm')) - $($state.LastCheckSummary)" }
    if ($state.CertCheck) { $parts += 'Certificates: checking...' }
    elseif ($state.LastCertCheck) { $parts += "Certificates $($state.LastCertCheck.ToString('HH:mm'))" }
    $ui.txtLastCheck.Text = $parts -join '  |  '
}

# -----------------------------------------------------------------------------------------
# $StoreProbe  (background work - see Start-BackgroundWork)
# Reads the certificates INSTALLED on a Windows server - including ones that are not on
# any port the network check can reach (Remote Desktop's own certificate, SQL Server,
# service and client-authentication certificates, unused ones) - from the computer's
# stores Personal (My), Remote Desktop and Web Hosting. It runs on the server through
# PowerShell remoting (Invoke-Command, needs WinRM), with $Credential when given, else
# with your Windows account. Only reads; the private keys are never touched (only
# whether one exists is reported).
# Returns Ok, Error and Items: Store, Subject, Issuer, NotAfter, Thumbprint,
# HasPrivateKey, Names (DNS names it is valid for), Template (the AD CS template, if
# any), FriendlyName.
# -----------------------------------------------------------------------------------------
$StoreProbe = {
    param([string]$Computer, $Credential)
    $read = {
        $items = @()
        foreach ($store in 'My', 'Remote Desktop', 'WebHosting') {
            $path = "Cert:\LocalMachine\$store"
            if (-not (Test-Path -LiteralPath $path)) { continue }
            foreach ($c in (Get-ChildItem -LiteralPath $path)) {
                $template = ''
                foreach ($ext in $c.Extensions) {
                    # 1.3.6.1.4.1.311.21.7 = template (version 2+), 1.3.6.1.4.1.311.20.2 = template name (version 1)
                    if ($ext.Oid.Value -eq '1.3.6.1.4.1.311.21.7' -or $ext.Oid.Value -eq '1.3.6.1.4.1.311.20.2') {
                        $text = $ext.Format($false)
                        # The text looks like "Template=Web Server(1.3.6...), Major ...": take the
                        # name up to the "(" (written as \x28 in the pattern).
                        $template = $(if ($text -match 'Template=([^,\x28]+)') { $Matches[1].Trim() } else { $text.Trim() })
                    }
                }
                $items += [pscustomobject]@{
                    Store = $store; Subject = $c.Subject; Issuer = $c.Issuer; NotAfter = $c.NotAfter
                    Thumbprint = $c.Thumbprint; HasPrivateKey = $c.HasPrivateKey; FriendlyName = $c.FriendlyName
                    Names = (@($c.DnsNameList | ForEach-Object { $_.Unicode }) -join ', '); Template = $template
                }
            }
        }
        $items
    }
    $remote = @{ ComputerName = $Computer; ScriptBlock = $read; ErrorAction = 'Stop' }
    if ($Credential) { $remote.Credential = $Credential }
    try {
        $found = @(Invoke-Command @remote)
        return [pscustomobject]@{ Ok = $true; Error = ''; Items = $found }
    } catch {
        return [pscustomobject]@{ Ok = $false; Error = $_.Exception.Message; Items = @() }
    }
}

# -----------------------------------------------------------------------------------------
# Read-ServerCertStores
# Reads the installed certificates ($StoreProbe) of the given Windows servers in the
# background: one server from the TOOLS button / right-click "Server certificates", or all
# Windows servers from "Read server stores..." in the Certificates window. Asks for an
# account ONCE for the whole run (Get-ToolCredential; kept in memory until the run ends,
# never saved). Results are kept for this session in $state.StoreCerts (by server Id)
# and shown in the Certificates window (Source "Server store").
# -----------------------------------------------------------------------------------------
function Read-ServerCertStores($Servers) {
    $list = @($Servers | Where-Object { $_.IsRdp -and (Get-Target $_) })
    if ($list.Count -eq 0) { Set-Status 'There are no Windows servers to read.'; return }
    if ($state.StoreScan) { Set-Status 'Server certificate stores are already being read.'; return }
    $what = $(if ($list.Count -eq 1) { $list[0].Name } else { "$($list.Count) Windows servers" })
    $login = Get-ToolCredential $(if ($list.Count -eq 1) { $list[0] } else { $null }) "Account to read the certificate stores of ${what}:"
    if ($login.Cancelled) { return }
    $state.StoreScan = @{ Pending = $list.Count; Total = $list.Count; Failed = 0 }
    Write-Log INFO ("Reading certificate stores of {0}{1}" -f $what, $(if ($login.Credential) { " as $($login.Credential.UserName)" } else { '' }))
    Set-Status "Reading the certificate stores of $what..."
    foreach ($srv in $list) {
        $state.StoreCerts[$srv.Id] = @{ When = Get-Date; Ok = $false; Loading = $true; Error = ''; Items = @() }
        Start-BackgroundWork $StoreProbe @((Get-Target $srv), $login.Credential) {
            param($Output, $Failure, $Context)
            $res = $null
            foreach ($o in $Output) { $res = $o }
            $ok = [bool]($res -and $res.Ok)
            $err = $(if ($res) { $res.Error } elseif ($Failure) { $Failure } else { 'no answer' })
            $state.StoreCerts[$Context.Id] = @{ When = Get-Date; Ok = $ok; Loading = $false; Error = $(if ($ok) { '' } else { $err }); Items = $(if ($ok) { @($res.Items) } else { @() }) }
            if (-not $ok) { $state.StoreScan.Failed = $state.StoreScan.Failed + 1; Write-Log WARN "Certificate store of $($Context.Name) could not be read: $err" }
            $state.StoreScan.Pending = $state.StoreScan.Pending - 1
            if ($state.StoreScan.Pending -le 0) {
                $summary = "Certificate stores read: $($state.StoreScan.Total - $state.StoreScan.Failed) of $($state.StoreScan.Total) server(s)."
                Write-Log INFO $summary
                Set-Status $summary
                $state.StoreScan = $null
            }
            Request-CertReportRefresh
        } $srv
    }
    $login = $null
}

# -----------------------------------------------------------------------------------------
# Find-CertificateAuthorities
# Finds the enterprise certificate authorities (AD CS) of this forest in Active Directory:
# every pKIEnrollmentService object under
#   CN=Enrollment Services,CN=Public Key Services,CN=Services,<configuration partition>.
# Returns Name (the CA's name), Host (its server) and Config ("host\name", the form
# certutil -config needs). Uses your Windows account (reading this is allowed for every
# domain user).
# -----------------------------------------------------------------------------------------
function Find-CertificateAuthorities {
    $rootDse = New-Object System.DirectoryServices.DirectoryEntry('LDAP://RootDSE')
    $configNc = [string]$rootDse.Properties['configurationNamingContext'].Value
    $base = New-Object System.DirectoryServices.DirectoryEntry("LDAP://CN=Enrollment Services,CN=Public Key Services,CN=Services,$configNc")
    $searcher = New-Object System.DirectoryServices.DirectorySearcher($base, '(objectClass=pKIEnrollmentService)')
    foreach ($prop in 'cn', 'dNSHostName') { [void]$searcher.PropertiesToLoad.Add($prop) }
    $cas = @()
    $results = $searcher.FindAll()
    try {
        foreach ($res in $results) {
            $name = [string]($res.Properties['cn'] | Select-Object -First 1)
            $caHost = [string]($res.Properties['dnshostname'] | Select-Object -First 1)
            if ($name -and $caHost) { $cas += [pscustomobject]@{ Name = $name; Host = $caHost; Config = "$caHost\$name" } }
        }
    } finally { $results.Dispose(); $searcher.Dispose() }
    return ,$cas
}

# -----------------------------------------------------------------------------------------
# $CaProbe  (background work - see Start-BackgroundWork)
# Lists the certificates a CA has ISSUED that are still valid, with Windows' own tool:
#   certutil -config "<host>\<CA name>" -view -restrict "Disposition=20,NotAfter>now"
#            -out "RequestID,RequesterName,CommonName,NotAfter,CertificateTemplate,SerialNumber" csv
# Disposition 20 = issued (revoked and failed requests are left out). The list is read
# here and only the certificates expiring within $Days days are returned, each marked
# Renewed when the CA has issued a LATER certificate with the same name and template (so
# it has most likely been replaced already).
# With $Credential, certutil runs ON the CA server through PowerShell remoting with that
# account; otherwise it runs here with your Windows account. Either way the account needs
# read access to the CA database (CA administrators and certificate managers have it).
# The dates are read where certutil ran, in that computer's date format.
# Returns Ok, Error, Total (valid issued certificates) and Rows.
# -----------------------------------------------------------------------------------------
$CaProbe = {
    param([string]$Config, [string]$CaHost, [int]$Days, $Credential)
    $work = {
        param([string]$Config, [int]$Days)
        $lines = & certutil.exe -config $Config -view -restrict 'Disposition=20,NotAfter>now' `
                     -out 'RequestID,RequesterName,CommonName,NotAfter,CertificateTemplate,SerialNumber' csv 2>&1 |
                 ForEach-Object { [string]$_ }
        if ($LASTEXITCODE -ne 0) { throw (($lines | Where-Object { $_ } | Select-Object -Last 3) -join ' ') }
        $valid = @()
        foreach ($row in (@($lines | Select-Object -Skip 1) | ConvertFrom-Csv -Header 'RequestID', 'Requester', 'CommonName', 'NotAfter', 'Template', 'Serial')) {
            if ($row.RequestID -notmatch '^\d+$') { continue }
            $when = [datetime]::MinValue
            if (-not [datetime]::TryParse($row.NotAfter, [ref]$when)) { continue }
            $valid += [pscustomobject]@{ RequestID = [int]$row.RequestID; Requester = $row.Requester; CommonName = $row.CommonName
                                         NotAfter = $when; Template = $row.Template; Serial = $row.Serial; Renewed = $false }
        }
        # Latest expiry per name + template, to spot certificates that were already renewed.
        $latest = @{}
        foreach ($v in $valid) {
            $key = "$($v.CommonName)|$($v.Template)"
            if (-not $latest.ContainsKey($key) -or $v.NotAfter -gt $latest[$key]) { $latest[$key] = $v.NotAfter }
        }
        $limit = (Get-Date).AddDays($Days)
        $rows = @()
        foreach ($v in $valid) {
            if ($v.NotAfter -gt $limit) { continue }
            $v.Renewed = ($latest["$($v.CommonName)|$($v.Template)"] -gt $v.NotAfter)
            $rows += $v
        }
        [pscustomobject]@{ Total = $valid.Count; Rows = $rows }
    }
    try {
        if ($Credential) {
            $answer = Invoke-Command -ComputerName $CaHost -Credential $Credential -ScriptBlock $work -ArgumentList $Config, $Days -ErrorAction Stop
        } else {
            $answer = & $work $Config $Days
        }
        return [pscustomobject]@{ Ok = $true; Error = ''; Total = $answer.Total; Rows = @($answer.Rows) }
    } catch {
        return [pscustomobject]@{ Ok = $false; Error = $_.Exception.Message; Total = 0; Rows = @() }
    }
}

# -----------------------------------------------------------------------------------------
# Read-CaCertificates  ("Read CA..." in the Certificates window)
# Finds the CAs (Find-CertificateAuthorities), asks for an account once (Get-ToolCredential;
# in memory until the run ends, never saved) and reads each CA in the background
# ($CaProbe): issued certificates expiring within "CA: show certificates expiring within
# ... days" (Settings, default 60). Results are kept for this session in $state.CaCerts
# and shown in the Certificates window (Source "CA"), where "Hide renewed" hides the ones
# that already have a newer certificate.
# -----------------------------------------------------------------------------------------
function Read-CaCertificates {
    if ($state.CaScan) { Set-Status 'The certificate authorities are already being read.'; return }
    try { $cas = Find-CertificateAuthorities }
    catch {
        Write-Log WARN "No certificate authority could be found in Active Directory: $(Format-ErrorDetail $_)"
        [System.Windows.MessageBox]::Show($Cert.Window, "No certificate authority could be found in Active Directory:`n$($_.Exception.Message)", 'Certificates', 'OK', 'Warning') | Out-Null
        return
    }
    if ($cas.Count -eq 0) {
        [System.Windows.MessageBox]::Show($Cert.Window, 'No enterprise certificate authority (AD CS) was found in Active Directory.', 'Certificates', 'OK', 'Information') | Out-Null
        return
    }
    $login = Get-ToolCredential $null "Account to read the certificate authority database ($(($cas | ForEach-Object { $_.Name }) -join ', ')):"
    if ($login.Cancelled) { return }
    $days = [int]$state.Settings.CaDays
    $state.CaCerts = @{ When = Get-Date; Rows = New-Object System.Collections.Generic.List[object]; Errors = @(); Loading = $true; Total = 0 }
    $state.CaScan = @{ Pending = $cas.Count }
    Write-Log INFO ("Reading certificate authorities {0} (expiring within {1} days){2}" -f (($cas | ForEach-Object { $_.Config }) -join ', '), $days,
                    $(if ($login.Credential) { " as $($login.Credential.UserName)" } else { '' }))
    Set-Status "Reading $($cas.Count) certificate authority(ies)..."
    foreach ($ca in $cas) {
        Start-BackgroundWork $CaProbe @($ca.Config, $ca.Host, $days, $login.Credential) {
            param($Output, $Failure, $Context)
            $res = $null
            foreach ($o in $Output) { $res = $o }
            if ($res -and $res.Ok) {
                foreach ($row in $res.Rows) { $row | Add-Member -NotePropertyName CA -NotePropertyValue $Context.Name -Force; $state.CaCerts.Rows.Add($row) }
                $state.CaCerts.Total = $state.CaCerts.Total + $res.Total
            } else {
                $err = $(if ($res) { $res.Error } elseif ($Failure) { $Failure } else { 'no answer' })
                $state.CaCerts.Errors += "$($Context.Name): $err"
                Write-Log WARN "Certificate authority $($Context.Config) could not be read: $err"
            }
            $state.CaScan.Pending = $state.CaScan.Pending - 1
            if ($state.CaScan.Pending -le 0) {
                $state.CaScan = $null
                $state.CaCerts.Loading = $false
                $summary = "CA: $($state.CaCerts.Rows.Count) issued certificate(s) expiring within $($state.Settings.CaDays) days (of $($state.CaCerts.Total) valid)."
                Write-Log INFO $summary
                Set-Status $summary
            }
            Request-CertReportRefresh
        } $ca
    }
    $login = $null
}

# -----------------------------------------------------------------------------------------
# $DnsProbe  (background work - see Start-BackgroundWork)
# Asks DNS (and only DNS: -DnsOnly, so the hosts file, NetBIOS and LLMNR are not used)
# about one server:
#   Forward  the addresses of its DNS name (A and AAAA records, CNAMEs followed)
#   Reverse  the name(s) of its saved IP address (PTR record)
# Returns Forward, ForwardError, Reverse, ReverseError. Nothing is changed in DNS.
# -----------------------------------------------------------------------------------------
$DnsProbe = {
    param([string]$Name, [string]$Ip)
    $out = [pscustomobject]@{ Forward = @(); ForwardError = ''; Reverse = @(); ReverseError = '' }
    if ($Name) {
        try {
            $out.Forward = @(Resolve-DnsName -Name $Name -Type A_AAAA -DnsOnly -QuickTimeout -ErrorAction Stop |
                             Where-Object { $_.IPAddress } | ForEach-Object { [string]$_.IPAddress })
        } catch { $out.ForwardError = $_.Exception.Message }
    }
    if ($Ip) {
        try {
            $out.Reverse = @(Resolve-DnsName -Name $Ip -Type PTR -DnsOnly -QuickTimeout -ErrorAction Stop |
                             Where-Object { $_.NameHost } | ForEach-Object { ([string]$_.NameHost).TrimEnd('.') })
        } catch { $out.ReverseError = $_.Exception.Message }
    }
    $out
}

# -----------------------------------------------------------------------------------------
# Get-DnsVerdict
# Compares what DNS said ($Result from $DnsProbe) with what the server list has saved, and
# returns: Result (text), Level (0 OK, 1 note, 2 warning, 3 problem), Color, FixIp (an
# address to save as the IP, or '') and FixDns (a name to save as the DNS name, or '').
#   Name not found in DNS                         problem
#   Saved IP is not one of the name's addresses   warning - fix: use the DNS address
#   No IP saved                                   note    - fix: fill in the DNS address
#   No reverse (PTR) record for the IP            note    (Resolve by IP will not work)
#   Reverse record points to a different name     warning
#   Only an IP saved, its reverse record found    note    - fix: fill in that DNS name
# Several findings are joined with "; " and the worst level decides the colour.
# Names are compared with Test-SameDnsName (short and full names count as the same).
# -----------------------------------------------------------------------------------------
function Get-DnsVerdict($Server, $Result) {
    $notes = @(); $level = 0; $fixIp = ''; $fixDns = ''
    $dns = ([string]$Server.DNS).Trim(); $ip = ([string]$Server.IP).Trim()
    if ($dns) {
        if ($Result.ForwardError -or $Result.Forward.Count -eq 0) {
            $notes += 'name not found in DNS'; $level = 3
        } elseif ($ip -and ($Result.Forward -notcontains $ip)) {
            $notes += "saved IP is not in DNS (DNS has $($Result.Forward -join ', '))"; $level = [math]::Max($level, 2)
            $fixIp = @($Result.Forward | Where-Object { $_ -match '^\d+\.\d+\.\d+\.\d+$' })[0]
            if (-not $fixIp) { $fixIp = $Result.Forward[0] }
        } elseif (-not $ip) {
            $notes += "no IP saved (DNS has $($Result.Forward -join ', '))"; $level = [math]::Max($level, 1)
            $fixIp = @($Result.Forward | Where-Object { $_ -match '^\d+\.\d+\.\d+\.\d+$' })[0]
            if (-not $fixIp) { $fixIp = $Result.Forward[0] }
        }
    }
    if ($ip) {
        if ($Result.ReverseError -or $Result.Reverse.Count -eq 0) {
            $notes += 'no reverse (PTR) record for the IP'; $level = [math]::Max($level, 1)
        } elseif ($dns -and -not @($Result.Reverse | Where-Object { Test-SameDnsName $_ $dns }).Count) {
            $notes += "reverse record points to $($Result.Reverse -join ', ')"; $level = [math]::Max($level, 2)
        } elseif (-not $dns) {
            $notes += "no DNS name saved (reverse record: $($Result.Reverse[0]))"; $level = [math]::Max($level, 1)
            $fixDns = $Result.Reverse[0]
        }
    }
    if (-not $notes) { $notes = @('OK') }
    $color = @($CertColors.Good, $CertColors.Error, $CertColors.Warn, $CertColors.Expired)[$level]
    return [pscustomobject]@{ Result = ($notes -join '; '); Level = $level; Color = $color; FixIp = [string]$fixIp; FixDns = [string]$fixDns }
}

# -----------------------------------------------------------------------------------------
# Show-DnsCheck / Start-DnsCheck / Update-DnsReport / Use-DnsFixes
# The DNS check window (header button "DNS check"). Start-DnsCheck asks DNS about every
# server in the list in the background ($DnsProbe, up to 16 at a time) and fills the
# window as answers arrive (Get-DnsVerdict). Columns: server, saved DNS name, saved IP,
# what DNS has for the name, the reverse (PTR) name of the IP, and the result.
#   "Only problems"           hides servers that are fine (on by default).
#   "Use DNS for selected"    for the selected rows that have a fix, saves the address DNS
#                             has as the server's IP (or the reverse name as its DNS name),
#                             in one safe save (Update-ServerFile), then checks again.
# Results are kept only while the window is open. Nothing in DNS is changed. Uses your
# Windows account (DNS lookups need no special rights).
# -----------------------------------------------------------------------------------------
function Show-DnsCheck {
    if ($Dns.Window -and $Dns.Window.IsVisible) { [void]$Dns.Window.Activate(); return }
    $w = New-Window $DnsXaml
    $Dns.Window = $w.Window; $Dns.C = $w.Controls; $Dns.Results = @{}; $Dns.Pending = 0
    $Dns.Window.Owner = $window
    $Dns.C.btnDnsCheck.add_Click({ Invoke-Safely 'DNS check' { Start-DnsCheck } })
    $Dns.C.btnDnsFix.add_Click({ Invoke-Safely 'Use DNS answers' { Use-DnsFixes } })
    $Dns.C.btnDnsClose.add_Click({ $Dns.Window.Close() })
    $Dns.C.chkDnsProblems.add_Click({ Invoke-Safely 'DNS filter' { Update-DnsReport } })
    $Dns.C.gridDns.add_SelectionChanged({ $Dns.C.btnDnsFix.IsEnabled = [bool](@($Dns.C.gridDns.SelectedItems | Where-Object { $_.FixIp -or $_.FixDns }).Count) })
    $Dns.Window.add_ContentRendered({ Invoke-Safely 'DNS check' { Start-DnsCheck } })
    $Dns.Window.Show()
}
# (Start-DnsCheck - see the comment block above Show-DnsCheck.)
function Start-DnsCheck {
    if ($Dns.Pending -gt 0) { return }
    $servers = @($state.Servers.ToArray() | Where-Object { $_.DNS -or $_.IP })
    $Dns.Results = @{}
    $Dns.Pending = $servers.Count
    $Dns.C.lblDnsSummary.Text = "Checking $($servers.Count) server(s)..."
    Write-Log INFO "DNS check started for $($servers.Count) server(s)"
    foreach ($srv in $servers) {
        Start-BackgroundWork $DnsProbe @(([string]$srv.DNS).Trim(), ([string]$srv.IP).Trim()) {
            param($Output, $Failure, $Context)
            if (-not $Dns.Window) { return }
            $res = $null
            foreach ($o in $Output) { $res = $o }
            if (-not $res) { $res = [pscustomobject]@{ Forward = @(); ForwardError = $Failure; Reverse = @(); ReverseError = $Failure } }
            $Dns.Results[$Context.Id] = $res
            $Dns.Pending = $Dns.Pending - 1
            if ($Dns.Pending -le 0) {
                $problems = @($state.Servers | Where-Object { $Dns.Results.ContainsKey($_.Id) -and (Get-DnsVerdict $_ $Dns.Results[$_.Id]).Level -ge 2 }).Count
                Write-Log INFO "DNS check finished: $problems server(s) with a warning or problem"
            }
            if ($Dns.Window.IsVisible) { Update-DnsReport }
        } $srv
    }
    if ($servers.Count -eq 0) { Update-DnsReport }
}
# (Update-DnsReport - see the comment block above Show-DnsCheck.)
function Update-DnsReport {
    $rows = @()
    foreach ($srv in $state.Servers) {
        if (-not $Dns.Results.ContainsKey($srv.Id)) { continue }
        $res = $Dns.Results[$srv.Id]
        $v = Get-DnsVerdict $srv $res
        $rows += [pscustomobject]@{
            Id = $srv.Id; Server = $srv.Name; DNS = $srv.DNS; IP = $srv.IP
            DnsSays = $(if ($res.Forward.Count) { $res.Forward -join ', ' } elseif ($srv.DNS) { '(not found)' } else { '' })
            Reverse = $(if ($res.Reverse.Count) { $res.Reverse -join ', ' } elseif ($srv.IP) { '(none)' } else { '' })
            Result = $v.Result; Level = $v.Level; Color = $v.Color; FixIp = $v.FixIp; FixDns = $v.FixDns
        }
    }
    $all = $rows.Count
    if ($Dns.C.chkDnsProblems.IsChecked) { $rows = @($rows | Where-Object { $_.Level -ge 1 }) }
    $Dns.C.gridDns.ItemsSource = @($rows | Sort-Object @{ Expression = 'Level'; Descending = $true }, Server)
    $counts = @(0, 0, 0, 0)
    foreach ($srv in $state.Servers) { if ($Dns.Results.ContainsKey($srv.Id)) { $lv = (Get-DnsVerdict $srv $Dns.Results[$srv.Id]).Level; $counts[$lv] = $counts[$lv] + 1 } }
    $Dns.C.lblDnsSummary.Text = ("{0} server(s) checked{1}: {2} OK, {3} notes, {4} warnings, {5} problems." -f $all,
        $(if ($Dns.Pending -gt 0) { " ($($Dns.Pending) still to go)" } else { '' }), $counts[0], $counts[1], $counts[2], $counts[3])
}
# (Use-DnsFixes - see the comment block above Show-DnsCheck.)
function Use-DnsFixes {
    if (-not (Test-ListWritable)) { return }
    $fixes = @($Dns.C.gridDns.SelectedItems | Where-Object { $_.FixIp -or $_.FixDns })
    if ($fixes.Count -eq 0) { return }
    $lines = ($fixes | Select-Object -First 15 | ForEach-Object {
        "  $($_.Server): " + $(if ($_.FixIp) { "IP $($_.IP) -> $($_.FixIp)" } else { "DNS name -> $($_.FixDns)" })
    }) -join "`n"
    $answer = [System.Windows.MessageBox]::Show($Dns.Window, "Save these changes to the server list?`n`n$lines", 'DNS check', 'YesNo', 'Question', 'No')
    if ($answer -ne 'Yes') { return }
    $byId = @{}
    foreach ($f in $fixes) { $byId[$f.Id] = $f }
    [void](Update-ServerFile -Description "DNS fixes for $($fixes.Count) server(s)" -Change {
        param($list)
        $count = 0
        foreach ($target in $list) {
            if (-not $byId.ContainsKey($target.Id)) { continue }
            $f = $byId[$target.Id]
            if ($f.FixIp)  { $target.IP  = $f.FixIp }
            if ($f.FixDns) { $target.DNS = $f.FixDns }
            Update-ServerDerived $target
            $count = $count + 1
        }
        if ($count) { 'save' } else { 'none' }
    })
    foreach ($f in $fixes) { Write-Log INFO ("DNS fix: {0} {1}" -f $f.Server, $(if ($f.FixIp) { "IP $($f.IP) -> $($f.FixIp)" } else { "DNS name set to $($f.FixDns)" })) }
    Set-Status "Updated $($fixes.Count) server(s) from DNS."
    Start-DnsCheck
}

# -----------------------------------------------------------------------------------------
# $HealthProbe  (background work - see Start-BackgroundWork)
# Reads one Windows server's health on the server itself through PowerShell remoting
# (Invoke-Command over WinRM - no extra firewall rules), with $Credential when given:
#   OS, LastBoot, UptimeDays
#   PendingReboot  why a restart is waiting ('' = none): component servicing (CBS),
#                  Windows Update, pending file renames, a pending computer rename
#   Disks          every local disk: Drive, FreeGB, SizeGB, FreePct
#   StoppedAuto    services set to Automatic that are not running (Name, DisplayName)
#   LastUpdate     install date of the newest update (Get-HotFix) and LastUpdateId (KB)
# Only reads; nothing is changed. Returns Ok, Error and Data.
# -----------------------------------------------------------------------------------------
$HealthProbe = {
    param([string]$Computer, $Credential)
    $read = {
        $os = Get-CimInstance -ClassName Win32_OperatingSystem
        $pending = @()
        if (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending') { $pending += 'component servicing' }
        if (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired') { $pending += 'Windows Update' }
        $renames = (Get-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager' -Name PendingFileRenameOperations -ErrorAction SilentlyContinue).PendingFileRenameOperations
        if ($renames) { $pending += 'pending file renames' }
        $active = (Get-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\ComputerName\ActiveComputerName' -ErrorAction SilentlyContinue).ComputerName
        $future = (Get-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\ComputerName\ComputerName' -ErrorAction SilentlyContinue).ComputerName
        if ($active -and $future -and $active -ne $future) { $pending += 'computer rename' }
        $disks = @()
        foreach ($d in (Get-CimInstance -ClassName Win32_LogicalDisk -Filter 'DriveType=3')) {
            if ($d.Size) {
                $disks += [pscustomobject]@{ Drive = $d.DeviceID; FreeGB = [math]::Round($d.FreeSpace / 1GB, 1)
                                             SizeGB = [math]::Round($d.Size / 1GB, 1); FreePct = [math]::Round(100 * $d.FreeSpace / $d.Size) }
            }
        }
        $stopped = @(Get-CimInstance -ClassName Win32_Service -Filter "StartMode='Auto' AND State<>'Running'" |
                     ForEach-Object { [pscustomobject]@{ Name = $_.Name; DisplayName = $_.DisplayName } })
        $newest = $null
        try { $newest = Get-HotFix -ErrorAction Stop | Where-Object { $_.InstalledOn } | Sort-Object InstalledOn -Descending | Select-Object -First 1 } catch { }
        [pscustomobject]@{
            OS = $os.Caption; LastBoot = $os.LastBootUpTime; UptimeDays = [int]((Get-Date) - $os.LastBootUpTime).TotalDays
            PendingReboot = ($pending -join ', '); Disks = $disks; StoppedAuto = $stopped
            LastUpdate = $(if ($newest) { $newest.InstalledOn } else { $null }); LastUpdateId = $(if ($newest) { $newest.HotFixID } else { '' })
        }
    }
    $remote = @{ ComputerName = $Computer; ScriptBlock = $read; ErrorAction = 'Stop' }
    if ($Credential) { $remote.Credential = $Credential }
    try {
        $data = Invoke-Command @remote
        return [pscustomobject]@{ Ok = $true; Error = ''; Data = $data }
    } catch {
        return [pscustomobject]@{ Ok = $false; Error = $_.Exception.Message; Data = $null }
    }
}

# -----------------------------------------------------------------------------------------
# Get-HealthVerdict
# Turns one server's health data into what the Health window shows, using the thresholds
# in Settings (HEALTH OVERVIEW):
#   reboot pending                              -> attention
#   a disk with less than HealthDiskPercent % free (default 10)            -> attention
#   Automatic services not running, except the ones in HealthIgnoreServices
#     (names, comma-separated, * wildcards; many Windows services are set to Automatic
#     but stop on purpose when idle)                                       -> attention
#   up for more than HealthUptimeDays days (default 60 - often means missed patching) -> attention
#   newest update older than HealthPatchDays days (default 45)             -> attention
# Returns Level (0 OK, 2 attention, 3 could not read), Result, Color and the text for each
# column, plus Problems (everything that needs attention, as one line).
# -----------------------------------------------------------------------------------------
function Get-HealthVerdict($Entry) {
    if (-not $Entry.Ok) {
        return [pscustomobject]@{ Level = 3; Result = 'Could not read'; Color = $CertColors.Expired; Uptime = ''; Reboot = ''; LowDisk = ''
                                  Stopped = ''; LastUpdate = ''; OS = ''; Problems = $Entry.Error }
    }
    $d = $Entry.Data
    $problems = @()
    $diskLimit = [int]$state.Settings.HealthDiskPercent
    $ignore = @(([string]$state.Settings.HealthIgnoreServices) -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })

    $low = @()
    foreach ($disk in $d.Disks) { if ($disk.FreePct -lt $diskLimit) { $low += "$($disk.Drive) $($disk.FreeGB) GB ($($disk.FreePct) %)" } }
    if ($low) { $problems += "low disk space: $($low -join ', ')" }

    $stopped = @()
    foreach ($svc in $d.StoppedAuto) {
        $skip = $false
        foreach ($pattern in $ignore) { if ($svc.Name -like $pattern) { $skip = $true; break } }
        if (-not $skip) { $stopped += $svc.DisplayName }
    }
    if ($stopped) { $problems += "$($stopped.Count) Automatic service(s) not running" }
    if ($d.PendingReboot) { $problems += "reboot pending ($($d.PendingReboot))" }
    if ($d.UptimeDays -gt [int]$state.Settings.HealthUptimeDays) { $problems += "up for $($d.UptimeDays) days" }

    $updateText = 'unknown'
    if ($d.LastUpdate) {
        $age = [int]((Get-Date) - [datetime]$d.LastUpdate).TotalDays
        $updateText = "$(([datetime]$d.LastUpdate).ToString('yyyy-MM-dd')) ($age d) $($d.LastUpdateId)"
        if ($age -gt [int]$state.Settings.HealthPatchDays) { $problems += "last update $age days ago" }
    }
    $level = $(if ($problems) { 2 } else { 0 })
    return [pscustomobject]@{
        Level = $level; Result = $(if ($level -eq 0) { 'OK' } else { 'Attention' })
        Color = $(if ($level -eq 0) { $CertColors.Good } else { $CertColors.Warn })
        Uptime = "$($d.UptimeDays) d"; Reboot = $(if ($d.PendingReboot) { "Yes - $($d.PendingReboot)" } else { 'No' })
        LowDisk = ($low -join ', '); Stopped = ($stopped -join ', '); LastUpdate = $updateText; OS = $d.OS
        Problems = ($problems -join '; ')
    }
}

# -----------------------------------------------------------------------------------------
# Show-HealthWindow / Start-HealthCheck / Update-HealthReport / Export-HealthReport
# The Health window (header button "Health"): one row per Windows server with its uptime,
# pending reboot, low disks, Automatic services not running, last update and OS, and a
# result: OK (green), Attention (amber, with the reasons) or Could not read (red, with the
# error). See Get-HealthVerdict for the rules and Settings for the thresholds.
#   Check now        asks for an account ONCE (Get-ToolCredential; in memory only until the
#                    check finishes, never saved) and reads every Windows server in the
#                    background ($HealthProbe, 16 at a time), or only the ones shown in the
#                    main list when that box is ticked (e.g. after filtering to a group).
#   Only servers needing attention / search   filter the rows.
#   Double-click a row   selects that server in the main window.
#   Export CSV       saves the rows shown.
# Results are kept for this session ($state.Health, by Id); the side panel shows a
# server's health line. The window refreshes at most once a second while results arrive.
# -----------------------------------------------------------------------------------------
function Show-HealthWindow {
    if ($Hlt.Window -and $Hlt.Window.IsVisible) { [void]$Hlt.Window.Activate(); return }
    $w = New-Window $HealthXaml
    $Hlt.Window = $w.Window; $Hlt.C = $w.Controls; $Hlt.Shown = $null
    $Hlt.Window.Owner = $window
    $Hlt.RefreshTimer = New-Object System.Windows.Threading.DispatcherTimer
    $Hlt.RefreshTimer.Interval = [TimeSpan]::FromMilliseconds(1000)
    $Hlt.RefreshTimer.add_Tick({ $Hlt.RefreshTimer.Stop(); try { Update-HealthReport } catch { Write-Log WARN "Health window refresh failed: $(Format-ErrorDetail $_)" } })
    $Hlt.SearchTimer = New-Object System.Windows.Threading.DispatcherTimer
    $Hlt.SearchTimer.Interval = [TimeSpan]::FromMilliseconds(300)
    $Hlt.SearchTimer.add_Tick({ $Hlt.SearchTimer.Stop(); try { Update-HealthReport } catch { Write-Log WARN "Health search failed: $(Format-ErrorDetail $_)" } })
    $Hlt.C.btnHealthCheck.add_Click({ Invoke-Safely 'Health check' { Start-HealthCheck } })
    $Hlt.C.btnHealthExport.add_Click({ Invoke-Safely 'Export health' { Export-HealthReport } })
    $Hlt.C.btnHealthClose.add_Click({ $Hlt.Window.Close() })
    $Hlt.C.chkHealthAttention.add_Click({ Invoke-Safely 'Health filter' { Update-HealthReport } })
    $Hlt.C.txtHealthSearch.add_TextChanged({
        $Hlt.C.hintHealthSearch.Visibility = $(if ($Hlt.C.txtHealthSearch.Text) { 'Collapsed' } else { 'Visible' })
        $Hlt.SearchTimer.Stop(); $Hlt.SearchTimer.Start()
    })
    $Hlt.C.gridHealth.add_MouseDoubleClick({ Invoke-Safely 'Go to server' {
        $row = $Hlt.C.gridHealth.SelectedItem
        if (-not $row) { return }
        $srv = @($state.Servers | Where-Object { $_.Id -eq $row.Id }) | Select-Object -First 1
        if (-not $srv) { return }
        if (@($ui.gridServers.ItemsSource) -notcontains $srv) { Clear-Filters }
        $ui.gridServers.SelectedItem = $srv
        $ui.gridServers.ScrollIntoView($srv)
        Show-MainWindow
    } })
    $Hlt.Window.add_Closed({ $Hlt.RefreshTimer.Stop(); $Hlt.SearchTimer.Stop(); $Hlt.Window = $null; $Hlt.Shown = $null })
    Update-HealthReport
    $Hlt.Window.Show()
}
# (Start-HealthCheck - see the comment block above Show-HealthWindow.)
function Start-HealthCheck {
    if ($state.HealthScan) { Set-Status 'A health check is already running.'; return }
    $pool = $(if ($Hlt.C.chkHealthShownOnly.IsChecked) { @($ui.gridServers.ItemsSource) } else { $state.Servers.ToArray() })
    $list = @($pool | Where-Object { $_.IsRdp -and (Get-Target $_) })
    if ($list.Count -eq 0) { $Hlt.C.lblHealthSummary.Text = 'There are no Windows servers to check.'; return }
    $login = Get-ToolCredential $null "Account to check the health of $($list.Count) Windows server(s):"
    if ($login.Cancelled) { return }
    $state.HealthScan = @{ Pending = $list.Count; Total = $list.Count }
    foreach ($srv in $list) { $state.Health[$srv.Id] = @{ Ok = $false; Loading = $true; Error = 'checking...'; Data = $null; When = Get-Date } }
    Write-Log INFO ("Health check of {0} Windows server(s){1}" -f $list.Count, $(if ($login.Credential) { " as $($login.Credential.UserName)" } else { '' }))
    $Hlt.C.btnHealthCheck.IsEnabled = $false
    Update-HealthReport
    foreach ($srv in $list) {
        Start-BackgroundWork $HealthProbe @((Get-Target $srv), $login.Credential) {
            param($Output, $Failure, $Context)
            $res = $null; foreach ($o in $Output) { $res = $o }
            if ($res -and $res.Ok) { $state.Health[$Context.Id] = @{ Ok = $true; Loading = $false; Error = ''; Data = $res.Data; When = Get-Date } }
            else {
                $err = $(if ($res) { $res.Error } elseif ($Failure) { $Failure } else { 'no answer' })
                $state.Health[$Context.Id] = @{ Ok = $false; Loading = $false; Error = $err; Data = $null; When = Get-Date }
            }
            $state.HealthScan.Pending = $state.HealthScan.Pending - 1
            if ($state.HealthScan.Pending -le 0) {
                $state.HealthScan = $null
                $attention = 0; $failed = 0
                foreach ($id in @($state.Health.Keys)) {
                    $v = Get-HealthVerdict $state.Health[$id]
                    if ($v.Level -eq 2) { $attention++ } elseif ($v.Level -eq 3) { $failed++ }
                }
                Write-Log INFO "Health check finished: $attention server(s) need attention, $failed could not be read"
                Set-Status "Health check finished: $attention server(s) need attention, $failed could not be read."
                if ($Hlt.Window) { $Hlt.C.btnHealthCheck.IsEnabled = $true }
                Update-Selection   # the side panel's health line
            }
            if ($Hlt.Window -and -not $Hlt.RefreshTimer.IsEnabled) { $Hlt.RefreshTimer.Start() }
        } $srv
    }
    $login = $null
}
# (Update-HealthReport - see the comment block above Show-HealthWindow.)
function Update-HealthReport {
    if (-not $Hlt.Window) { return }
    $onlyAttention = [bool]$Hlt.C.chkHealthAttention.IsChecked
    $find = $Hlt.C.txtHealthSearch.Text.Trim().ToLowerInvariant()
    $shown = New-Object System.Collections.Generic.List[object]
    $counts = @{ OK = 0; Attention = 0; Failed = 0; Checking = 0 }
    foreach ($srv in ($state.Servers | Sort-Object Name)) {
        if (-not $state.Health.ContainsKey($srv.Id)) { continue }
        $entry = $state.Health[$srv.Id]
        if ($entry.Loading) {
            $counts.Checking++
            $v = [pscustomobject]@{ Level = 1; Result = 'Checking...'; Color = $CertColors.Error; Uptime = ''; Reboot = ''; LowDisk = ''
                                    Stopped = ''; LastUpdate = ''; OS = ''; Problems = '' }
        } else {
            $v = Get-HealthVerdict $entry
            if ($v.Level -eq 0) { $counts.OK++ } elseif ($v.Level -eq 2) { $counts.Attention++ } else { $counts.Failed++ }
        }
        if ($onlyAttention -and $v.Level -eq 0) { continue }
        $row = [pscustomobject]@{
            Id = $srv.Id; Server = $srv.Name; Result = $v.Result; Color = $v.Color; Level = $v.Level; Uptime = $v.Uptime
            Reboot = $v.Reboot; LowDisk = $v.LowDisk; Stopped = $v.Stopped; LastUpdate = $v.LastUpdate; OS = $v.OS; Problems = $v.Problems
        }
        if ($find -and ("$($row.Server) $($row.Problems) $($row.Stopped) $($row.OS)").ToLowerInvariant().IndexOf($find, [StringComparison]::Ordinal) -lt 0) { continue }
        $shown.Add($row)
    }
    $sorted = New-Object System.Collections.Generic.List[object]
    foreach ($row in ($shown | Sort-Object @{ Expression = 'Level'; Descending = $true }, Server)) { $sorted.Add($row) }
    $Hlt.Shown = $sorted
    $Hlt.C.gridHealth.ItemsSource = $sorted
    $total = $counts.OK + $counts.Attention + $counts.Failed + $counts.Checking
    $Hlt.C.lblHealthSummary.Text = $(if ($total -eq 0) { 'Not checked yet - click Check now.' } else {
        "$($counts.OK) OK, $($counts.Attention) need attention, $($counts.Failed) could not be read" + $(if ($counts.Checking) { ", $($counts.Checking) still checking..." } else { '' }) + "  ($($sorted.Count) shown)" })
}
# (Export-HealthReport - see the comment block above Show-HealthWindow.)
function Export-HealthReport {
    if (-not $Hlt.Shown -or $Hlt.Shown.Count -eq 0) { return }
    $dlg = New-Object Microsoft.Win32.SaveFileDialog
    $dlg.Filter = 'CSV files (*.csv)|*.csv'
    $dlg.FileName = "health_$(Get-Date -Format 'yyyy-MM-dd').csv"
    if (-not $dlg.ShowDialog($Hlt.Window)) { return }
    try {
        $Hlt.Shown.ToArray() | Select-Object Server, Result, Problems, Uptime, Reboot, LowDisk, Stopped, LastUpdate, OS |
            Export-Csv -Path $dlg.FileName -NoTypeInformation -Encoding UTF8
        Write-Log INFO "Health report exported to $($dlg.FileName)"
        Set-Status "Health report saved to $($dlg.FileName)"
    } catch {
        Write-Log ERROR "Health export failed: $(Format-ErrorDetail $_)"
        [System.Windows.MessageBox]::Show($Hlt.Window, "Export failed:`n$($_.Exception.Message)", 'Health', 'OK', 'Error') | Out-Null
    }
}

# -----------------------------------------------------------------------------------------
# Show-CertReport / Update-CertReport / Export-CertReport
# The Certificates window (header button "Certificates"): every certificate found, soonest
# expiry first (ones that could not be read at the end), from three sources:
#   Port          the network check (Start-CertCheck): https web page and certificate ports
#   Server store  certificates installed on Windows servers (Read-ServerCertStores)
#   CA            certificates issued by your certificate authority (Read-CaCertificates)
# Columns: source, server (or the certificate's name for CA rows), where (port, store or
# CA), expiry and days left in colour, subject, issuer, other names, details (template,
# private key, thumbprint / requester, request ID, serial, "renewed") and any problem.
# Filters: source, a search box, and "Hide renewed" for CA certificates that already
# have a newer one.
#   Check ports           runs Start-CertCheck for all servers.
#   Read server stores... reads every Windows server's stores (asks for an account once).
#   Read CA...            reads the CA(s) (asks for an account once).
#   Export CSV            saves the rows shown (after the filters) to a CSV file.
# The window can stay open while you use the main window, and updates as results arrive.
# Show-CertReport -Filter <text> opens it with the search box filled in (used by the
# "Server certificates" tool to show one server).
# Speed (thousands of certificates - e.g. 2,000+ after reading every server's stores):
#   - Build-CertRows makes the row objects ONCE per data change ($Cert.AllRows, already
#     sorted, each with its search text prepared in lower case).
#   - Update-CertReport only FILTERS those rows (source, search, hide renewed) in one quick
#     pass; changing a filter never rebuilds the rows.
#   - Typing in the search box filters 0.3 s after the last key (SearchTimer), not on
#     every key.
#   - New results (port checks, each server's store, the CA) call
#     Request-CertReportRefresh, which rebuilds at most once a second (RefreshTimer), so
#     a burst of results costs one rebuild.
#   - The table only draws the rows on screen and reuses them while scrolling (row and
#     column virtualization, "Recycling" mode - see the XAML).
# -----------------------------------------------------------------------------------------
function Show-CertReport([string]$Filter = '') {
    if ($Cert.Window -and $Cert.Window.IsVisible) {
        if ($Filter) { $Cert.C.txtCertSearch.Text = $Filter }
        [void]$Cert.Window.Activate()
        return
    }
    $w = New-Window $CertReportXaml
    $Cert.Window = $w.Window; $Cert.C = $w.Controls
    $Cert.Window.Owner = $window
    $Cert.C.cbCertSource.ItemsSource = @('All sources', 'Port', 'Server store', 'CA')
    $Cert.C.cbCertSource.SelectedIndex = 0
    $Cert.C.txtCertSearch.Text = $Filter
    $Cert.C.hintCertSearch.Visibility = $(if ($Filter) { 'Collapsed' } else { 'Visible' })

    # Refresh timers (see the comment block above): one to batch data changes, one to wait
    # for a pause in typing. Each fires once and stops itself.
    $Cert.RefreshTimer = New-Object System.Windows.Threading.DispatcherTimer
    $Cert.RefreshTimer.Interval = [TimeSpan]::FromMilliseconds(1000)
    $Cert.RefreshTimer.add_Tick({
        $Cert.RefreshTimer.Stop()
        try { if ($Cert.Dirty) { Build-CertRows }; Update-CertReport }
        catch { Write-Log WARN "Certificates window refresh failed: $(Format-ErrorDetail $_)" }
    })
    $Cert.SearchTimer = New-Object System.Windows.Threading.DispatcherTimer
    $Cert.SearchTimer.Interval = [TimeSpan]::FromMilliseconds(300)
    $Cert.SearchTimer.add_Tick({
        $Cert.SearchTimer.Stop()
        try { Update-CertReport } catch { Write-Log WARN "Certificates search failed: $(Format-ErrorDetail $_)" }
    })

    $Cert.C.btnCertCheck.add_Click({ Invoke-Safely 'Check certificates' { Start-CertCheck; Request-CertReportRefresh } })
    $Cert.C.btnCertStores.add_Click({ Invoke-Safely 'Read server stores' { Read-ServerCertStores $state.Servers.ToArray(); Request-CertReportRefresh } })
    $Cert.C.btnCertCa.add_Click({ Invoke-Safely 'Read CA' { Read-CaCertificates; Request-CertReportRefresh } })
    $Cert.C.btnCertExport.add_Click({ Invoke-Safely 'Export certificates' { Export-CertReport } })
    $Cert.C.btnCertClose.add_Click({ $Cert.Window.Close() })
    $Cert.C.cbCertSource.add_SelectionChanged({ Invoke-Safely 'Certificate filter' { Update-CertReport } })
    $Cert.C.chkCertHideRenewed.add_Click({ Invoke-Safely 'Certificate filter' { Update-CertReport } })
    $Cert.C.txtCertSearch.add_TextChanged({
        $Cert.C.hintCertSearch.Visibility = $(if ($Cert.C.txtCertSearch.Text) { 'Collapsed' } else { 'Visible' })
        # Restart the 300 ms wait on every key, so the list is filtered once typing pauses.
        $Cert.SearchTimer.Stop(); $Cert.SearchTimer.Start()
    })
    $Cert.Window.add_Closed({
        $Cert.RefreshTimer.Stop(); $Cert.SearchTimer.Stop()
        $Cert.Window = $null; $Cert.AllRows = $null; $Cert.Shown = $null
    })
    Build-CertRows
    Update-CertReport
    $Cert.Window.Show()
}

# (Request-CertReportRefresh - see the comment block above Show-CertReport.) Called when
# certificate data changes. Marks the rows as out of date; if the window is open, the
# refresh happens 1 s later, so a burst of results (e.g. one per server while reading
# stores) causes one rebuild instead of one per result.
function Request-CertReportRefresh {
    $Cert.Dirty = $true
    if ($Cert.Window -and $Cert.Window.IsVisible -and -not $Cert.RefreshTimer.IsEnabled) { $Cert.RefreshTimer.Start() }
}

# (New-CertRow - see the comment block above Show-CertReport.) One row of the window,
# whatever its source. Search holds the row's searchable text in lower case, worked out
# once here so filtering is only a quick text match.
function New-CertRow($Source, $Server, $Where, $NotAfter, $Subject, $Issuer, $Names, $Details, $Problem, $Renewed, $Now, $Warn) {
    $ok = ($null -ne $NotAfter)
    $days = 999999
    if ($ok) { $days = [int][math]::Floor(($NotAfter - $Now).TotalDays) }
    $color = $CertColors.Good
    if (-not $ok -or $Renewed) { $color = $CertColors.Error }
    elseif ($days -le 7)       { $color = $CertColors.Expired }
    elseif ($days -le $Warn)   { $color = $CertColors.Warn }
    $daysText = ''
    if ($ok) { if ($days -lt 0) { $daysText = "expired $(-$days) d ago" } else { $daysText = [string]$days } }
    return [pscustomobject]@{
        Source = $Source; Server = $Server; Where = $Where
        Expires = $(if ($ok) { $NotAfter.ToString('yyyy-MM-dd') } else { '' })
        DaysLeft = $daysText; SortDays = $days; Color = $color
        Subject = $Subject; Issuer = $Issuer; Names = $Names; Details = $Details; Problem = $Problem
        Renewed = [bool]$Renewed
        Search = ("$Server $Where $Subject $Names $Details $Problem").ToLowerInvariant()
    }
}

# (Build-CertRows - see the comment block above Show-CertReport.) Makes every row from the
# three sources into $Cert.AllRows, sorted (soonest expiry first, then server, then where).
# Uses a List (adding to a PowerShell array copies the whole array every time) and plain
# string building (a pipeline per row is slow).
function Build-CertRows {
    $now = Get-Date
    $warn = [int]$state.Settings.CertWarnDays
    $rows = New-Object System.Collections.Generic.List[object]
    foreach ($srv in $state.Servers) {
        if ($state.CertResults.ContainsKey($srv.Id)) {
            foreach ($res in $state.CertResults[$srv.Id]) {
                $notAfter = $null; if ($res.Ok) { $notAfter = $res.NotAfter }
                $rows.Add((New-CertRow 'Port' $srv.Name (Get-CertLabel $res) $notAfter $res.Subject $res.Issuer $res.Names '' $res.Error $false $now $warn))
            }
        }
        if ($state.StoreCerts.ContainsKey($srv.Id)) {
            $st = $state.StoreCerts[$srv.Id]
            if ($st.Loading)     { $rows.Add((New-CertRow 'Server store' $srv.Name '' $null '' '' '' '' 'reading...' $false $now $warn)) }
            elseif (-not $st.Ok) { $rows.Add((New-CertRow 'Server store' $srv.Name '' $null '' '' '' '' $st.Error $false $now $warn)) }
            foreach ($c in $st.Items) {
                $details = ''
                if ($c.Template) { $details = "template $($c.Template), " }
                if ($c.HasPrivateKey) { $details += 'has private key, ' } else { $details += 'no private key, ' }
                if ($c.FriendlyName) { $details += "'$($c.FriendlyName)', " }
                $details += "thumbprint $($c.Thumbprint)"
                $rows.Add((New-CertRow 'Server store' $srv.Name "store $($c.Store)" $c.NotAfter $c.Subject $c.Issuer $c.Names $details '' $false $now $warn))
            }
        }
    }
    if ($state.CaCerts) {
        foreach ($c in $state.CaCerts.Rows) {
            $details = "template $($c.Template), requested by $($c.Requester), request $($c.RequestID), serial $($c.Serial)"
            if ($c.Renewed) { $details += ' - RENEWED (a newer certificate exists)' }
            $rows.Add((New-CertRow 'CA' $c.CommonName $c.CA $c.NotAfter "CN=$($c.CommonName)" $c.CA '' $details '' $c.Renewed $now $warn))
        }
        foreach ($e in $state.CaCerts.Errors) { $rows.Add((New-CertRow 'CA' '' '' $null '' '' '' '' $e $false $now $warn)) }
        if ($state.CaCerts.Loading) { $rows.Add((New-CertRow 'CA' '' '' $null '' '' '' '' 'reading...' $false $now $warn)) }
    }
    $sorted = New-Object System.Collections.Generic.List[object]
    foreach ($row in ($rows | Sort-Object SortDays, Server, Where)) { $sorted.Add($row) }
    $Cert.AllRows = $sorted
    $Cert.Dirty = $false
}

# (Update-CertReport - see the comment block above Show-CertReport.) Applies the filters
# to the prepared rows (one quick pass, counting as it goes) and shows the result. Builds
# the rows first only if they are out of date.
function Update-CertReport {
    if (-not $Cert.Window) { return }
    if ($Cert.Dirty -or -not $Cert.AllRows) { Build-CertRows }
    $warn = [int]$state.Settings.CertWarnDays
    $source = [string]$Cert.C.cbCertSource.SelectedItem
    $allSources = (-not $source -or $source -eq 'All sources')
    $find = $Cert.C.txtCertSearch.Text.Trim().ToLowerInvariant()
    $hideRenewed = [bool]$Cert.C.chkCertHideRenewed.IsChecked
    $shown = New-Object System.Collections.Generic.List[object]
    $expired = 0; $soon = 0; $failed = 0
    foreach ($row in $Cert.AllRows) {
        if (-not $allSources -and $row.Source -ne $source) { continue }
        if ($hideRenewed -and $row.Renewed) { continue }
        if ($find -and $row.Search.IndexOf($find, [StringComparison]::Ordinal) -lt 0) { continue }
        $shown.Add($row)
        if (-not $row.Expires) { $failed++ }
        elseif ($row.SortDays -lt 0) { $expired++ }
        elseif ($row.SortDays -le $warn -and -not $row.Renewed) { $soon++ }
    }
    $Cert.Shown = $shown
    $Cert.C.gridCerts.ItemsSource = $shown
    $when = @()
    if ($state.CertCheck) { $when += 'Ports: checking...' } elseif ($state.LastCertCheck) { $when += "Ports checked $($state.LastCertCheck.ToString('HH:mm'))" }
    if ($state.StoreScan) { $when += 'Server stores: reading...' }
    if ($state.CaScan) { $when += 'CA: reading...' } elseif ($state.CaCerts) { $when += "CA read $($state.CaCerts.When.ToString('HH:mm')) (expiring within $($state.Settings.CaDays) days)" }
    $Cert.C.lblCertSummary.Text = "$($shown.Count) of $($Cert.AllRows.Count) certificate(s) shown: $expired expired, $soon expiring within $warn days, $failed could not be read.  $($when -join '  |  ')"
}
# (Export-CertReport - see the comment block above Show-CertReport.)
function Export-CertReport {
    $dlg = New-Object Microsoft.Win32.SaveFileDialog
    $dlg.Filter   = 'CSV files (*.csv)|*.csv'
    $dlg.FileName = "certificates_$(Get-Date -Format 'yyyy-MM-dd').csv"
    if (-not $dlg.ShowDialog($Cert.Window)) { return }
    try {
        $Cert.Shown.ToArray() | Select-Object Source, Server, Where, Expires, DaysLeft, Subject, Issuer, Names, Details, Problem |
            Export-Csv -Path $dlg.FileName -NoTypeInformation -Encoding UTF8
        Write-Log INFO "Certificate report exported to $($dlg.FileName)"
        Set-Status "Certificate report saved to $($dlg.FileName)"
    } catch {
        Write-Log ERROR "Certificate report export failed: $(Format-ErrorDetail $_)"
        [System.Windows.MessageBox]::Show($Cert.Window, "Export failed:`n$($_.Exception.Message)", 'Certificates', 'OK', 'Error') | Out-Null
    }
}

# -----------------------------------------------------------------------------------------
# $ServerInfoProbe  (background work - see Start-BackgroundWork)
# Reads a Windows server's details over CIM/WMI with $Credential (the account entered at
# the prompt), or with YOUR Windows account when $Credential is $null: tries
# PowerShell remoting (WS-Man / WinRM) first and falls back to DCOM (classic WMI), each
# with a 15 second limit. Returns Ok, Error, Method and Lines (the text to show):
# OS and build, uptime and last boot, memory, CPU and current load, make and model, and
# each local disk's free space.
# -----------------------------------------------------------------------------------------
$ServerInfoProbe = {
    param([string]$Computer, $Credential)
    $out = [pscustomobject]@{ Ok = $false; Error = ''; Method = ''; Lines = @() }
    $session = $null
    foreach ($protocol in 'Wsman', 'Dcom') {
        try {
            $option  = New-CimSessionOption -Protocol $protocol
            $cimArgs = @{ ComputerName = $Computer; SessionOption = $option; OperationTimeoutSec = 15; ErrorAction = 'Stop' }
            if ($Credential) { $cimArgs.Credential = $Credential }
            $session = New-CimSession @cimArgs
            $out.Method = $protocol
            break
        } catch { $out.Error = $_.Exception.Message; $session = $null }
    }
    if (-not $session) { return $out }
    try {
        $os    = Get-CimInstance -CimSession $session -ClassName Win32_OperatingSystem -ErrorAction Stop
        $cs    = Get-CimInstance -CimSession $session -ClassName Win32_ComputerSystem -ErrorAction Stop
        $cpus  = @(Get-CimInstance -CimSession $session -ClassName Win32_Processor -ErrorAction SilentlyContinue)
        $disks = @(Get-CimInstance -CimSession $session -ClassName Win32_LogicalDisk -Filter 'DriveType=3' -ErrorAction SilentlyContinue)
        $up    = (Get-Date) - $os.LastBootUpTime
        $lines = @()
        $lines += "OS:      $($os.Caption) (build $($os.BuildNumber))"
        $lines += ("Uptime:  {0} days {1} h (booted {2})" -f $up.Days, $up.Hours, $os.LastBootUpTime.ToString('yyyy-MM-dd HH:mm'))
        $totalGb = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
        $freeGb  = [math]::Round(($os.FreePhysicalMemory * 1KB) / 1GB, 1)
        $lines += "Memory:  $freeGb GB free of $totalGb GB"
        if ($cpus.Count -gt 0) {
            $load = [math]::Round([double](($cpus | Measure-Object -Property LoadPercentage -Average).Average))
            $lines += "CPU:     $($cpus.Count) x $(([string]$cpus[0].Name).Trim()), load $load %"
        }
        $lines += "Model:   $($cs.Manufacturer) $($cs.Model)"
        foreach ($d in $disks) {
            if (-not $d.Size) { continue }
            $lines += ("Disk {0}  {1} GB free of {2} GB ({3} %)" -f $d.DeviceID, [math]::Round($d.FreeSpace / 1GB, 1),
                       [math]::Round($d.Size / 1GB, 1), [math]::Round(100 * $d.FreeSpace / $d.Size))
        }
        $out.Lines = $lines
        $out.Ok = $true
        $out.Error = ''
    } catch {
        $out.Error = $_.Exception.Message
    } finally {
        Remove-CimSession -CimSession $session -ErrorAction SilentlyContinue
    }
    return $out
}

# -----------------------------------------------------------------------------------------
# Get-ServerInfo / Update-ServerInfoPanel
# "Server info" (TOOLS button and right-click menu, Windows servers): starts
# $ServerInfoProbe in the background for the selected server and shows "Reading..." in the
# SERVER INFO section of the side panel; the result replaces it when it arrives. Results
# are kept for this session ($state.ServerInfo, by Id) with the time they were read, so
# going back to a server shows its last info again; click Server info to refresh.
# Asks for an account first when "Ask for credentials" is on (Get-ToolCredential; kept in
# memory for this one read, never saved). The account needs to be an administrator on the
# server, and WinRM or WMI (DCOM) must be allowed through its firewall. Nothing is changed
# on the server.
# -----------------------------------------------------------------------------------------
function Get-ServerInfo($Server = (Get-Selected)) {
    if (-not $Server -or -not $Server.IsRdp) { return }
    $target = Get-Target $Server
    if (-not $target) { Set-Status 'This server has no DNS name or IP address.'; return }
    $login = Get-ToolCredential $Server "Account to read the details of $($Server.Name):"
    if ($login.Cancelled) { return }
    $state.ServerInfo[$Server.Id] = @{ Loading = $true; Text = "Reading from $target..."; When = Get-Date }
    Update-ServerInfoPanel
    Write-Log INFO ("Server info requested for {0} ({1}){2}" -f $Server.Name, $target, $(if ($login.Credential) { " as $($login.Credential.UserName)" } else { '' }))
    # The credential goes to the background work in memory only and is dropped when it ends.
    Start-BackgroundWork $ServerInfoProbe @($target, $login.Credential) {
        param($Output, $Failure, $Context)
        $res = $null
        foreach ($o in $Output) { $res = $o }
        if ($res -and $res.Ok) {
            $text = ($res.Lines -join "`n")
            Write-Log DEBUG "Server info for $($Context.Name) read over $($res.Method)"
        } else {
            $why = $(if ($res -and $res.Error) { $res.Error } elseif ($Failure) { $Failure } else { 'no answer' })
            $text = "Could not read the server's details: $why`n`nThis needs your account to be an administrator on the server, and PowerShell remoting (WinRM) or WMI to be allowed through its firewall."
            Write-Log WARN "Server info for $($Context.Name) failed: $why"
        }
        $state.ServerInfo[$Context.Id] = @{ Loading = $false; Text = $text; When = Get-Date }
        Update-ServerInfoPanel
    } $Server
}
# (Update-ServerInfoPanel - see the comment block above Get-ServerInfo.)
function Update-ServerInfoPanel {
    $s = Get-Selected
    if (-not $s -or -not $state.ServerInfo.ContainsKey($s.Id)) { $ui.pnlServerInfo.Visibility = 'Collapsed'; return }
    $info = $state.ServerInfo[$s.Id]
    $ui.pnlServerInfo.Visibility = 'Visible'
    $ui.txtServerInfo.Text = $(if ($info.Loading) { $info.Text } else { "$($info.Text)`n(read at $($info.When.ToString('HH:mm')))" })
}

# -----------------------------------------------------------------------------------------
# ConvertFrom-QuserOutput
# Turns the text that "quser /server:<server>" prints into one object per session:
#   USERNAME  SESSIONNAME  ID  STATE  IDLE TIME  LOGON TIME
#   jdoe      rdp-tcp#12    2  Active      5     12/4/2026 8:01 AM
#   asmith                  3  Disc     1:02     12/3/2026 4:40 PM
# A disconnected session has no session name, so the columns move; the pattern allows for
# that. The first line (the headings, which are in the server's language) is skipped, as is
# anything that does not look like a session. The ">" that marks your own session is
# removed. Each object also gets Display, the line shown in the Shadow window.
# -----------------------------------------------------------------------------------------
function ConvertFrom-QuserOutput($Lines) {
    $sessions = @()
    $first = $true
    foreach ($line in $Lines) {
        if ($first) { $first = $false; continue }
        $text = [string]$line
        if ($text -match '^\s*>?(\S+)\s+(?:(\S+)\s+)?(\d+)\s+(\S+)\s+(\S+)\s+(.+?)\s*$') {
            $sessions += [pscustomobject]@{
                User = $Matches[1]; Session = [string]$Matches[2]; Id = [int]$Matches[3]
                State = $Matches[4]; Idle = $Matches[5]; Logon = $Matches[6]
                Display = ("{0,-22} session {1,-4} {2,-7} idle {3,-8} since {4}" -f $Matches[1], $Matches[3], $Matches[4], $Matches[5], $Matches[6])
            }
        }
    }
    return ,$sessions
}

# $QuserProbe (background work - see Start-BackgroundWork): lists the sessions with quser
# and returns its output lines (errors included, as text, e.g. "No User exists for *").
# With a credential it runs quser on the server through PowerShell remoting with that
# account; without one it runs "quser /server:<server>" with your Windows account.
# ConvertFrom-QuserOutput turns the lines into sessions.
$QuserProbe = {
    param([string]$Computer, $Credential)
    if ($Credential) {
        # quser cannot take another account, so it is run ON the server through PowerShell
        # remoting with the entered account.
        try {
            Invoke-Command -ComputerName $Computer -Credential $Credential -ErrorAction Stop -ScriptBlock {
                & (Join-Path $env:SystemRoot 'System32\quser.exe') 2>&1 | ForEach-Object { [string]$_ }
            }
        } catch { "Could not list the sessions: $($_.Exception.Message)" }
    } else {
        $exe = Join-Path $env:SystemRoot 'System32\quser.exe'
        & $exe "/server:$Computer" 2>&1 | ForEach-Object { [string]$_ }
    }
}

# -----------------------------------------------------------------------------------------
# Show-ShadowWindow / Start-Shadow
# "Shadow a session" (TOOLS button and right-click menu, Windows servers): view - or with
# "Control", also use - another user's Remote Desktop session, e.g. to help them.
#   1. With "Ask for credentials" on, an account is asked for first (kept in memory while
#      the window is open, never saved). The window opens and lists the server's
#      sessions in the background ($QuserProbe).
#   2. Pick a session; choose Control and/or "do not ask the user".
#   3. Shadow starts Remote Desktop with:
#        mstsc /v:<server> /shadow:<session id> /prompt [/control] [/noConsentPrompt]
#      /prompt asks for your password, as for every connection (it is never saved; saved
#      Remote Desktop passwords are cleared first, as for connecting).
# Requirements (set on the servers, not by this app): your account needs remote-control
# permission on the server (administrators have it), the "Remote Desktop - Shadow" firewall
# rule must be enabled, and Group Policy "Set rules for remote control of Remote Desktop
# Services user sessions" decides whether the user is asked first and whether control is
# allowed - "do not ask the user" only works if that policy allows it.
# Each shadow is logged and added to the connection record (type SHADOW).
# -----------------------------------------------------------------------------------------
function Show-ShadowWindow($Server = (Get-Selected)) {
    if (-not $Server -or -not $Server.IsRdp) { return }
    $target = Get-Target $Server
    if (-not $target) { Set-Status 'This server has no DNS name or IP address.'; return }
    # The account used to LIST the sessions (kept in memory while the window is open, then
    # dropped). The shadow itself asks for a password through Remote Desktop (/prompt).
    $login = Get-ToolCredential $Server "Account to list the sessions on $($Server.Name):"
    if ($login.Cancelled) { return }
    $w = New-Window $ShadowXaml
    $Sh.Window = $w.Window; $Sh.C = $w.Controls; $Sh.Server = $Server; $Sh.Target = $target; $Sh.Cred = $login.Credential
    $Sh.Window.Owner = $window
    $Sh.C.lblShadowTitle.Text = "Shadow a session on $($Server.Name)"

    # Lists the sessions in the background; the window stays usable meanwhile.
    $loadSessions = {
        $Sh.C.btnShadowStart.IsEnabled = $false
        $Sh.C.lstSessions.ItemsSource = $null
        $Sh.C.lblShadowInfo.Text = "Reading the sessions on $($Sh.Target)..."
        Start-BackgroundWork $QuserProbe @($Sh.Target, $Sh.Cred) {
            param($Output, $Failure, $Context)
            if (-not $Sh.Window -or -not $Sh.Window.IsVisible) { return }
            $lines = @(); foreach ($o in $Output) { $lines += [string]$o }
            $sessions = ConvertFrom-QuserOutput $lines
            $Sh.C.lstSessions.ItemsSource = $sessions
            if ($sessions.Count -gt 0) {
                $Sh.C.lblShadowInfo.Text = "$($sessions.Count) session(s). Pick one and click Shadow."
            } else {
                $why = (($lines | Where-Object { $_ }) -join ' ').Trim()
                if (-not $why -and $Failure) { $why = $Failure }
                $Sh.C.lblShadowInfo.Text = "No sessions found. $why"
            }
        } $null
    }
    $Sh.Load = $loadSessions
    $Sh.C.lstSessions.add_SelectionChanged({ $Sh.C.btnShadowStart.IsEnabled = [bool]$Sh.C.lstSessions.SelectedItem })
    $Sh.C.btnShadowRefresh.add_Click({ Invoke-Safely 'List sessions' { & $Sh.Load } })
    $Sh.C.btnShadowStart.add_Click({ Invoke-Safely 'Shadow session' {
        $pick = $Sh.C.lstSessions.SelectedItem
        if (-not $pick) { return }
        Start-Shadow $Sh.Server $Sh.Target $pick ([bool]$Sh.C.chkShadowControl.IsChecked) ([bool]$Sh.C.chkShadowNoPrompt.IsChecked)
        $Sh.Window.Close()
    } })
    $Sh.C.lstSessions.add_MouseDoubleClick({ if ($Sh.C.lstSessions.SelectedItem) { $Sh.C.btnShadowStart.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent))) } })
    $Sh.Window.add_ContentRendered({ Invoke-Safely 'List sessions' { & $Sh.Load } })
    [void]$Sh.Window.ShowDialog()
    $Sh.Cred = $null   # drop the credential as soon as the window is closed
}
# (Start-Shadow - see the comment block above Show-ShadowWindow.)
function Start-Shadow($Server, [string]$Target, $Session, [bool]$Control, [bool]$NoPrompt) {
    [void](Clear-SavedRdpPasswords 'before shadowing')
    $mstscArgs = @("/v:$Target", "/shadow:$($Session.Id)", '/prompt')
    if ($Control)  { $mstscArgs += '/control' }
    if ($NoPrompt) { $mstscArgs += '/noConsentPrompt' }
    Write-Log INFO ("Shadow: {0} ({1}) session {2} of {3} ({4}){5}{6}" -f $Server.Name, $Target, $Session.Id, $Session.User, $Session.State,
        $(if ($Control) { ', with control' } else { ', view only' }), $(if ($NoPrompt) { ', without asking the user' } else { '' }))
    Write-Log DEBUG "Command: mstsc.exe $($mstscArgs -join ' ')"
    try {
        Start-Process -FilePath "$env:SystemRoot\System32\mstsc.exe" -ArgumentList $mstscArgs
    } catch {
        Write-Log ERROR "Could not start the shadow session: $(Format-ErrorDetail $_)"
        [System.Windows.MessageBox]::Show("Could not start Remote Desktop:`n$($_.Exception.Message)", 'RDP Launcher', 'OK', 'Error') | Out-Null
        return
    }
    Write-ConnectionRecord $Server 'SHADOW' $Target ("session {0} ({1}){2}" -f $Session.Id, $Session.User, $(if ($Control) { ', control' } else { ', view' }))
    Set-Status "Shadowing $($Session.User) on $($Server.Name)$(if ($Control) { ' (with control)' } else { ' (view only)' })."
}

# -----------------------------------------------------------------------------------------
# Test-ScriptUpdate
# Keeps everyone on the same version when a master copy of the script is kept somewhere
# central (Settings: "Update from"; blank = off). Run once, just after the window appears:
#   1. Reads the $AppVersion line of the master copy.
#   2. If it is newer than this copy, asks "Update now?".
#   3. Yes: this copy is backed up as RDP-Launcher.ps1.bak (next to it), the master is
#      copied over it, and the app restarts with the new version.
# Nothing happens if the master cannot be reached (only noted in the DEBUG log), if this
# IS the master copy, or if the versions are the same. If the copy fails (e.g. no write
# access), the error is shown and the current version keeps running.
# If your PCs only run signed scripts, sign the master copy; the copy keeps its signature
# because it is copied unchanged.
# -----------------------------------------------------------------------------------------
function Test-ScriptUpdate {
    $source = ([string]$state.Settings.UpdateSource).Trim()
    if (-not $source -or -not $PSCommandPath) { return }
    try {
        if (-not (Test-Path -LiteralPath $source)) { Write-Log DEBUG "Update source not reachable: $source"; return }
        if ((Resolve-Path -LiteralPath $source).ProviderPath -eq $PSCommandPath) { return }
        $line = Select-String -LiteralPath $source -Pattern "^\`$AppVersion\s*=\s*'([0-9.]+)'" -List | Select-Object -First 1
        if (-not $line) { Write-Log WARN "Update source has no version line: $source"; return }
        $theirs = [version]$line.Matches[0].Groups[1].Value
        if ($theirs -le [version]$AppVersion) { Write-Log DEBUG "No update: master copy is $theirs, this is $AppVersion"; return }
    } catch {
        Write-Log WARN "Update check failed: $(Format-ErrorDetail $_)"
        return
    }
    $answer = [System.Windows.MessageBox]::Show($window,
        "A newer version of RDP Launcher is available: $theirs (you have $AppVersion).`n`nUpdate now? The app will restart.",
        'Update available', 'YesNo', 'Question', 'Yes')
    if ($answer -ne 'Yes') { Write-Log INFO "Update to $theirs offered and declined"; return }
    try {
        Copy-Item -LiteralPath $PSCommandPath -Destination "$PSCommandPath.bak" -Force -ErrorAction Stop
        Copy-Item -LiteralPath $source -Destination $PSCommandPath -Force -ErrorAction Stop
    } catch {
        Write-Log ERROR "Update failed: $(Format-ErrorDetail $_)"
        [System.Windows.MessageBox]::Show($window, "The update could not be installed:`n$($_.Exception.Message)`n`nYou are still on version $AppVersion.", 'Update', 'OK', 'Error') | Out-Null
        return
    }
    Write-Log INFO "Updated from $AppVersion to $theirs (backup: $PSCommandPath.bak); restarting"
    $restartArgs = @('-NoProfile', '-STA', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"")
    if ($ShowConsole) { $restartArgs += '-ShowConsole' }
    if ($DebugLog)    { $restartArgs += '-DebugLog' }
    Start-Process -FilePath (Get-Process -Id $PID).Path -ArgumentList $restartArgs
    $window.Close()
}

# -----------------------------------------------------------------------------------------
# Import-ServerCsv
# Adds servers from a CSV file to the existing list (it does not replace the list).
# Expected columns: Name, DNS, IP, Group, Notes, Type, Port, Admin,
#                   WebEnabled, WebScheme, WebPort, WebPath, Gateway, JumpHost, CertPorts,
#                   MgmtType, MgmtAddress, MgmtPort
#                   (the layout Export-ServerCsv writes; the last six are optional)
# Type can be RDP/Windows (default if blank), SSH/Linux/PuTTY, or Web/URL/Browser.
# Port, WebPort and WebPath can be blank.
# Common alternative column names are also accepted so exports from other tools work
# without editing:
#   Name  <- Name, DisplayName, Server
#   DNS   <- DNS, DNSName, Hostname, FQDN
#   IP    <- IP, IPAddress, Address
#   Type  <- Type, Protocol
# A "URL" (or "WebUrl") column with a complete link, e.g. https://esxi01.contoso.local/ui,
# is also understood: it turns the web page on and fills WebScheme, WebPort and WebPath from
# the link, and if the row has no DNS name or IP, the link's address is used for that.
# When a row's address came only from its link and the row has no Type, it is imported as
# Web only. So a plain list of web links (just Name + URL columns) imports as Web-only
# entries, while a row with its own DNS/IP keeps its type and simply gains a web page.
# If there is no name, the DNS name (or IP) is used as the name.
# Rows with neither a DNS name nor an IP are skipped; the status bar and the log say how
# many, and with -DebugLog the log lists the CSV line number of each one.
# The rows are then handed to Add-ImportedServers, which does the duplicate check and adds
# them to the list in one safe save.
# -----------------------------------------------------------------------------------------
function Import-ServerCsv {
    if (-not (Test-ListWritable)) { return }
    $dlg = New-Object Microsoft.Win32.OpenFileDialog
    $dlg.Filter = 'CSV files (*.csv)|*.csv|All files (*.*)|*.*'
    $dlg.Title  = 'Import servers (columns: Name, DNS, IP, Group, Notes, Type, Port, Admin, WebEnabled, WebScheme, WebPort, WebPath or URL)'
    if (-not $dlg.ShowDialog($window)) { return }   # user cancelled the file picker
    try {
        $rows = @(Import-Csv -Path $dlg.FileName)
        $skipped = 0; $rowNumber = 1               # row 1 is the header line
        $candidates = @()                            # rows read from the file, added after the duplicate check
        foreach ($r in $rows) {
            $rowNumber++
            # Take the first non-empty value from the list of possible column names.
            $name = @($r.Name, $r.DisplayName, $r.Server) | Where-Object { $_ } | Select-Object -First 1
            $dns  = @($r.DNS, $r.DNSName, $r.Hostname, $r.FQDN) | Where-Object { $_ } | Select-Object -First 1
            $ip   = @($r.IP, $r.IPAddress, $r.Address) | Where-Object { $_ } | Select-Object -First 1

            # Web page columns. A complete link in a URL / WebUrl column wins over the
            # separate WebScheme / WebPort / WebPath columns.
            $webOn = $r.WebEnabled; $webScheme = $r.WebScheme; $webPort = $r.WebPort; $webPath = $r.WebPath
            $link  = @($r.URL, $r.WebUrl) | Where-Object { $_ } | Select-Object -First 1
            $uri   = $null
            $addressFromLink = $false
            if ($link -and [System.Uri]::TryCreate(([string]$link).Trim(), [System.UriKind]::Absolute, [ref]$uri) -and $uri.Scheme -match '^https?$') {
                $webOn     = $true
                $webScheme = $uri.Scheme
                $webPort   = $(if ($uri.IsDefaultPort) { '' } else { [string]$uri.Port })
                $webPath   = $(if (($uri.PathAndQuery + $uri.Fragment) -eq '/') { '' } else { $uri.PathAndQuery + $uri.Fragment })
                if (-not $dns -and -not $ip) {
                    $linkHost = $uri.Host.Trim('[', ']')
                    $parsed = $null
                    if ([System.Net.IPAddress]::TryParse($linkHost, [ref]$parsed)) { $ip = $linkHost } else { $dns = $linkHost }
                    $addressFromLink = $true
                }
            } elseif ($link) {
                Write-Log DEBUG "Import: CSV line $rowNumber has a URL that is not a valid http/https link: $link"
            }

            if (-not $name) { $name = @($dns, $ip) | Where-Object { $_ } | Select-Object -First 1 }
            if (-not $name -or (-not $dns -and -not $ip)) {
                # Rows with no DNS name and no IP cannot be connected to, so they are skipped.
                $skipped++
                Write-Log DEBUG "Import: skipped CSV line $rowNumber (no DNS name or IP)"
                continue
            }
            # "Protocol" is accepted as an alternative name for the Type column.
            $type = @($r.Type, $r.Protocol) | Where-Object { $_ } | Select-Object -First 1
            if (-not $type -and $addressFromLink) { $type = 'WEB' }   # a bare web link -> Web only
            # Not added to the list yet: first every row is read, then checked for duplicates.
            $candidates += [pscustomobject]@{
                Label  = "Line $rowNumber"
                Server = (New-ServerObject $name $dns $ip $r.Group $r.Notes '' $r.Admin $type $r.Port `
                                           $webOn $webScheme $webPort $webPath '' $r.Gateway $r.JumpHost $r.CertPorts `
                                           $r.MgmtType $r.MgmtAddress $r.MgmtPort)
            }
        }

        Add-ImportedServers -Candidates $candidates -Source $dlg.FileName -SkippedNoAddress $skipped
    } catch {
        Write-Log ERROR "Import from $($dlg.FileName) failed: $(Format-ErrorDetail $_)"
        [System.Windows.MessageBox]::Show("Import failed:`n$($_.Exception.Message)", 'RDP Launcher', 'OK', 'Error') | Out-Null
    }
}

# -----------------------------------------------------------------------------------------
# Add-ImportedServers
# The last part of every import (CSV, RDCMan .rdg, Active Directory). $Candidates are the
# servers read from the source, each as @{ Label = 'Line 5' (where it came from, for
# messages); Server = a New-ServerObject }.
#   1. Duplicate check: each one is compared with the servers already in the list AND with
#      the ones before it from the same source, by name, DNS name and IP
#      (Find-DuplicateServers).
#   2. If there are duplicates, ONE question for the whole import:
#        Yes = import them anyway   No = skip them, import the rest (default)
#        Cancel = import nothing
#      Nothing is added until that question is answered.
#   3. The accepted servers are added to the LATEST list on disk in one safe save
#      (Update-ServerFile), so servers other people added meanwhile are not lost. This also
#      refreshes the list on screen and the Group drop-down.
#   4. The result is logged and shown in the status bar. $SkippedNoAddress is the number
#      of entries the caller already skipped because they had no address.
# -----------------------------------------------------------------------------------------
function Add-ImportedServers($Candidates, [string]$Source, [int]$SkippedNoAddress = 0) {
    $Candidates = @($Candidates)
    $accepted   = New-Object System.Collections.Generic.List[object]
    $duplicates = @()
    foreach ($c in $Candidates) {
        $found = @(Find-DuplicateServers -Name $c.Server.Name -DNS $c.Server.DNS -IP $c.Server.IP `
                                           -In ($state.Servers.ToArray() + $accepted.ToArray()))
        if ($found.Count -gt 0) {
            $duplicates += [pscustomobject]@{ Candidate = $c; Found = $found }
            Write-Log DEBUG ("Import: {0} '{1}' matches: {2}" -f $c.Label, $c.Server.Name,
                ((Format-DuplicateList $found) -replace "`n", ' ' -replace '\s+', ' '))
        }
        $accepted.Add($c.Server)
    }

    $skipDuplicates = $false
    if ($duplicates.Count -gt 0) {
        $examples = ($duplicates | Select-Object -First 6 | ForEach-Object {
            "  - {0}: {1}  ({2})" -f $_.Candidate.Label, $_.Candidate.Server.Name,
                (($_.Found | ForEach-Object { "$($_.Reasons -join ', ') as '$($_.Server.Name)'" }) -join '; ')
        }) -join "`n"
        if ($duplicates.Count -gt 6) { $examples += "`n  ...and $($duplicates.Count - 6) more" }
        $answer = [System.Windows.MessageBox]::Show($window,
            "$($duplicates.Count) of the $($Candidates.Count) server(s) to import have the same name, DNS name or IP address as a server already in the list (or as another one being imported):`n`n$examples`n`n" +
            "Yes = import them anyway`nNo = skip them and import the rest`nCancel = import nothing",
            'Possible duplicate servers', 'YesNoCancel', 'Warning', 'No')
        Write-Log WARN "Import: $($duplicates.Count) possible duplicate(s) in $Source; user chose $answer"
        if ($answer -eq 'Cancel') { Set-Status 'Import cancelled. Nothing was added.'; return }
        $skipDuplicates = ($answer -eq 'No')
    }

    $dupServers = @($duplicates | ForEach-Object { $_.Candidate.Server })
    $dupSkipped = 0
    $toAdd = @()
    foreach ($c in $Candidates) {
        if ($skipDuplicates -and ($dupServers -contains $c.Server)) { $dupSkipped++; continue }
        $toAdd += $c.Server
    }
    $added = $toAdd.Count
    if ($added -gt 0) {
        [void](Update-ServerFile -Description "import $added server(s)" -Change {
            param($list)
            foreach ($srv in $toAdd) { $list.Add($srv) }
            'save'
        })
    }
    Write-Log INFO "Imported $added server(s) from $Source ($SkippedNoAddress without an address skipped, $dupSkipped duplicate(s) skipped)"
    $skipText = ''
    if ($SkippedNoAddress) { $skipText += " $SkippedNoAddress skipped (no DNS name or IP)." }
    if ($dupSkipped)       { $skipText += " $dupSkipped duplicate(s) skipped." }
    Set-Status "Imported $added server(s) from $(Split-Path -Leaf $Source).$skipText"
}

# -----------------------------------------------------------------------------------------
# Import-RdgFile  (Import... > From Remote Desktop Connection Manager)
# Reads the servers from a Microsoft RDCMan file (.rdg, an XML file) - both the current
# format (<server><properties><name>...) and the older 2.2 format (<server><name>...):
#   name         -> DNS name (or IP, if it is an IP address)
#   displayName  -> Name (the DNS name / IP if there is none)
#   the group the server is in (the nearest <group>) -> Group
#   a per-server RDP port (connectionSettings/port), if set -> Port
# All entries are imported as Windows (RDP) servers. Saved credentials in the file
# (logonCredentials) are deliberately ignored - no password is ever read or stored.
# Then Add-ImportedServers does the duplicate check and saves.
# -----------------------------------------------------------------------------------------
function Import-RdgFile {
    if (-not (Test-ListWritable)) { return }
    $dlg = New-Object Microsoft.Win32.OpenFileDialog
    $dlg.Filter = 'Remote Desktop Connection Manager (*.rdg)|*.rdg|All files (*.*)|*.*'
    $dlg.Title  = 'Import servers from a Remote Desktop Connection Manager file'
    if (-not $dlg.ShowDialog($window)) { return }
    try {
        $xml = New-Object System.Xml.XmlDocument
        $xml.Load($dlg.FileName)
        $candidates = @(); $skipped = 0; $n = 0
        foreach ($node in @($xml.SelectNodes('//server'))) {
            $n++
            $props = $node.SelectSingleNode('properties')
            if (-not $props) { $props = $node }          # older format: values directly under <server>
            $address = ([string]$props.SelectSingleNode('name').InnerText).Trim()
            $display = ''
            $dispNode = $props.SelectSingleNode('displayName')
            if ($dispNode) { $display = ([string]$dispNode.InnerText).Trim() }
            if (-not $address) { $skipped++; continue }

            # The nearest group above this server.
            $group = ''
            $parent = $node.ParentNode
            while ($parent -and $parent.NodeType -eq 'Element') {
                if ($parent.LocalName -eq 'group') {
                    $gName = $parent.SelectSingleNode('properties/name')
                    if (-not $gName) { $gName = $parent.SelectSingleNode('name') }
                    if ($gName) { $group = ([string]$gName.InnerText).Trim() }
                    break
                }
                $parent = $parent.ParentNode
            }
            $port = ''
            $portNode = $node.SelectSingleNode('connectionSettings/port')
            if ($portNode -and ([string]$portNode.InnerText).Trim() -ne '3389') { $port = ([string]$portNode.InnerText).Trim() }

            $parsed = $null
            $isIp = [System.Net.IPAddress]::TryParse($address, [ref]$parsed)
            $candidates += [pscustomobject]@{
                Label  = "Entry $n"
                Server = (New-ServerObject $(if ($display) { $display } else { $address }) $(if ($isIp) { '' } else { $address }) `
                                           $(if ($isIp) { $address } else { '' }) $group '' '' $false 'RDP' $port)
            }
        }
        if ($candidates.Count -eq 0) { Set-Status "No servers were found in $(Split-Path -Leaf $dlg.FileName)."; return }
        Add-ImportedServers -Candidates $candidates -Source $dlg.FileName -SkippedNoAddress $skipped
    } catch {
        Write-Log ERROR "Import from $($dlg.FileName) failed: $(Format-ErrorDetail $_)"
        [System.Windows.MessageBox]::Show("Import failed:`n$($_.Exception.Message)", 'RDP Launcher', 'OK', 'Error') | Out-Null
    }
}

# -----------------------------------------------------------------------------------------
# ConvertTo-LdapFilterValue
# Escapes text for use inside an LDAP search filter (RFC 4515), so characters such as * ( )
# typed by the user are searched for literally instead of changing the filter.
# -----------------------------------------------------------------------------------------
function ConvertTo-LdapFilterValue([string]$Text) {
    return $Text.Replace('\', '\5c').Replace('*', '\2a').Replace('(', '\28').Replace(')', '\29').Replace([string][char]0, '\00')
}

# -----------------------------------------------------------------------------------------
# Find-AdComputers
# Searches Active Directory for computer accounts, using the Windows account running the
# app (read access to AD is normal for any domain user; nothing is changed in AD).
#   $Base          where to search, as a distinguished name, e.g.
#                  OU=Servers,DC=contoso,DC=local  (blank = the whole domain)
#   $NameContains  only computers whose name contains this text (blank = all)
#   $ServersOnly   only computers whose operating system contains "Server"
#   $SkipDisabled  leave out disabled computer accounts
# Returns objects with Name, DNS (dNSHostName), OS and Description, sorted by name. Paged
# (PageSize 500), so large domains return everything rather than stopping at 1000.
# -----------------------------------------------------------------------------------------
function Find-AdComputers([string]$Base, [string]$NameContains, [bool]$ServersOnly, [bool]$SkipDisabled) {
    $root = $(if ($Base.Trim()) { New-Object System.DirectoryServices.DirectoryEntry("LDAP://$($Base.Trim())") } else { New-Object System.DirectoryServices.DirectoryEntry })
    $filter = '(&(objectCategory=computer)'
    if ($NameContains.Trim()) { $filter += "(name=*$(ConvertTo-LdapFilterValue $NameContains.Trim())*)" }
    if ($ServersOnly)  { $filter += '(operatingSystem=*Server*)' }
    if ($SkipDisabled) { $filter += '(!(userAccountControl:1.2.840.113556.1.4.803:=2))' }   # bit 2 = disabled
    $filter += ')'
    $searcher = New-Object System.DirectoryServices.DirectorySearcher($root, $filter)
    $searcher.PageSize = 500
    foreach ($prop in 'name', 'dNSHostName', 'operatingSystem', 'description') { [void]$searcher.PropertiesToLoad.Add($prop) }
    Write-Log DEBUG "AD search: base '$Base', filter $filter"
    $found = @()
    $results = $searcher.FindAll()
    try {
        foreach ($res in $results) {
            $found += [pscustomobject]@{
                Name        = [string]($res.Properties['name'] | Select-Object -First 1)
                DNS         = [string]($res.Properties['dnshostname'] | Select-Object -First 1)
                OS          = [string]($res.Properties['operatingsystem'] | Select-Object -First 1)
                Description = [string]($res.Properties['description'] | Select-Object -First 1)
            }
        }
    } finally { $results.Dispose(); $searcher.Dispose() }
    return ,@($found | Sort-Object Name)
}

# -----------------------------------------------------------------------------------------
# Import-FromAd  (Import... > From Active Directory)
# Opens the Active Directory import window ($AdImportXaml). The search base starts as the
# whole domain of this PC (read from RootDSE). Preview runs the search (Find-AdComputers)
# and shows how many computers were found and the first names; Import adds them:
#   Name = computer name, DNS = dNSHostName (or the name), IP blank,
#   Group = the group typed in the window, Notes = operating system and AD description,
#   Type = Windows (RDP), or Linux (SSH) when the operating system is set and is not
#   Windows.
# Then Add-ImportedServers does the duplicate check and saves. Nothing in AD is changed.
# -----------------------------------------------------------------------------------------
function Import-FromAd {
    if (-not (Test-ListWritable)) { return }
    $form = New-Window $AdImportXaml
    $Ad.Window = $form.Window; $Ad.C = $form.Controls; $Ad.Found = @()
    $Ad.Window.Owner = $window
    try {
        $rootDse = New-Object System.DirectoryServices.DirectoryEntry('LDAP://RootDSE')
        $Ad.C.txtAdBase.Text = [string]$rootDse.Properties['defaultNamingContext'].Value
    } catch {
        $Ad.C.lblAdResult.Text = "This PC's domain could not be found (is it joined to a domain?). You can still type a search base."
        Write-Log WARN "AD import: RootDSE not available: $($_.Exception.Message)"
    }

    $Ad.C.btnAdPreview.add_Click({ Invoke-Safely 'Search Active Directory' {
        $Ad.Window.Cursor = [System.Windows.Input.Cursors]::Wait
        $Ad.C.lblAdResult.Text = 'Searching...'
        Update-UI
        try {
            $Ad.Found = Find-AdComputers $Ad.C.txtAdBase.Text $Ad.C.txtAdName.Text ([bool]$Ad.C.chkAdServers.IsChecked) ([bool]$Ad.C.chkAdEnabled.IsChecked)
            $names = @($Ad.Found | Select-Object -First 25 | ForEach-Object { $_.Name })
            $Ad.C.lblAdResult.Text = "$($Ad.Found.Count) computer(s) found." + $(if ($names) { "`n`n" + ($names -join ', ') + $(if ($Ad.Found.Count -gt 25) { ', ...' } else { '' }) } else { '' })
            $Ad.C.btnAdImport.IsEnabled = ($Ad.Found.Count -gt 0)
        } catch {
            $Ad.Found = @()
            $Ad.C.btnAdImport.IsEnabled = $false
            $Ad.C.lblAdResult.Text = "The search failed: $($_.Exception.Message)"
            Write-Log WARN "AD search failed: $(Format-ErrorDetail $_)"
        } finally { $Ad.Window.Cursor = $null }
    } })
    $Ad.C.btnAdImport.add_Click({ Invoke-Safely 'Import from Active Directory' {
        $group = $Ad.C.txtAdGroup.Text.Trim()
        $candidates = @()
        foreach ($pc in $Ad.Found) {
            $notes = (@($pc.OS, $pc.Description) | Where-Object { $_ }) -join ' - '
            $type = $(if ($pc.OS -and $pc.OS -notmatch 'Windows') { 'SSH' } else { 'RDP' })
            $candidates += [pscustomobject]@{
                Label  = "Computer $($pc.Name)"
                Server = (New-ServerObject $pc.Name $(if ($pc.DNS) { $pc.DNS } else { $pc.Name }) '' $group $notes '' $false $type '')
            }
        }
        $Ad.Window.Close()
        Add-ImportedServers -Candidates $candidates -Source "Active Directory ($($Ad.C.txtAdBase.Text))"
    } })
    $Ad.C.btnAdCancel.add_Click({ $Ad.Window.Close() })
    [void]$Ad.Window.ShowDialog()
}

# -----------------------------------------------------------------------------------------
# Initialize-HttpHelper
# Compiles (once per session, with Add-Type) a small C# helper, RdpLauncher.Http, used by
# the vCenter import to call vCenter's REST API. It exists because:
#   - vCenter often uses a certificate this PC does not trust (its own VMCA). Accepting it
#     must be done PER REQUEST - not for the whole app - and the "accept" check runs on a
#     .NET background thread, where PowerShell code cannot run; a compiled method can.
#   - TLS 1.2 must be allowed, which Windows PowerShell 5.1 does not always do by default.
# Send(method, url, authorization, sessionId, trustAll) returns the response body, or
# throws an error with the HTTP status. Nothing is stored.
# -----------------------------------------------------------------------------------------
function Initialize-HttpHelper {
    if ('RdpLauncher.Http' -as [type]) { return }
    Add-Type -TypeDefinition @'
using System;
using System.IO;
using System.Net;
using System.Net.Security;
using System.Security.Cryptography.X509Certificates;
namespace RdpLauncher {
    public static class Http {
        static bool AcceptAny(object sender, X509Certificate cert, X509Chain chain, SslPolicyErrors errors) { return true; }
        public static string Send(string method, string url, string authorization, string sessionId, bool trustAll) {
            ServicePointManager.SecurityProtocol |= SecurityProtocolType.Tls12;
            HttpWebRequest req = (HttpWebRequest)WebRequest.Create(url);
            req.Method = method;
            req.Timeout = 30000;
            req.Accept = "application/json";
            if (trustAll) { req.ServerCertificateValidationCallback = AcceptAny; }
            if (!String.IsNullOrEmpty(authorization)) { req.Headers["Authorization"] = authorization; }
            if (!String.IsNullOrEmpty(sessionId)) { req.Headers["vmware-api-session-id"] = sessionId; }
            if (method == "POST") { req.ContentLength = 0; }
            try {
                using (HttpWebResponse resp = (HttpWebResponse)req.GetResponse())
                using (StreamReader reader = new StreamReader(resp.GetResponseStream())) { return reader.ReadToEnd(); }
            } catch (WebException ex) {
                HttpWebResponse r = ex.Response as HttpWebResponse;
                if (r != null) { throw new Exception("HTTP " + (int)r.StatusCode + " " + r.StatusDescription + " from " + url); }
                throw;
            }
        }
    }
}
'@
}

# -----------------------------------------------------------------------------------------
# $DeviceProbe  (background work - see Start-BackgroundWork)
# Looks at ONE address for the device discovery (network scan, and "detect types" for DNS
# and DHCP results):
#   1. optionally pings it;
#   2. tries all $Ports at once (TCP connect only, nothing is sent), waiting $TimeoutMs;
#   3. if anything answered: its reverse DNS (PTR) name, and - if a web port is open - the
#      web page's certificate (subject, issuer) and the page title and Server header (one
#      "GET /" request, following one redirect on the same device), which is how
#      appliances such as iDRAC, iLO, ESXi or printers identify themselves.
# Returns Address, Alive, Ping, Open (open ports), PtrName, CertSubject, CertIssuer,
# Title, ServerHeader, WebPort, WebScheme. Get-DeviceGuess turns this into a type.
# -----------------------------------------------------------------------------------------
$DeviceProbe = {
    param([string]$Address, [int[]]$Ports, [bool]$Ping, [int]$TimeoutMs, [string]$HostName)
    $r = [pscustomobject]@{ Address = $Address; Alive = $false; Ping = $false; Open = @(); PtrName = ''; CertSubject = ''; CertIssuer = ''
                            Title = ''; ServerHeader = ''; WebPort = 0; WebScheme = '' }
    if ($Ping) {
        try { if ((New-Object System.Net.NetworkInformation.Ping).Send($Address, $TimeoutMs).Status -eq 'Success') { $r.Ping = $true } } catch { }
    }
    $tries = @{}
    foreach ($p in $Ports) {
        $client = New-Object System.Net.Sockets.TcpClient
        try { $tries[$p] = @{ Client = $client; Wait = $client.BeginConnect($Address, $p, $null, $null) } } catch { $client.Close() }
    }
    $deadline = (Get-Date).AddMilliseconds($TimeoutMs)
    $open = @()
    foreach ($p in @($tries.Keys)) {
        $t = $tries[$p]
        $left = [int][math]::Max(0, ($deadline - (Get-Date)).TotalMilliseconds)
        if ($t.Wait.AsyncWaitHandle.WaitOne($left)) { try { $t.Client.EndConnect($t.Wait); $open += $p } catch { } }
        $t.Client.Close()
    }
    $r.Open = @($open | Sort-Object)
    if ($r.Open.Count -eq 0 -and -not $r.Ping) { return $r }
    $r.Alive = $true
    try {
        $ptr = Resolve-DnsName -Name $Address -Type PTR -DnsOnly -QuickTimeout -ErrorAction Stop | Where-Object { $_.NameHost } | Select-Object -First 1
        if ($ptr) { $r.PtrName = ([string]$ptr.NameHost).TrimEnd('.') }
    } catch { }

    # One HTTP(S) request; returns the response text and, for TLS, the certificate.
    function Get-Page([string]$Target, [int]$Port, [bool]$Tls, [string]$NameForSni, [string]$Path, [int]$Timeout) {
        $out = @{ Text = ''; Subject = ''; Issuer = '' }
        $client = New-Object System.Net.Sockets.TcpClient
        try {
            $wait = $client.BeginConnect($Target, $Port, $null, $null)
            if (-not $wait.AsyncWaitHandle.WaitOne($Timeout)) { return $out }
            $client.EndConnect($wait)
            $stream = $client.GetStream(); $stream.ReadTimeout = $Timeout; $stream.WriteTimeout = $Timeout
            if ($Tls) {
                $accept = [System.Net.Security.RemoteCertificateValidationCallback] { param($s, $c, $ch, $e) $true }
                $ssl = New-Object System.Net.Security.SslStream($stream, $false, $accept)
                $ssl.AuthenticateAsClient($NameForSni, $null, [System.Security.Authentication.SslProtocols]::None, $false)
                $cert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($ssl.RemoteCertificate)
                $out.Subject = $cert.Subject; $out.Issuer = $cert.Issuer
                $stream = $ssl
            }
            $request = [System.Text.Encoding]::ASCII.GetBytes("GET $Path HTTP/1.1`r`nHost: $NameForSni`r`nUser-Agent: RDP-Launcher`r`nConnection: close`r`n`r`n")
            $stream.Write($request, 0, $request.Length)
            $buffer = New-Object byte[] 32768; $total = 0
            while ($total -lt $buffer.Length) {
                $n = 0
                try { $n = $stream.Read($buffer, $total, $buffer.Length - $total) } catch { break }
                if ($n -le 0) { break }
                $total += $n
            }
            $out.Text = [System.Text.Encoding]::UTF8.GetString($buffer, 0, $total)
        } catch { } finally { $client.Close() }
        return $out
    }

    $sni = $(if ($HostName) { $HostName } elseif ($r.PtrName) { $r.PtrName } else { $Address })
    foreach ($candidate in @(@(443, $true), @(8443, $true), @(8006, $true), @(80, $false))) {
        if ($r.Open -notcontains $candidate[0]) { continue }
        $page = Get-Page $Address $candidate[0] $candidate[1] $sni '/' 3000
        $r.WebPort = $candidate[0]; $r.WebScheme = $(if ($candidate[1]) { 'https' } else { 'http' })
        $r.CertSubject = $page.Subject; $r.CertIssuer = $page.Issuer
        $text = $page.Text
        # Follow one redirect on the same device (e.g. iDRAC sends "/" to its start page).
        if ($text -match '(?im)^Location:\s*(?:https?://[^/\s]+)?(/\S*)') {
            $again = Get-Page $Address $candidate[0] $candidate[1] $sni $Matches[1] 3000
            if ($again.Text) { $text = $text + "`n" + $again.Text }
        }
        if ($text -match '(?im)^Server:\s*(.+?)\s*$') { $r.ServerHeader = $Matches[1] }
        if ($text -match '(?is)<title[^>]*>\s*(.*?)\s*</title>') { $r.Title = ($Matches[1] -replace '\s+', ' ').Trim() }
        break
    }
    return $r
}

# -----------------------------------------------------------------------------------------
# $DnsZoneProbe / $DhcpProbe / $VcenterProbe  (background work - see Start-BackgroundWork)
# The other device discovery sources. The first two run on the DNS / DHCP server through
# PowerShell remoting (they use the DnsServer / DhcpServer PowerShell modules that are
# installed on those servers), with $Credential when given.
#   $DnsZoneProbe   the A records of a zone: Name (as in the zone), IP, Static (no
#                   timestamp = added by hand, typical for servers and appliances).
#                   Special names (@, _..., DomainDnsZones, ForestDnsZones) are skipped.
#   $DhcpProbe      every IPv4 scope's reservations (or, with $ReservedOnly off, all
#                   leases): Name, IP, Mac, Note, Scope.
#   $VcenterProbe   vCenter's REST API (vSphere 7+ "/api", or "/rest" on 6.5/6.7): signs
#                   in with the user name and password (Basic authentication over HTTPS),
#                   lists the VMs and, for each, the guest's host name, IP address and OS
#                   family from VMware Tools, then signs out. The password is only in
#                   memory for the sign-in and is never stored.
# Each returns Ok, Error and Items.
# -----------------------------------------------------------------------------------------
$DnsZoneProbe = {
    param([string]$DnsServer, [string]$Zone, $Credential)
    $read = {
        param($Zone)
        Get-DnsServerResourceRecord -ZoneName $Zone -RRType A | Where-Object {
            $_.HostName -notmatch '^(@|_.*|DomainDnsZones|ForestDnsZones)$' -and $_.HostName -notmatch '(^|\.)_'
        } | ForEach-Object {
            [pscustomobject]@{ Name = $_.HostName; IP = $_.RecordData.IPv4Address.IPAddressToString; Static = (-not $_.Timestamp) }
        }
    }
    $remote = @{ ComputerName = $DnsServer; ScriptBlock = $read; ArgumentList = @($Zone); ErrorAction = 'Stop' }
    if ($Credential) { $remote.Credential = $Credential }
    try { return [pscustomobject]@{ Ok = $true; Error = ''; Items = @(Invoke-Command @remote) } }
    catch { return [pscustomobject]@{ Ok = $false; Error = $_.Exception.Message; Items = @() } }
}
$DhcpProbe = {
    param([string]$DhcpServer, [bool]$ReservedOnly, $Credential)
    $read = {
        param($ReservedOnly)
        foreach ($scope in (Get-DhcpServerv4Scope)) {
            if ($ReservedOnly) {
                Get-DhcpServerv4Reservation -ScopeId $scope.ScopeId | ForEach-Object {
                    [pscustomobject]@{ Name = $_.Name; IP = $_.IPAddress.IPAddressToString; Mac = $_.ClientId; Note = $_.Description; Scope = $scope.Name }
                }
            } else {
                Get-DhcpServerv4Lease -ScopeId $scope.ScopeId | ForEach-Object {
                    [pscustomobject]@{ Name = $_.HostName; IP = $_.IPAddress.IPAddressToString; Mac = $_.ClientId; Note = [string]$_.AddressState; Scope = $scope.Name }
                }
            }
        }
    }
    $remote = @{ ComputerName = $DhcpServer; ScriptBlock = $read; ArgumentList = @($ReservedOnly); ErrorAction = 'Stop' }
    if ($Credential) { $remote.Credential = $Credential }
    try { return [pscustomobject]@{ Ok = $true; Error = ''; Items = @(Invoke-Command @remote) } }
    catch { return [pscustomobject]@{ Ok = $false; Error = $_.Exception.Message; Items = @() } }
}
$VcenterProbe = {
    param([string]$Server, [string]$User, [string]$Password, [bool]$TrustAll, [bool]$PoweredOnOnly)
    $base = "https://$Server"
    $auth = 'Basic ' + [Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes("${User}:$Password"))
    $Password = $null
    $items = @()
    try {
        # Sign in: vSphere 7+ first, then the older /rest API.
        $api = 'api'
        try { $token = [string]([RdpLauncher.Http]::Send('POST', "$base/api/session", $auth, '', $TrustAll) | ConvertFrom-Json) }
        catch {
            $api = 'rest'
            $token = [string](([RdpLauncher.Http]::Send('POST', "$base/rest/com/vmware/cis/session", $auth, '', $TrustAll) | ConvertFrom-Json).value)
        }
        $auth = $null
        $vmPath = $(if ($api -eq 'api') { "$base/api/vcenter/vm" } else { "$base/rest/vcenter/vm" })
        $list = [RdpLauncher.Http]::Send('GET', $vmPath, '', $token, $TrustAll) | ConvertFrom-Json
        if ($api -eq 'rest') { $list = $list.value }
        foreach ($vm in $list) {
            if ($PoweredOnOnly -and $vm.power_state -ne 'POWERED_ON') { continue }
            $guest = $null
            if ($vm.power_state -eq 'POWERED_ON') {
                try {
                    $guest = [RdpLauncher.Http]::Send('GET', "$vmPath/$($vm.vm)/guest/identity", '', $token, $TrustAll) | ConvertFrom-Json
                    if ($api -eq 'rest') { $guest = $guest.value }
                } catch { $guest = $null }   # no VMware Tools data
            }
            $items += [pscustomobject]@{
                Name = $vm.name; Power = $vm.power_state
                HostName = $(if ($guest) { [string]$guest.host_name } else { '' })
                IP = $(if ($guest) { [string]$guest.ip_address } else { '' })
                Family = $(if ($guest) { [string]$guest.family } else { '' })
                OsName = $(if ($guest -and $guest.full_name) { [string]$guest.full_name.default_message } elseif ($guest) { [string]$guest.name } else { '' })
            }
        }
        try { if ($api -eq 'api') { [void][RdpLauncher.Http]::Send('DELETE', "$base/api/session", '', $token, $TrustAll) }
              else { [void][RdpLauncher.Http]::Send('DELETE', "$base/rest/com/vmware/cis/session", '', $token, $TrustAll) } } catch { }
        return [pscustomobject]@{ Ok = $true; Error = ''; Items = $items }
    } catch {
        return [pscustomobject]@{ Ok = $false; Error = $_.Exception.Message; Items = $items }
    }
}

# -----------------------------------------------------------------------------------------
# Expand-AddressRanges
# Turns what was typed in "Addresses to scan" into a list of IPv4 addresses. Accepts, in
# any mix, separated by commas, semicolons or spaces:
#   10.0.0.0/24            a subnet (the network and broadcast addresses are skipped
#                          for /30 and larger subnets)
#   10.0.0.10-10.0.0.80    a range
#   10.0.0.10-80           a range in the last number
#   10.0.0.15              one address
# Throws a readable error for anything else, and if the total is above 4,096 addresses
# (to keep a scan to a sensible size - split bigger networks into several scans).
# -----------------------------------------------------------------------------------------
function Expand-AddressRanges([string]$Text) {
    $toNumber = { param($ip) $b = ([System.Net.IPAddress]$ip).GetAddressBytes(); [array]::Reverse($b); [int64][BitConverter]::ToUInt32($b, 0) }
    $toText   = { param([int64]$n) $b = [BitConverter]::GetBytes([uint32]$n); [array]::Reverse($b); (New-Object System.Net.IPAddress (,$b)).IPAddressToString }
    $list = New-Object System.Collections.Generic.List[string]
    foreach ($part in ($Text -split '[,;\s]+' | Where-Object { $_ })) {
        $first = $null; $last = $null
        if ($part -match '^(\d{1,3}(?:\.\d{1,3}){3})/(\d{1,2})$') {
            $bits = [int]$Matches[2]
            if ($bits -lt 16 -or $bits -gt 32) { throw "'$part': use a subnet between /16 and /32." }
            $mask = ([int64]1 -shl 32) - ([int64]1 -shl (32 - $bits))
            $net = (& $toNumber $Matches[1]) -band $mask
            $size = [int64]1 -shl (32 - $bits)
            if ($bits -le 30) { $first = $net + 1; $last = $net + $size - 2 } else { $first = $net; $last = $net + $size - 1 }
        } elseif ($part -match '^(\d{1,3}(?:\.\d{1,3}){3})-(\d{1,3}(?:\.\d{1,3}){3})$') {
            $first = & $toNumber $Matches[1]; $last = & $toNumber $Matches[2]
        } elseif ($part -match '^(\d{1,3}\.\d{1,3}\.\d{1,3}\.)(\d{1,3})-(\d{1,3})$') {
            $first = & $toNumber ($Matches[1] + $Matches[2]); $last = & $toNumber ($Matches[1] + $Matches[3])
        } elseif ($part -match '^\d{1,3}(?:\.\d{1,3}){3}$') {
            $first = & $toNumber $part; $last = $first
        } else {
            throw "'$part' is not an address, range or subnet (examples: 10.0.0.0/24, 10.0.0.10-80, 10.0.0.15)."
        }
        if ($last -lt $first) { throw "'$part': the range ends before it starts." }
        if (($list.Count + ($last - $first + 1)) -gt 4096) { throw 'That is more than 4,096 addresses. Scan smaller ranges, one after another.' }
        for ($n = $first; $n -le $last; $n++) { $list.Add((& $toText $n)) }
    }
    return ,$list
}

# -----------------------------------------------------------------------------------------
# Get-DeviceGuess
# Decides what a discovered device probably is, from a $DeviceProbe result (open ports,
# web certificate, page title, Server header). Appliances usually name themselves in
# those, so they are checked first; then the ports decide:
#   iDRAC / iLO / XClarity / IPMI   -> Management controller
#   vCenter, ESXi, Proxmox, storage / NAS, printer, UPS / PDU -> Web only
#   network device (Cisco, Fortinet, Palo Alto, Aruba...) -> Linux (SSH) if SSH is open
#   port 3389 or 5985 (WinRM) open  -> Windows (RDP)
#   port 22 open                    -> Linux (SSH)
#   a web port open                 -> Web only
#   only Telnet (23)                -> flagged "Telnet only" (not imported by default)
# Returns Type (as shown in the review list), Detected (what was recognised, and the open
# ports), MgmtType (for controllers), WebScheme and WebPort. It is a best guess - the
# type can be changed before importing.
# -----------------------------------------------------------------------------------------
function Get-DeviceGuess($Probe) {
    $blob = ("$($Probe.CertSubject) $($Probe.CertIssuer) $($Probe.Title) $($Probe.ServerHeader)").ToLowerInvariant()
    $open = @($Probe.Open)
    $ports = $(if ($open.Count) { "ports $($open -join ', ')" } else { 'answers ping only' })
    $type = ''; $what = ''; $mgmt = ''
    if     ($blob -match 'idrac|integrated dell remote')                           { $type = 'Management controller'; $mgmt = 'iDRAC'; $what = 'Dell iDRAC' }
    elseif ($blob -match '\bilo\b|integrated lights-out|default issuer \(do not trust\)') { $type = 'Management controller'; $mgmt = 'iLO'; $what = 'HPE iLO' }
    elseif ($blob -match 'xclarity|\bimm2?\b|\bxcc\b')                              { $type = 'Management controller'; $mgmt = 'XClarity'; $what = 'Lenovo XClarity' }
    elseif ($blob -match '\bipmi\b|\bbmc\b|supermicro')                            { $type = 'Management controller'; $mgmt = 'IPMI / BMC'; $what = 'IPMI / BMC' }
    elseif ($blob -match 'vcenter|vsphere client|vmware vsphere')                  { $type = 'Web only'; $what = 'VMware vCenter' }
    elseif ($blob -match 'esxi|vmware host client')                                { $type = 'Web only'; $what = 'VMware ESXi' }
    elseif ($blob -match 'proxmox' -or $open -contains 8006)                       { $type = 'Web only'; $what = 'Proxmox VE' }
    elseif ($blob -match 'synology|qnap|netapp|nimble|pure storage|purity|powerstore|unisphere|isilon|truenas|nutanix') { $type = 'Web only'; $what = 'Storage / NAS' }
    elseif ($open -contains 9100 -or $blob -match 'printer|laserjet|xerox|ricoh|kyocera|lexmark|konica|brother|canon') { $type = 'Web only'; $what = 'Printer' }
    elseif ($blob -match '\bapc\b|network management card|eaton|\bups\b|\bpdu\b|vertiv|liebert|raritan|servertech|cyberpower') { $type = 'Web only'; $what = 'UPS / PDU' }
    elseif ($blob -match 'fortigate|fortinet|palo alto|pan-os|sonicwall|cisco|aruba|juniper|meraki|ubiquiti|unifi|mikrotik|netgear|procurve|f5 networks|big-ip|watchguard|sophos') {
        $type = $(if ($open -contains 22) { 'Linux (SSH)' } else { 'Web only' }); $what = 'Network device'
    }
    elseif ($open -contains 3389)                                                  { $type = 'Windows (RDP)'; $what = 'Windows' }
    elseif ($open -contains 5985)                                                  { $type = 'Windows (RDP)'; $what = 'Windows (WinRM, no RDP)' }
    elseif ($open -contains 22)                                                    { $type = 'Linux (SSH)'; $what = 'SSH' }
    elseif ($Probe.WebPort)                                                        { $type = 'Web only'; $what = 'Web device' }
    elseif ($open -contains 23)                                                    { $type = 'Telnet only'; $what = 'Telnet only (not a connection type here)' }
    else                                                                           { $type = 'Unknown'; $what = 'Unknown' }
    $detail = $what
    if ($Probe.Title) { $detail += " - '$($Probe.Title)'" }
    return [pscustomobject]@{ Type = $type; Detected = "$detail ($ports)"; MgmtType = $mgmt; WebScheme = $Probe.WebScheme; WebPort = $Probe.WebPort }
}

# -----------------------------------------------------------------------------------------
# Get-ControllerBaseName
# The server name a management controller's name points to, e.g. "server01-idrac",
# "server01_ilo", "idrac-server01", "server01-mgmt" or "server01.oob" all give
# "server01". Returns '' if the name does not follow such a pattern. Used to attach a
# discovered iDRAC / iLO to its server (Update-DiscoveryAttach).
# -----------------------------------------------------------------------------------------
function Get-ControllerBaseName([string]$Name) {
    $short = ($Name -split '\.')[0]
    $words = 'idrac|drac|ilo|imm|xcc|bmc|ipmi|mgmt|mgt|oob|rmm|ipmi'
    if ($short -match "^(.+?)[-_]?($words)\d*$") { return $Matches[1] }
    if ($short -match "^($words)\d*[-_](.+)$") { return $Matches[2] }
    return ''
}

# The ports the device discovery checks, and the types that can be chosen in its review
# list (see Show-DiscoverWindow).
$DiscoverPorts = [int[]]@(22, 23, 80, 443, 636, 3389, 5985, 8006, 8443, 9100)
$DiscoverTypes = @('Windows (RDP)', 'Linux (SSH)', 'Web only', 'Management controller')

# -----------------------------------------------------------------------------------------
# Discover devices window: Show-DiscoverWindow and its helpers
# Opened from Import... > "Discover devices". Finds servers and equipment from one of four
# sources and lists them for review; nothing is added until "Import selected".
#   Network scan  Expand-AddressRanges, then $DeviceProbe for every address in the
#                 background (16 at a time). Only addresses where something answered are
#                 listed. Note: security tools may report this as a port scan - check it
#                 is allowed on your network first. Only TCP connections are attempted
#                 (and ping if ticked); nothing is sent to an open port except, on web
#                 ports, one "GET /" request.
#   DNS zone      $DnsZoneProbe on the DNS server (WinRM); optionally only static records.
#   DHCP          $DhcpProbe on the DHCP server (WinRM); reservations, or all leases.
#   vCenter       $VcenterProbe (REST API). Asks for the vCenter account every time.
# DNS and DHCP results can then be probed ("Detect device types") with $DeviceProbe.
# The review list (one row per address, see Add-DiscoveryRow) shows: whether it is already
# in your server list (same name, DNS name or IP - Find-DuplicateServers), name, DNS name,
# IP, the guessed type, what was detected, and for management controllers the server they
# belong to (Update-DiscoveryAttach). New devices are pre-selected.
# Import selected (Import-DiscoveredDevices):
#   - devices not in the list are added (with the group typed, and a note saying where they
#     were found) through Add-ImportedServers - duplicate check, one safe save;
#   - management controllers whose server was found are stored ON that server
#     (MgmtType / MgmtAddress) instead of as separate entries - for existing servers in
#     one more safe save, and only if the server has no controller yet;
#   - rows already in the list, and "Telnet only" / "Unknown" rows, are skipped.
# The window refreshes at most once a second while results arrive.
# -----------------------------------------------------------------------------------------
function Show-DiscoverWindow {
    if ($Disc.Window -and $Disc.Window.IsVisible) { [void]$Disc.Window.Activate(); return }
    $w = New-Window $DiscoverXaml
    $Disc.Window = $w.Window; $Disc.C = $w.Controls
    $Disc.Rows = New-Object System.Collections.Generic.List[object]; $Disc.Pending = 0; $Disc.Source = ''
    $Disc.Window.Owner = $window
    $c = $Disc.C
    $c.cbDiscSource.ItemsSource = @('Network scan', 'DNS zone', 'DHCP reservations and leases', 'vCenter inventory')
    $c.cbDiscSource.SelectedIndex = 0
    $c.cbDiscType.ItemsSource = $DiscoverTypes; $c.cbDiscType.SelectedIndex = 0
    # Sensible starting values: this PC's domain for DNS, a domain controller as DNS server,
    # the first DHCP server registered in Active Directory.
    try {
        $domain = [System.DirectoryServices.ActiveDirectory.Domain]::GetCurrentDomain()
        $c.txtDnsZone.Text = $domain.Name
        $c.txtDnsServer.Text = $domain.FindDomainController().Name
    } catch { }
    try {
        $rootDse = New-Object System.DirectoryServices.DirectoryEntry('LDAP://RootDSE')
        $configNc = [string]$rootDse.Properties['configurationNamingContext'].Value
        $base = New-Object System.DirectoryServices.DirectoryEntry("LDAP://CN=NetServices,CN=Services,$configNc")
        $searcher = New-Object System.DirectoryServices.DirectorySearcher($base, '(objectClass=dHCPClass)')
        [void]$searcher.PropertiesToLoad.Add('cn')
        $found = @(); foreach ($res in $searcher.FindAll()) { $n = [string]($res.Properties['cn'] | Select-Object -First 1); if ($n -and $n -ne 'DhcpRoot') { $found += $n } }
        if ($found) { $c.txtDhcpServer.Text = $found[0]; $c.txtDhcpServer.ToolTip = "DHCP servers in Active Directory: $($found -join ', ')" }
    } catch { }

    $Disc.RefreshTimer = New-Object System.Windows.Threading.DispatcherTimer
    $Disc.RefreshTimer.Interval = [TimeSpan]::FromMilliseconds(1000)
    $Disc.RefreshTimer.add_Tick({ $Disc.RefreshTimer.Stop(); try { Update-DiscoveryList } catch { Write-Log WARN "Discovery refresh failed: $(Format-ErrorDetail $_)" } })
    $c.cbDiscSource.add_SelectionChanged({
        $i = $Disc.C.cbDiscSource.SelectedIndex
        $Disc.C.pnlScan.Visibility    = $(if ($i -eq 0) { 'Visible' } else { 'Collapsed' })
        $Disc.C.pnlDnsZone.Visibility = $(if ($i -eq 1) { 'Visible' } else { 'Collapsed' })
        $Disc.C.pnlDhcp.Visibility    = $(if ($i -eq 2) { 'Visible' } else { 'Collapsed' })
        $Disc.C.pnlVcenter.Visibility = $(if ($i -eq 3) { 'Visible' } else { 'Collapsed' })
        $Disc.C.chkDiscProbe.Visibility = $(if ($i -in 1, 2) { 'Visible' } else { 'Collapsed' })
    })
    $c.btnDiscFind.add_Click({ Invoke-Safely 'Discover devices' { Start-Discovery } })
    $c.btnDiscSelectNew.add_Click({ Invoke-Safely 'Select new devices' { Select-NewDiscoveryRows } })
    $c.btnDiscSetType.add_Click({ Invoke-Safely 'Set type' {
        $t = [string]$Disc.C.cbDiscType.SelectedItem
        foreach ($row in @($Disc.C.gridDisc.SelectedItems)) { $row.Type = $t; if ($t -ne 'Management controller') { $row.MgmtType = '' } elseif (-not $row.MgmtType) { $row.MgmtType = 'Other' } }
        Update-DiscoveryAttach
        $Disc.C.gridDisc.Items.Refresh()
    } })
    $c.btnDiscImport.add_Click({ Invoke-Safely 'Import discovered devices' { Import-DiscoveredDevices } })
    $c.btnDiscClose.add_Click({ $Disc.Window.Close() })
    $c.gridDisc.add_SelectionChanged({ $Disc.C.btnDiscImport.Content = "Import selected ($($Disc.C.gridDisc.SelectedItems.Count))" })
    $Disc.Window.add_Closed({ $Disc.RefreshTimer.Stop(); $Disc.Window = $null; $Disc.Rows = $null })
    $Disc.Window.Show()
}

# (Start-Discovery - see the comment block above Show-DiscoverWindow.) Runs the chosen source.
function Start-Discovery {
    if ($Disc.Pending -gt 0) { $Disc.C.lblDiscSummary.Text = 'Still busy with the last search - wait for it to finish.'; return }
    $c = $Disc.C
    $Disc.Rows.Clear(); $c.gridDisc.ItemsSource = $null
    $Disc.Source = [string]$c.cbDiscSource.SelectedItem
    switch ($c.cbDiscSource.SelectedIndex) {
        0 {
            try { $addresses = Expand-AddressRanges $c.txtScanRanges.Text } catch { $c.lblDiscSummary.Text = $_.Exception.Message; return }
            if ($addresses.Count -eq 0) { $c.lblDiscSummary.Text = 'Type the addresses to scan.'; return }
            $answer = [System.Windows.MessageBox]::Show($Disc.Window,
                "Scan $($addresses.Count) address(es) on ports $($DiscoverPorts -join ', ')?`n`nSecurity tools (EDR, IDS, firewalls) may report this as a port scan from this PC. Make sure scanning is allowed on this network.",
                'Network scan', 'YesNo', 'Warning', 'No')
            if ($answer -ne 'Yes') { return }
            Write-Log INFO "Network scan of $($addresses.Count) address(es) ($($c.txtScanRanges.Text.Trim())) on ports $($DiscoverPorts -join ', ')"
            Start-DeviceProbes $addresses.ToArray() @{} ([bool]$c.chkScanPing.IsChecked) $true
        }
        1 {
            $server = $c.txtDnsServer.Text.Trim(); $zone = $c.txtDnsZone.Text.Trim()
            if (-not $server -or -not $zone) { $c.lblDiscSummary.Text = 'Type the DNS server and the zone.'; return }
            $login = Get-ToolCredential $null "Account to read DNS zone $zone on ${server}:"
            if ($login.Cancelled) { return }
            Write-Log INFO "Discovery: DNS zone $zone on $server"
            Start-ListDiscovery $DnsZoneProbe @($server, $zone, $login.Credential) {
                param($Items)
                $filter = $Disc.C.txtDnsFilter.Text.Trim()
                foreach ($it in $Items) {
                    if ($Disc.C.chkDnsStatic.IsChecked -and -not $it.Static) { continue }
                    if ($filter -and $it.Name -notlike "*$filter*") { continue }
                    $fqdn = "$($it.Name).$($Disc.C.txtDnsZone.Text.Trim())"
                    Add-DiscoveryRow ($it.Name -split '\.')[0] $fqdn $it.IP '' 'not probed' '' '' 0 $(if ($it.Static) { 'static DNS record' } else { 'dynamic DNS record' })
                }
            }
        }
        2 {
            $server = $c.txtDhcpServer.Text.Trim()
            if (-not $server) { $c.lblDiscSummary.Text = 'Type the DHCP server.'; return }
            $login = Get-ToolCredential $null "Account to read DHCP on ${server}:"
            if ($login.Cancelled) { return }
            Write-Log INFO "Discovery: DHCP on $server"
            Start-ListDiscovery $DhcpProbe @($server, [bool]$c.chkDhcpReserved.IsChecked, $login.Credential) {
                param($Items)
                foreach ($it in $Items) {
                    $name = ([string]$it.Name).Trim()
                    $short = $(if ($name) { ($name -split '\.')[0] } else { $it.IP })
                    $dns = $(if ($name -match '\.') { $name } else { '' })
                    Add-DiscoveryRow $short $dns $it.IP '' 'not probed' '' '' 0 ("DHCP $($it.Scope), MAC $($it.Mac)" + $(if ($it.Note) { ", $($it.Note)" } else { '' }))
                }
            }
        }
        3 {
            $server = $c.txtVcenter.Text.Trim()
            if (-not $server) { $c.lblDiscSummary.Text = 'Type the vCenter address.'; return }
            $cred = $null
            try { $cred = Get-Credential -Message "vCenter account for $server (e.g. administrator@vsphere.local). Used only for this read and never saved." } catch { }
            if (-not $cred) { return }
            Initialize-HttpHelper
            Write-Log INFO "Discovery: vCenter $server as $($cred.UserName)"
            # The password is handed to the background read in memory and is not kept here.
            Start-ListDiscovery $VcenterProbe @($server, $cred.UserName, $cred.GetNetworkCredential().Password, [bool]$c.chkVcTrust.IsChecked, [bool]$c.chkVcPoweredOn.IsChecked) {
                param($Items)
                foreach ($it in $Items) {
                    $type = switch -Regex ([string]$it.Family) { 'WINDOWS' { 'Windows (RDP)' } 'LINUX' { 'Linux (SSH)' } default { '' } }
                    $dns = $(if ($it.HostName -match '\.') { $it.HostName } elseif ($it.HostName) { $it.HostName } else { '' })
                    $what = $(if ($it.OsName) { $it.OsName } elseif ($it.Power -ne 'POWERED_ON') { 'powered off - no guest details' } else { 'no VMware Tools details' })
                    Add-DiscoveryRow $it.Name $dns $it.IP $type $what '' '' 0 "vCenter VM ($($it.Power))"
                }
            } -NoProbe
            $cred = $null
        }
    }
}

# (Start-ListDiscovery - see the comment block above Show-DiscoverWindow.) Runs one DNS / DHCP /
# vCenter read in the background; $AddRows turns its items into rows. Then, if "Detect
# device types" is ticked (and not -NoProbe), probes every address found.
function Start-ListDiscovery($Probe, [object[]]$Arguments, [scriptblock]$AddRows, [switch]$NoProbe) {
    $Disc.Pending = 1
    $Disc.C.lblDiscSummary.Text = "Reading from $($Arguments[0])..."
    $Disc.AddRows = $AddRows; $Disc.NoProbe = [bool]$NoProbe
    Start-BackgroundWork $Probe $Arguments {
        param($Output, $Failure, $Context)
        if (-not $Disc.Window) { return }
        $Disc.Pending = 0
        $res = $null; foreach ($o in $Output) { $res = $o }
        if (-not $res -or -not $res.Ok) {
            $err = $(if ($res) { $res.Error } elseif ($Failure) { $Failure } else { 'no answer' })
            $Disc.C.lblDiscSummary.Text = "Could not read: $err"
            Write-Log WARN "Discovery ($($Disc.Source)) failed: $err"
            if (-not $res -or -not $res.Items) { return }
        }
        & $Disc.AddRows @($res.Items)
        Write-Log INFO "Discovery ($($Disc.Source)): $($Disc.Rows.Count) device(s) listed"
        if (-not $Disc.NoProbe -and $Disc.C.chkDiscProbe.IsChecked -and $Disc.Rows.Count) {
            $byIp = @{}
            foreach ($row in $Disc.Rows) { if ($row.IP) { $byIp[$row.IP] = $row } }
            Start-DeviceProbes @($byIp.Keys) $byIp $false $false
        } else {
            Complete-Discovery
        }
    } $null
}

# (Start-DeviceProbes - see the comment block above Show-DiscoverWindow.) Probes the addresses
# ($DeviceProbe). $Rows maps an address to an existing row to update (DNS / DHCP);
# with -AddNew ($true for a network scan) a row is added for every address that answers.
function Start-DeviceProbes([string[]]$Addresses, [hashtable]$Rows, [bool]$Ping, [bool]$AddNew) {
    $Disc.Pending = $Addresses.Count
    $Disc.ProbeRows = $Rows; $Disc.AddNew = $AddNew; $Disc.Total = $Addresses.Count
    $Disc.C.lblDiscSummary.Text = "Checking $($Addresses.Count) address(es)..."
    foreach ($ip in $Addresses) {
        $hostName = $(if ($Rows.ContainsKey($ip) -and $Rows[$ip].DNS) { $Rows[$ip].DNS } else { '' })
        Start-BackgroundWork $DeviceProbe @($ip, $DiscoverPorts, $Ping, 900, $hostName) {
            param($Output, $Failure, $Context)
            if (-not $Disc.Window) { return }
            $res = $null; foreach ($o in $Output) { $res = $o }
            if ($res -and $res.Alive) {
                $guess = Get-DeviceGuess $res
                if ($Disc.ProbeRows.ContainsKey($Context)) {
                    $row = $Disc.ProbeRows[$Context]
                    if (-not $row.Type -or $row.Type -eq 'Unknown') { $row.Type = $guess.Type }
                    $row.Detected = $guess.Detected; $row.MgmtType = $guess.MgmtType
                    $row.WebScheme = $guess.WebScheme; $row.WebPort = $guess.WebPort
                } elseif ($Disc.AddNew) {
                    $short = $(if ($res.PtrName) { ($res.PtrName -split '\.')[0] } else { $Context })
                    Add-DiscoveryRow $short $res.PtrName $Context $guess.Type $guess.Detected $guess.MgmtType $guess.WebScheme $guess.WebPort 'network scan'
                }
            } elseif ($Disc.ProbeRows.ContainsKey($Context)) {
                $Disc.ProbeRows[$Context].Detected = 'no answer on the checked ports'
            }
            $Disc.Pending = $Disc.Pending - 1
            if ($Disc.Pending -le 0) { Complete-Discovery }
            elseif (-not $Disc.RefreshTimer.IsEnabled) { $Disc.RefreshTimer.Start() }
        } $ip
    }
}

# (Add-DiscoveryRow - see the comment block above Show-DiscoverWindow.) Adds one device to the
# review list, unless that address is already listed; marks it if it is already in the
# server list.
function Add-DiscoveryRow([string]$Name, [string]$DNS, [string]$IP, [string]$Type, [string]$Detected, [string]$MgmtType,
                          [string]$WebScheme, [int]$WebPort, [string]$Found) {
    if ($IP) { foreach ($existing in $Disc.Rows) { if ($existing.IP -eq $IP) { return } } }
    $dup = @(Find-DuplicateServers -Name '' -DNS $DNS -IP $IP -In $state.Servers.ToArray()) | Select-Object -First 1
    $Disc.Rows.Add([pscustomobject]@{
        Key = [guid]::NewGuid().ToString()   # identifies the row (used instead of comparing row objects)
        Name = $(if ($Name) { $Name } else { $IP }); DNS = $DNS; IP = $IP
        Type = $(if ($Type) { $Type } else { 'Unknown' }); Detected = $Detected; Found = $Found
        MgmtType = $MgmtType; WebScheme = $WebScheme; WebPort = $WebPort
        InList = $(if ($dup) { $dup.Server.Name } else { '' }); ExistingId = $(if ($dup) { $dup.Server.Id } else { '' })
        AttachTo = ''; AttachId = ''; AttachRow = $null
        Color = $(if ($dup) { $CertColors.Error } else { $CertColors.Text })
    })
}

# (Update-DiscoveryAttach - see the comment block above Show-DiscoverWindow.) For every row that
# is a management controller, finds the server it belongs to by name (Get-ControllerBaseName):
# first in your server list, then among the other discovered devices.
function Update-DiscoveryAttach {
    foreach ($row in $Disc.Rows) {
        $row.AttachTo = ''; $row.AttachId = ''; $row.AttachRow = $null
        if ($row.Type -ne 'Management controller') { continue }
        $base = Get-ControllerBaseName $(if ($row.DNS) { $row.DNS } else { $row.Name })
        if (-not $base) { continue }
        $srv = @($state.Servers | Where-Object { $_.Name -eq $base -or (($_.DNS -split '\.')[0] -eq $base) }) | Select-Object -First 1
        if ($srv) { $row.AttachTo = $srv.Name; $row.AttachId = $srv.Id; continue }
        $other = @($Disc.Rows | Where-Object { $_.Type -ne 'Management controller' -and ($_.Name -eq $base -or (($_.DNS -split '\.')[0] -eq $base)) }) | Select-Object -First 1
        if ($other) { $row.AttachTo = "$($other.Name) (new)"; $row.AttachRow = $other }
    }
}

# (Update-DiscoveryList / Complete-Discovery / Select-NewDiscoveryRows - see the comment
# block above Show-DiscoverWindow.) Shows the rows (sorted by IP), the summary, and when the
# search is finished selects the new devices that can be imported.
function Update-DiscoveryList {
    if (-not $Disc.Window) { return }
    Update-DiscoveryAttach
    $sorted = New-Object System.Collections.Generic.List[object]
    $key = { $p = ([string]$_.IP).Split('.'); if ($p.Count -eq 4) { '{0:D3}{1:D3}{2:D3}{3:D3}' -f [int]$p[0], [int]$p[1], [int]$p[2], [int]$p[3] } else { "z$($_.Name)" } }
    foreach ($row in ($Disc.Rows | Sort-Object $key)) { $sorted.Add($row) }
    $Disc.C.gridDisc.ItemsSource = $sorted
    $inList = @($Disc.Rows | Where-Object { $_.InList }).Count
    $busy = $(if ($Disc.Pending -gt 0) { "  Still checking $($Disc.Pending) of $($Disc.Total)..." } else { '' })
    $Disc.C.lblDiscSummary.Text = "$($Disc.Rows.Count) device(s) found ($($Disc.Source)), $inList already in your list.$busy"
}
# (Complete-Discovery: the search has finished - final refresh, select the new devices.)
function Complete-Discovery {
    Update-DiscoveryList
    Select-NewDiscoveryRows
    Write-Log INFO "Discovery ($($Disc.Source)) finished: $($Disc.Rows.Count) device(s)"
}
# (Select-NewDiscoveryRows: selects every listed device that is not in the server list yet
# and can be imported.)
function Select-NewDiscoveryRows {
    $Disc.C.gridDisc.SelectedItems.Clear()
    foreach ($row in @($Disc.C.gridDisc.ItemsSource)) {
        if (-not $row.InList -and $row.Type -notin @('Telnet only', 'Unknown')) { [void]$Disc.C.gridDisc.SelectedItems.Add($row) }
    }
}

# (Import-DiscoveredDevices - see the comment block above Show-DiscoverWindow.)
function Import-DiscoveredDevices {
    if (-not (Test-ListWritable)) { return }
    $picked = @(); foreach ($row in $Disc.C.gridDisc.SelectedItems) { $picked += $row }
    if ($picked.Count -eq 0) { return }
    Update-DiscoveryAttach
    $group = $Disc.C.txtDiscGroup.Text.Trim()
    $when = Get-Date -Format 'yyyy-MM-dd'
    $typeCode = @{ 'Windows (RDP)' = 'RDP'; 'Linux (SSH)' = 'SSH'; 'Web only' = 'WEB'; 'Management controller' = 'WEB' }
    $candidates = @(); $byRow = @{}; $attachExisting = @{}; $skipped = 0
    $pickedKeys = @($picked | ForEach-Object { $_.Key })

    # Devices to add (not controllers that belong to a server).
    foreach ($row in $picked) {
        if ($row.InList -or $row.Type -in @('Telnet only', 'Unknown')) { $skipped++; continue }
        if ($row.Type -eq 'Management controller' -and ($row.AttachId -or ($row.AttachRow -and $pickedKeys -contains $row.AttachRow.Key))) { continue }
        $code = $typeCode[$row.Type]
        $web = ($code -eq 'WEB') -or ($row.WebPort -and $code -eq 'SSH' -and $row.Detected -match 'Network device')
        $srv = New-ServerObject $row.Name $row.DNS $row.IP $group "Found by $($Disc.Source) on ${when}: $($row.Detected)" '' $false $code '' `
                                $web $(if ($row.WebScheme) { $row.WebScheme } else { 'https' }) $(if ($row.WebPort -and $row.WebPort -notin 80, 443) { [string]$row.WebPort } else { '' }) ''
        $candidates += [pscustomobject]@{ Label = "$($row.IP) $($row.Name)"; Server = $srv }
        $byRow[$row.Key] = $srv
    }
    # Controllers: on a server being imported now, or on one already in the list.
    foreach ($row in $picked) {
        if ($row.Type -ne 'Management controller') { continue }
        $address = $(if ($row.DNS) { $row.DNS } else { $row.IP })
        $mgmtType = $(if ($row.MgmtType) { $row.MgmtType } else { 'Other' })
        if ($row.AttachRow -and $byRow.ContainsKey($row.AttachRow.Key)) {
            $target = $byRow[$row.AttachRow.Key]
            $target.MgmtType = $mgmtType; $target.MgmtAddress = $address
            Set-MgmtStatus $target ''
        } elseif ($row.AttachId) {
            $attachExisting[$row.AttachId] = @{ Type = $mgmtType; Address = $address; Name = $row.AttachTo }
        }
    }
    if ($candidates.Count) { Add-ImportedServers -Candidates $candidates -Source "device discovery ($($Disc.Source))" }
    if ($attachExisting.Count) {
        $done = @()
        [void](Update-ServerFile -Description "attach $($attachExisting.Count) management controller(s)" -Change {
            param($list)
            $count = 0
            foreach ($target in $list) {
                if (-not $attachExisting.ContainsKey($target.Id) -or $target.MgmtAddress) { continue }
                $target.MgmtType = $attachExisting[$target.Id].Type; $target.MgmtAddress = $attachExisting[$target.Id].Address
                Set-MgmtStatus $target ''
                $count = $count + 1
            }
            if ($count) { 'save' } else { 'none' }
        })
        foreach ($id in $attachExisting.Keys) { Write-Log INFO "Discovery: management controller $($attachExisting[$id].Type) $($attachExisting[$id].Address) attached to $($attachExisting[$id].Name)" }
    }
    $msg = "Added $($candidates.Count) device(s), attached $($attachExisting.Count) management controller(s) to existing servers" + $(if ($skipped) { ", skipped $skipped (already in the list, Telnet only or unknown)" } else { '' }) + '.'
    Write-Log INFO "Discovery import: $msg"
    $Disc.C.lblDiscSummary.Text = $msg
    # Mark what was just imported as in the list.
    foreach ($row in $Disc.Rows) {
        $dup = @(Find-DuplicateServers -Name '' -DNS $row.DNS -IP $row.IP -In $state.Servers.ToArray()) | Select-Object -First 1
        if ($dup) { $row.InList = $dup.Server.Name; $row.ExistingId = $dup.Server.Id; $row.Color = $CertColors.Error }
    }
    $Disc.C.gridDisc.Items.Refresh()
}

# -----------------------------------------------------------------------------------------
# Export-ServerCsv
# Saves the whole server list (not just the filtered view) to a CSV file, in the same
# column layout that Import-ServerCsv reads. Handy for backups or sharing a list.
# A failure (for example the file is open in Excel) is shown to the user and logged.
# -----------------------------------------------------------------------------------------
function Export-ServerCsv {
    $dlg = New-Object Microsoft.Win32.SaveFileDialog
    $dlg.Filter   = 'CSV files (*.csv)|*.csv'
    $dlg.FileName = 'rdp-servers.csv'
    if (-not $dlg.ShowDialog($window)) { return }   # user cancelled
    try {
        # -ErrorAction Stop makes sure any failure (most often: the file is open in Excel,
        # which locks it) jumps to the catch block instead of being missed.
        $state.Servers | Select-Object Name, DNS, IP, Group, Notes, Type, Port, Admin, WebEnabled, WebScheme, WebPort, WebPath, Gateway, JumpHost, CertPorts, MgmtType, MgmtAddress, MgmtPort |
            Export-Csv -Path $dlg.FileName -NoTypeInformation -Encoding UTF8 -ErrorAction Stop
        Write-Log INFO "Exported $($state.Servers.Count) server(s) to $($dlg.FileName)"
        Set-Status "Exported $($state.Servers.Count) server(s)."
    } catch {
        Write-Log ERROR "Export to $($dlg.FileName) failed: $(Format-ErrorDetail $_)"
        [System.Windows.MessageBox]::Show(
            "Export failed:`n$($_.Exception.Message)`n`nIf the file is open in Excel, close it and try again.",
            'RDP Launcher', 'OK', 'Error') | Out-Null
    }
}

# -----------------------------------------------------------------------------------------
# Tray icon and global hotkey
#   $Tray      the notification-area (system tray) icon, or $null when turned off.
#   $HotKey    the global hotkey listener (a small C# helper, see Initialize-HotKeyType),
#              or $null when there is no hotkey.
# Show-MainWindow brings the window back from the tray (or from minimized) and to the
# front. The global hotkey calls Show-QuickConnect: the window, with the cursor in the
# search box and its text selected, so you can type a server and press Enter at once.
# -----------------------------------------------------------------------------------------
$Tray = $null
$HotKey = $null
# (Show-MainWindow - see the comment block above $Tray.) Setting Topmost on and off again
# is the usual trick to make sure the window really comes to the front.
function Show-MainWindow {
    $window.Show()
    if ($window.WindowState -eq 'Minimized') { $window.WindowState = $state.LastWindowState }
    [void]$window.Activate()
    $window.Topmost = $true
    $window.Topmost = $false
}
# (Show-QuickConnect - see the comment block above $Tray.)
function Show-QuickConnect {
    Show-MainWindow
    [void]$ui.txtSearch.Focus()
    $ui.txtSearch.SelectAll()
}

# -----------------------------------------------------------------------------------------
# Set-TrayIcon / Update-TrayMenu / Connect-FromTray
# Set-TrayIcon shows or removes the tray icon according to Settings ("Show an icon in the
# notification area"). The icon is Remote Desktop's own (taken from mstsc.exe).
#   Double-click (or left-click) the icon: open the window.
#   Right-click: a menu, rebuilt every time it opens (Update-TrayMenu):
#     Open RDP Launcher, Quick connect..., Favorites > (your starred servers),
#     Recent > (the 10 you connected to most recently), Exit.
#   Clicking a server in Favorites or Recent connects to it straight away, with that
#   server's own settings (Connect-FromTray), without opening the window.
# The tray icon uses Windows Forms (WPF has none); its menu therefore has the standard
# Windows look rather than the dark theme. Removed (and disposed, so no "ghost" icon is
# left) when the app closes.
# -----------------------------------------------------------------------------------------
function Set-TrayIcon {
    if (-not $state.Settings.TrayIcon) {
        if ($script:Tray) { $script:Tray.Visible = $false; $script:Tray.Dispose(); $script:Tray = $null }
        return
    }
    if ($script:Tray) { return }
    Add-Type -AssemblyName System.Windows.Forms, System.Drawing
    $icon = New-Object System.Windows.Forms.NotifyIcon
    try { $icon.Icon = [System.Drawing.Icon]::ExtractAssociatedIcon((Join-Path $env:SystemRoot 'System32\mstsc.exe')) }
    catch { $icon.Icon = [System.Drawing.SystemIcons]::Application }
    $icon.Text = 'RDP Launcher'
    $icon.ContextMenuStrip = New-Object System.Windows.Forms.ContextMenuStrip
    $script:Tray = $icon
    Update-TrayMenu
    # A menu with no items does not open, so it is filled once now and rebuilt each time.
    $icon.ContextMenuStrip.add_Opening({ param($sender, $e) Invoke-Safely 'Tray menu' { Update-TrayMenu; $e.Cancel = $false } })
    $icon.add_MouseClick({
        param($sender, $e)
        if ($e.Button -eq [System.Windows.Forms.MouseButtons]::Left) { Invoke-Safely 'Open from tray' { Show-MainWindow } }
    })
    $icon.Visible = $true
    Write-Log DEBUG 'Tray icon shown'
}
# (Update-TrayMenu - see the comment block above Set-TrayIcon.)
function Update-TrayMenu {
    $menu = $script:Tray.ContextMenuStrip
    $menu.Items.Clear()
    $open = $menu.Items.Add('Open RDP Launcher')
    $open.Font = New-Object System.Drawing.Font($open.Font, [System.Drawing.FontStyle]::Bold)
    $open.add_Click({ Invoke-Safely 'Open from tray' { Show-MainWindow } })
    $quick = $menu.Items.Add('Quick connect...' + $(if ($state.Settings.HotKey) { "   ($($state.Settings.HotKey))" } else { '' }))
    $quick.add_Click({ Invoke-Safely 'Quick connect from tray' { Show-QuickConnect } })
    [void]$menu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator))

    $lists = @(
        @('Favorites', @($state.Servers | Where-Object { $_.IsFavorite } | Sort-Object Name | Select-Object -First 30)),
        @('Recent',    @($state.Servers | Where-Object { $_.LastConnected } | Sort-Object LastConnected -Descending | Select-Object -First 10))
    )
    foreach ($list in $lists) {
        $sub = New-Object System.Windows.Forms.ToolStripMenuItem($list[0])
        foreach ($srv in $list[1]) {
            $item = $sub.DropDownItems.Add($srv.Name)
            $item.Tag = $srv.Id
            $item.ToolTipText = (@($srv.DNS, $srv.IP) | Where-Object { $_ }) -join '  '
            $item.add_Click({ param($sender, $e) Invoke-Safely 'Connect from tray' { Connect-FromTray $sender.Tag } })
        }
        if ($sub.DropDownItems.Count -eq 0) { $none = $sub.DropDownItems.Add('(none yet)'); $none.Enabled = $false }
        [void]$menu.Items.Add($sub)
    }
    [void]$menu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator))
    $exit = $menu.Items.Add('Exit')
    $exit.add_Click({ Invoke-Safely 'Exit from tray' { $window.Close() } })
}
# (Connect-FromTray - see the comment block above Set-TrayIcon.)
function Connect-FromTray([string]$Id) {
    $srv = @($state.Servers | Where-Object { $_.Id -eq $Id }) | Select-Object -First 1
    if (-not $srv) { return }
    Write-Log INFO "Connect from the tray menu: $($srv.Name)"
    Connect-Server -Server $srv
}

# -----------------------------------------------------------------------------------------
# Initialize-HotKeyType / ConvertFrom-HotKeyText / Set-GlobalHotkey
# The global hotkey works in any program, not just this window. Windows only offers that
# through the RegisterHotKey function, which sends a message to a window; PowerShell
# cannot receive window messages by itself, so Initialize-HotKeyType compiles a tiny C#
# helper (RdpLauncher.HotKeyWindow, compiled once per session with Add-Type) that owns
# an invisible message window, registers the key and raises a Pressed event, which runs
# Show-QuickConnect. MOD_NOREPEAT stops holding the keys down from repeating it.
# ConvertFrom-HotKeyText reads the Settings text, e.g. "Ctrl+Alt+R", "Ctrl+Shift+F12",
# "Win+Alt+K": modifiers Ctrl, Alt, Shift, Win (at least one, unless the key is F1-F24)
# and one key: a letter, a digit or F1-F24. Returns $null if it cannot be read.
# Set-GlobalHotkey (re)registers the hotkey from Settings (blank = no hotkey). If another
# program already uses that combination, Windows refuses: this is logged as WARN and shown
# in the status bar, and the app works without the hotkey.
# -----------------------------------------------------------------------------------------
function Initialize-HotKeyType {
    if ('RdpLauncher.HotKeyWindow' -as [type]) { return }
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -ReferencedAssemblies System.Windows.Forms -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using System.Windows.Forms;
namespace RdpLauncher {
    public class HotKeyWindow : NativeWindow, IDisposable {
        [DllImport("user32.dll", SetLastError = true)] static extern bool RegisterHotKey(IntPtr hWnd, int id, uint fsModifiers, uint vk);
        [DllImport("user32.dll")] static extern bool UnregisterHotKey(IntPtr hWnd, int id);
        public event EventHandler Pressed;
        private bool registered;
        public HotKeyWindow() { CreateHandle(new CreateParams()); }
        public bool Register(uint modifiers, uint key) {
            Unregister();
            registered = RegisterHotKey(Handle, 1, modifiers | 0x4000, key);   // 0x4000 = MOD_NOREPEAT
            return registered;
        }
        public void Unregister() { if (registered) { UnregisterHotKey(Handle, 1); registered = false; } }
        protected override void WndProc(ref Message m) {
            if (m.Msg == 0x0312) { EventHandler handler = Pressed; if (handler != null) handler(this, EventArgs.Empty); }   // WM_HOTKEY
            base.WndProc(ref m);
        }
        public void Dispose() { Unregister(); DestroyHandle(); }
    }
}
'@
}
# (ConvertFrom-HotKeyText - see the comment block above Initialize-HotKeyType.)
function ConvertFrom-HotKeyText([string]$Text) {
    $parts = @(($Text -split '\+') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    if ($parts.Count -eq 0) { return $null }
    $mods = 0
    foreach ($m in $parts[0..($parts.Count - 2)]) {
        if ($parts.Count -lt 2) { break }
        switch -Regex ($m) {
            '^(ctrl|control)$' { $mods = $mods -bor 2 }
            '^alt$'            { $mods = $mods -bor 1 }
            '^shift$'          { $mods = $mods -bor 4 }
            '^(win|windows)$'  { $mods = $mods -bor 8 }
            default            { return $null }
        }
    }
    $key = $parts[-1].ToUpper()
    $vk = 0
    if ($key -match '^[A-Z0-9]$')                 { $vk = [int][char]$key }
    elseif ($key -match '^F([1-9]|1[0-9]|2[0-4])$') { $vk = 0x6F + [int]$Matches[1] }   # F1 = 0x70
    else { return $null }
    if ($mods -eq 0 -and $key -notmatch '^F\d+$') { return $null }   # a plain letter would block typing
    return [pscustomobject]@{ Modifiers = [uint32]$mods; Key = [uint32]$vk }
}
# (Set-GlobalHotkey - see the comment block above Initialize-HotKeyType.)
function Set-GlobalHotkey {
    if ($script:HotKey) { $script:HotKey.Dispose(); $script:HotKey = $null }
    $text = ([string]$state.Settings.HotKey).Trim()
    if (-not $text) { return }
    $parsed = ConvertFrom-HotKeyText $text
    if (-not $parsed) { Write-Log WARN "Global hotkey '$text' is not valid; no hotkey is active"; return }
    try {
        Initialize-HotKeyType
        $hk = New-Object RdpLauncher.HotKeyWindow
        if ($hk.Register($parsed.Modifiers, $parsed.Key)) {
            $hk.add_Pressed({ Invoke-Safely 'Global hotkey' { Show-QuickConnect } })
            $script:HotKey = $hk
            Write-Log INFO "Global hotkey $text is active"
        } else {
            $hk.Dispose()
            Write-Log WARN "Global hotkey $text could not be registered (another program probably uses it)"
            Set-Status "The hotkey $text is already used by another program. Choose another one in Settings."
        }
    } catch {
        Write-Log WARN "Global hotkey could not be set up: $(Format-ErrorDetail $_)"
    }
}

# -----------------------------------------------------------------------------------------
# Columns of the server list: moving, hiding and showing them
#   $ColumnLabels        the name of each column in the column menu, by key
#                        (SortMemberPath). The status dot and star have no header text.
#   $FixedColumns        the columns that always stay first, in this order (they cannot be
#                        dragged; Set-FixedColumns puts them back if another column is
#                        dropped in front of them).
#   $AlwaysShownColumns  columns that cannot be hidden (NAME - a row needs a name).
#   $DefaultColumnLayout the original order and widths, recorded at start-up before the
#                        saved layout is applied, for "Reset columns".
# Get-GridColumn returns the column with a given key.
# Update-ColumnMenu builds the header right-click menu each time it opens: one entry per
# column in the order they are shown, ticked when visible; clicking an entry shows or
# hides that column straight away (the menu stays open so several can be changed). Then
# "Expand all groups" / "Collapse all groups" (Groups view only), "Reset columns"
# (original order, widths, all shown) and a reminder that headers can be dragged. The layout is saved when the app closes (Save-WindowLayout).
# -----------------------------------------------------------------------------------------
$ColumnLabels = @{
    Status = 'Status dot'; IsFavorite = 'Favorite star'; Name = 'Name'; DNS = 'DNS name'; IP = 'IP address'
    Group = 'Group'; Type = 'Type'; CertSort = 'Certificate'; MgmtText = 'Management controller'; LastConnected = 'Last connected'; Notes = 'Notes'
}
$FixedColumns       = @('Status', 'IsFavorite', 'Name')
$AlwaysShownColumns = @('Name')
$DefaultColumnLayout = @()
# (Get-GridColumn - see the comment block above $ColumnLabels.)
function Get-GridColumn([string]$Key) {
    foreach ($col in $ui.gridServers.Columns) { if ($col.SortMemberPath -eq $Key) { return $col } }
    return $null
}
# Set-FixedColumns: puts the status dot, star and NAME back at positions 0, 1 and 2.
function Set-FixedColumns {
    for ($i = 0; $i -lt $FixedColumns.Count; $i++) {
        $col = Get-GridColumn $FixedColumns[$i]
        if ($col -and $col.DisplayIndex -ne $i) { $col.DisplayIndex = $i }
    }
}
# (Update-ColumnMenu - see the comment block above $ColumnLabels.)
function Update-ColumnMenu {
    $menu = $ui.ctxColumns
    $menu.Items.Clear()
    foreach ($col in @($ui.gridServers.Columns | Sort-Object DisplayIndex)) {
        $key = $col.SortMemberPath
        $item = New-Object System.Windows.Controls.MenuItem
        $item.Header      = $(if ($ColumnLabels.ContainsKey($key)) { $ColumnLabels[$key] } else { $key })
        $item.IsCheckable = $true
        $item.IsChecked   = ($col.Visibility -eq 'Visible')
        $item.IsEnabled   = ($AlwaysShownColumns -notcontains $key)
        $item.Tag         = $key
        $item.add_Click({
            param($sender, $e)
            Invoke-Safely 'Show or hide column' {
                $col = Get-GridColumn $sender.Tag
                $col.Visibility = $(if ($sender.IsChecked) { 'Visible' } else { 'Collapsed' })
                Write-Log DEBUG "Column $($sender.Tag) $(if ($sender.IsChecked) { 'shown' } else { 'hidden' })"
            }
        })
        [void]$menu.Items.Add($item)
    }
    $sep = New-Object System.Windows.Controls.Separator
    $sep.Style = $menu.FindResource('ColumnMenuSep')
    [void]$menu.Items.Add($sep)
    foreach ($pair in @(@('Expand all groups', $true), @('Collapse all groups', $false))) {
        $item = New-Object System.Windows.Controls.MenuItem
        $item.Header = $pair[0]; $item.Tag = $pair[1]; $item.StaysOpenOnClick = $false
        $item.IsEnabled = [bool]$state.Settings.GroupView
        $item.add_Click({ param($sender, $e) Invoke-Safely 'Expand or collapse groups' { Set-AllGroups ([bool]$sender.Tag) } })
        [void]$menu.Items.Add($item)
    }
    $reset = New-Object System.Windows.Controls.MenuItem
    $reset.Header = 'Reset columns (original order, widths, all shown)'
    $reset.StaysOpenOnClick = $false
    $reset.add_Click({ Invoke-Safely 'Reset columns' { Reset-GridColumns } })
    [void]$menu.Items.Add($reset)
    $hint = New-Object System.Windows.Controls.MenuItem
    $hint.Header = 'Tip: drag a column header to move it'
    $hint.IsEnabled = $false
    [void]$menu.Items.Add($hint)
}
# Reset-GridColumns: "Reset columns" - every column back to its original place and width,
# all shown.
function Reset-GridColumns {
    foreach ($d in ($DefaultColumnLayout | Sort-Object Index)) {
        $col = Get-GridColumn $d.Key
        if (-not $col) { continue }
        $col.Visibility = 'Visible'
        $col.Width = $d.Width
        $col.DisplayIndex = $d.Index
    }
    Write-Log INFO 'Server list columns reset to the original layout'
    Set-Status 'Columns reset.'
}

# -----------------------------------------------------------------------------------------
# Restore-WindowLayout / Save-WindowLayout
# Remember the window between sessions (settings.json, personal):
#   - position and size (and whether it was maximised),
#   - the width of each list column (after dragging a column edge),
#   - the column the list was sorted by.
# Save-WindowLayout runs when the window closes. For a maximised window the normal
# (restored) size is saved, so un-maximising next time gives the same window.
# Restore-WindowLayout runs at start-up. The saved position is only used if the window
# would still be on a screen (e.g. not after a second monitor was unplugged); otherwise
# Windows places it as usual.
# Columns are saved by key (their SortMemberPath, e.g. DNS or CertSort), not by position,
# so moving columns, or a new version adding columns, never mixes widths up: widths as
# "key=width", the order as a list of keys, and the hidden columns as a list of keys.
# Unknown keys are ignored, and columns not in the saved order keep their place at the end.
# The status dot, star and NAME are always put back first (Set-FixedColumns) and NAME can
# never be hidden. (Before 2.3 widths were saved by position; such a value is ignored once.)
# -----------------------------------------------------------------------------------------
function Restore-WindowLayout {
    $set = $state.Settings
    try {
        if ($null -ne $set.WindowLeft -and $null -ne $set.WindowTop -and [double]$set.WindowWidth -ge 400 -and [double]$set.WindowHeight -ge 300) {
            $left = [double]$set.WindowLeft; $top = [double]$set.WindowTop
            $vsLeft = [System.Windows.SystemParameters]::VirtualScreenLeft
            $vsTop  = [System.Windows.SystemParameters]::VirtualScreenTop
            $vsRight  = $vsLeft + [System.Windows.SystemParameters]::VirtualScreenWidth
            $vsBottom = $vsTop  + [System.Windows.SystemParameters]::VirtualScreenHeight
            if ($left -ge ($vsLeft - 20) -and $top -ge ($vsTop - 20) -and ($left + 200) -le $vsRight -and ($top + 100) -le $vsBottom) {
                $window.WindowStartupLocation = 'Manual'
                $window.Left = $left; $window.Top = $top
                $window.Width = [double]$set.WindowWidth; $window.Height = [double]$set.WindowHeight
            }
        }
        if ($set.WindowMaximized) { $window.WindowState = 'Maximized' }

        foreach ($pair in ([string]$set.ColumnWidths).Split(',')) {
            if ($pair -notmatch '^(\w+)=(\d+)$') { continue }
            $col = Get-GridColumn $Matches[1]
            $w = [double]$Matches[2]
            if ($col -and $col.CanUserResize -and $w -ge 20) { $col.Width = New-Object System.Windows.Controls.DataGridLength($w) }
        }
        $position = 0
        foreach ($key in ([string]$set.ColumnOrder).Split(',')) {
            $col = Get-GridColumn $key
            if (-not $col) { continue }
            $col.DisplayIndex = [math]::Min($position, $ui.gridServers.Columns.Count - 1)
            $position = $position + 1
        }
        foreach ($key in ([string]$set.HiddenColumns).Split(',')) {
            $col = Get-GridColumn $key
            if ($col -and $AlwaysShownColumns -notcontains $key) { $col.Visibility = 'Collapsed' }
        }
        Set-FixedColumns
    } catch {
        Write-Log WARN "Could not restore the window layout (using the defaults): $(Format-ErrorDetail $_)"
    }
    $state.Sort = @{ Path = [string]$set.SortPath; Direction = [string]$set.SortDirection }
    $state.CollapsedGroups = @{}
    foreach ($g in ([string]$set.CollapsedGroups).Split('|')) { if ($g) { $state.CollapsedGroups[$g] = $true } }
    $ui.chkGroupView.IsChecked = [bool]$set.GroupView
}
# (Save-WindowLayout - see the comment block above Restore-WindowLayout.) It only updates
# $state.Settings; the caller saves the file (Save-Settings).
function Save-WindowLayout {
    $set = $state.Settings
    try {
        $bounds = $(if ($window.WindowState -eq 'Normal') { New-Object System.Windows.Rect($window.Left, $window.Top, $window.ActualWidth, $window.ActualHeight) } else { $window.RestoreBounds })
        if (-not $bounds.IsEmpty) {
            $set.WindowLeft = [int]$bounds.Left; $set.WindowTop = [int]$bounds.Top
            $set.WindowWidth = [int]$bounds.Width; $set.WindowHeight = [int]$bounds.Height
        }
        $set.WindowMaximized = ($window.WindowState -eq 'Maximized')
        $parts = @()
        foreach ($col in $ui.gridServers.Columns) {
            # A hidden column has no ActualWidth, so its set width is kept instead.
            $w = $(if ($col.Visibility -eq 'Visible') { $col.ActualWidth } else { $col.Width.DisplayValue })
            if ($w -ge 20) { $parts += "$($col.SortMemberPath)=$([int]$w)" }
        }
        $set.ColumnWidths  = $parts -join ','
        $set.ColumnOrder   = (@($ui.gridServers.Columns | Sort-Object DisplayIndex | ForEach-Object { $_.SortMemberPath }) -join ',')
        $set.HiddenColumns = (@($ui.gridServers.Columns | Where-Object { $_.Visibility -ne 'Visible' } | ForEach-Object { $_.SortMemberPath }) -join ',')
        $set.CollapsedGroups = (@($state.CollapsedGroups.Keys) -join '|')
        $set.SortPath = [string]$state.Sort.Path
        $set.SortDirection = [string]$state.Sort.Direction
    } catch {
        Write-Log WARN "Could not save the window layout: $(Format-ErrorDetail $_)"
    }
}

# =========================================================================================
# 7. EVENT WIRING - connect buttons, keys and clicks to the functions above
# =========================================================================================
# add_Click, add_TextChanged, etc. register a PowerShell script block to run when that
# event happens. Handlers that need event details declare param($sender, $e), where
# $sender is the control and $e holds details such as which key was pressed.

# Nearly every handler runs its code through Invoke-Safely (section 6), so an unexpected
# error is logged and shown instead of silently doing nothing. The few exceptions are
# one-line handlers that cannot realistically fail, and the WPF safety net at the end. The first argument is the short name
# of the action used in the log and in the error message.

# Toolbar, header and Connect buttons
$ui.btnAdd.add_Click({     Invoke-Safely 'Add server'      { Add-Server } })
$ui.btnEdit.add_Click({    Invoke-Safely 'Edit server'     { Edit-Server } })
$ui.btnRemove.add_Click({  Invoke-Safely 'Remove server'   { Remove-Server } })
$ui.btnCheck.add_Click({   Invoke-Safely 'Check status'    { Start-StatusCheck } })
$ui.btnRefresh.add_Click({ Invoke-Safely 'Refresh'         { Sync-ServerList -Manual } })
# Import... opens its small menu just below the button (entries wired further down).
$ui.btnImport.add_Click({  Invoke-Safely 'Import menu'     {
    $ui.ctxImport.PlacementTarget = $ui.btnImport
    $ui.ctxImport.Placement = [System.Windows.Controls.Primitives.PlacementMode]::Bottom
    $ui.ctxImport.IsOpen = $true
} })
$ui.mnuImportCsv.add_Click({ Invoke-Safely 'Import CSV'  { Import-ServerCsv } })
$ui.mnuImportRdg.add_Click({ Invoke-Safely 'Import RDCMan file' { Import-RdgFile } })
$ui.mnuImportAd.add_Click({  Invoke-Safely 'Import from Active Directory' { Import-FromAd } })
$ui.mnuDiscover.add_Click({  Invoke-Safely 'Discover devices' { Show-DiscoverWindow } })
$ui.btnExport.add_Click({  Invoke-Safely 'Export CSV'      { Export-ServerCsv } })
$ui.btnConnect.add_Click({ Invoke-Safely 'Connect'         { Connect-Selected } })

# Web page section of the connection panel: Open button, Copy link button, and the link
# text itself (clicking it opens the page, like a link in a browser).
$ui.btnOpenWeb.add_Click({ Invoke-Safely 'Open web page'   { Open-WebPage } })
$ui.btnCopyUrl.add_Click({ Invoke-Safely 'Copy web link'   { Copy-ToClipboard (Get-WebUrl (Get-Selected)) 'web link' } })
$ui.txtWebUrl.add_MouseLeftButtonUp({ Invoke-Safely 'Open web page' { Open-WebPage } })

# Right-click menu entries (see the DataGrid.ContextMenu XAML and Update-ContextMenu).
$ui.mnuConnect.add_Click({ Invoke-Safely 'Connect'         { Connect-Selected } })
$ui.mnuOpenWeb.add_Click({ Invoke-Safely 'Open web page'   { Open-WebPage } })
$ui.mnuWinScp.add_Click({  Invoke-Safely 'Open WinSCP'     { Open-WinScp } })
$ui.mnuMgmtWeb.add_Click({ Invoke-Safely 'Open management controller' { Open-MgmtPage } })
$ui.mnuMgmtSsh.add_Click({ Invoke-Safely 'SSH to management controller' { Connect-MgmtSsh } })
$ui.mnuFavorite.add_Click({ Invoke-Safely 'Favorite'     { Switch-Favorite (Get-SelectedServers); Update-Grid } })
$ui.mnuShare.add_Click({    Invoke-Safely 'Browse C$ share'     { Invoke-WindowsTool 'Share' } })
$ui.mnuServices.add_Click({ Invoke-Safely 'Services'            { Show-ServicesWindow } })
$ui.mnuEvents.add_Click({   Invoke-Safely 'Event log'           { Show-EventLogWindow } })
$ui.mnuCompMgmt.add_Click({ Invoke-Safely 'Computer Management' { Invoke-WindowsTool 'CompMgmt' } })
$ui.mnuServicesClassic.add_Click({ Invoke-Safely 'Services console' { Invoke-WindowsTool 'Services' } })
$ui.mnuEventsClassic.add_Click({   Invoke-Safely 'Event Viewer'     { Invoke-WindowsTool 'Events' } })
$ui.mnuPsRemote.add_Click({ Invoke-Safely 'PowerShell session'  { Invoke-WindowsTool 'PowerShell' } })
$ui.mnuPing.add_Click({     Invoke-Safely 'Ping'                { Invoke-WindowsTool 'Ping' } })
$ui.mnuTestPort.add_Click({ Invoke-Safely 'Test a port'         { Test-ServerPort } })
$ui.mnuServerInfo.add_Click({ Invoke-Safely 'Server info'       { Get-ServerInfo } })
$ui.mnuShadow.add_Click({   Invoke-Safely 'Shadow a session'    { Show-ShadowWindow } })

# TOOLS buttons in the right-hand panel: the same actions as the right-click entries above.
# Favorite also refreshes the list (favorites move to the top) and the button's text.
$ui.btnToolMgmtWeb.add_Click({  Invoke-Safely 'Open management controller' { Open-MgmtPage } })
$ui.btnToolMgmtSsh.add_Click({  Invoke-Safely 'SSH to management controller' { Connect-MgmtSsh } })
$ui.btnToolFavorite.add_Click({ Invoke-Safely 'Favorite'       { Switch-Favorite (Get-SelectedServers); Update-Grid } })
$ui.btnToolShare.add_Click({     Invoke-Safely 'Browse C$ share' { Invoke-WindowsTool 'Share' } })
$ui.btnToolServices.add_Click({  Invoke-Safely 'Services'        { Show-ServicesWindow } })
$ui.btnToolEvents.add_Click({    Invoke-Safely 'Event log'       { Show-EventLogWindow } })
$ui.btnToolCompMgmt.add_Click({  Invoke-Safely 'Computer Management' { Invoke-WindowsTool 'CompMgmt' } })
$ui.btnToolPsRemote.add_Click({  Invoke-Safely 'PowerShell session' { Invoke-WindowsTool 'PowerShell' } })
$ui.btnToolWinScp.add_Click({    Invoke-Safely 'Open WinSCP'     { Open-WinScp } })
$ui.btnToolPing.add_Click({      Invoke-Safely 'Ping'            { Invoke-WindowsTool 'Ping' } })
$ui.btnToolTestPort.add_Click({  Invoke-Safely 'Test a port'     { Test-ServerPort } })
$ui.btnToolInfo.add_Click({      Invoke-Safely 'Server info'     { Get-ServerInfo } })
$ui.btnToolShadow.add_Click({    Invoke-Safely 'Shadow a session' { Show-ShadowWindow } })
# Server certificates: read this server's stores, and show them in the Certificates window.
$showServerCerts = { $s = Get-Selected; if ($s) { Read-ServerCertStores @($s); Show-CertReport -Filter $s.Name } }
$ui.btnToolCerts.add_Click({     Invoke-Safely 'Server certificates' { & $showServerCerts } })
$ui.mnuServerCerts.add_Click({   Invoke-Safely 'Server certificates' { & $showServerCerts } })

# Certificates window (header button).
$ui.btnCerts.add_Click({ Invoke-Safely 'Certificates' { Show-CertReport } })
# DNS check window (header button).
$ui.btnDnsCheck.add_Click({ Invoke-Safely 'DNS check' { Show-DnsCheck } })
# Health overview window (header button).
$ui.btnHealth.add_Click({ Invoke-Safely 'Health' { Show-HealthWindow } })
$ui.mnuCopyUrl.add_Click({ Invoke-Safely 'Copy web link'   { Copy-ToClipboard (Get-WebUrl (Get-Selected)) 'web link' } })
$ui.mnuCopyDns.add_Click({ Invoke-Safely 'Copy DNS name'   { Copy-ToClipboard (Get-Selected).DNS 'DNS name' } })
$ui.mnuCopyIp.add_Click({  Invoke-Safely 'Copy IP address' { Copy-ToClipboard (Get-Selected).IP 'IP address' } })
$ui.mnuEdit.add_Click({    Invoke-Safely 'Edit server'     { Edit-Server } })
$ui.mnuRemove.add_Click({  Invoke-Safely 'Remove server'   { Remove-Server } })

# Settings: choose where the server list, application log and SSH session logs are kept.
$ui.btnSettings.add_Click({ Invoke-Safely 'Settings' { Show-SettingsWindow } })

# Open log folder: opens File Explorer in the application log folder (by default
# %APPDATA%\RDPLauncher, or the folder chosen in Settings) with RDPLauncher.log selected.
# The log always exists by now, because a line is written at start-up.
$ui.btnOpenLog.add_Click({ Invoke-Safely 'Open log folder' {
    Start-Process -FilePath (Join-Path $env:SystemRoot 'explorer.exe') -ArgumentList "/select,`"$LogFile`""
} })

# Search box and the Name / DNS name / IP filters: update the placeholder text and filter
# the list as the user types. One handler is shared by all four boxes. The Update-Grid call
# is skipped while $state.Suppress is set (see Clear-Filters), which avoids rebuilding the
# list four times when all the boxes are cleared at once.
foreach ($box in $HintPairs.Keys) {
    $ui[$box].add_TextChanged({ Invoke-Safely 'Filter list' {
        Update-Hints
        if (-not $state.Suppress) { Update-Grid }
    } })
}

# Group and Type drop-downs: filter the list when a different entry is picked.
# Suppress is set while the code refills or resets them (Update-GroupFilter, Clear-Filters).
$ui.cbGroup.add_SelectionChanged({ Invoke-Safely 'Group filter' { if (-not $state.Suppress) { Update-Grid } } })
$ui.cbType.add_SelectionChanged({  Invoke-Safely 'Type filter'  { if (-not $state.Suppress) { Update-Grid } } })

# Groups switch in the filter bar: turn the Groups view on or off (saved straight away).
$ui.chkGroupView.add_Click({ Invoke-Safely 'Groups view' {
    $state.Settings.GroupView = [bool]$ui.chkGroupView.IsChecked
    Save-Settings
    Update-Grid
} })
# A group header was clicked: remember whether that group is collapsed (Set-GroupExpansion).
$groupToggled = [System.Windows.RoutedEventHandler] {
    param($sender, $e)
    try {
        $exp = $e.OriginalSource
        if ($exp -is [System.Windows.Controls.Expander] -and $exp.DataContext -is [System.Windows.Data.CollectionViewGroup]) {
            $name = [string]$exp.DataContext.Name
            if ($exp.IsExpanded) { $state.CollapsedGroups.Remove($name) } else { $state.CollapsedGroups[$name] = $true }
        }
    } catch { Write-Log WARN "Group expand/collapse: $(Format-ErrorDetail $_)" }
}
$ui.gridServers.AddHandler([System.Windows.Controls.Expander]::ExpandedEvent, $groupToggled)
$ui.gridServers.AddHandler([System.Windows.Controls.Expander]::CollapsedEvent, $groupToggled)

# Clear button at the end of the filter bar.
$ui.btnClearFilters.add_Click({ Invoke-Safely 'Clear filters' { Clear-Filters } })

# Enter in the search box = quick connect (see Invoke-QuickConnect).
$ui.txtSearch.add_PreviewKeyDown({
    param($sender, $e)
    if ($e.Key -eq 'Return' -and [System.Windows.Input.Keyboard]::Modifiers -eq 'None') {
        $e.Handled = $true
        Invoke-Safely 'Quick connect' { Invoke-QuickConnect }
    }
})

# Clicking a column header: sort by that column. The first click sorts A-Z, the second Z-A
# and the third goes back to the default order (favorites, then group, then name). The
# grid's own sorting is switched off ($e.Handled) and Set-GridSort does it instead, so the
# choice survives list rebuilds and refreshes and favorites stay on top.
$ui.gridServers.add_Sorting({
    param($sender, $e)
    Invoke-Safely 'Sort list' {
        $e.Handled = $true
        $path = $e.Column.SortMemberPath
        if (-not $path) { return }
        if ($state.Sort.Path -ne $path)               { $state.Sort = @{ Path = $path; Direction = 'Ascending' } }
        elseif ($state.Sort.Direction -eq 'Ascending') { $state.Sort = @{ Path = $path; Direction = 'Descending' } }
        else                                           { $state.Sort = @{ Path = ''; Direction = '' } }
        Set-GridSort
    }
})

# Column header menu: rebuilt each time it opens (Update-ColumnMenu). After a column has
# been dragged, Set-FixedColumns keeps the status dot, star and NAME first.
$ui.ctxColumns.add_Opened({ Invoke-Safely 'Column menu' { Update-ColumnMenu } })
$ui.gridServers.add_ColumnReordered({ Invoke-Safely 'Move column' { Set-FixedColumns } })

# Server list: keep the right-hand panel in step with the highlighted row.
$ui.gridServers.add_SelectionChanged({ Invoke-Safely 'Select server' { Update-Selection } })

# Double-click to connect.
# A double-click event fires for anywhere inside the grid, including the column headers
# (where a double-click is really two sort clicks) and the scroll bar. To avoid connecting
# by accident, walk up from the element that was clicked: connect only if we reach a
# DataGridRow, and stop if we reach a column header.
$ui.gridServers.add_MouseDoubleClick({
    param($sender, $e)
    Invoke-Safely 'Connect (double-click)' {
        # Only connect when a row (not the header or scrollbar) was double-clicked.
        $dep = $e.OriginalSource
        while ($dep -and -not ($dep -is [System.Windows.Controls.DataGridRow])) {
            if ($dep -is [System.Windows.Controls.Primitives.DataGridColumnHeader]) { return }
            $dep = [System.Windows.Media.VisualTreeHelper]::GetParent($dep)
        }
        if ($dep) { Connect-Selected }
    }
})

# Right-click on a row: select that row first, so the menu acts on the server that was
# clicked (a DataGrid does not move the selection on a right-click by itself). Same
# walk-up-the-tree idea as the double-click handler. Right-clicking a row that is already
# part of a multiple selection keeps the whole selection.
$ui.gridServers.add_PreviewMouseRightButtonDown({
    param($sender, $e)
    Invoke-Safely 'Select server (right-click)' {
        $dep = $e.OriginalSource
        while ($dep -and -not ($dep -is [System.Windows.Controls.DataGridRow])) {
            $dep = [System.Windows.Media.VisualTreeHelper]::GetParent($dep)
        }
        if ($dep -and -not $dep.IsSelected) { $ui.gridServers.SelectedItem = $dep.Item }
    }
})

# Just before the right-click menu opens: if no server is selected (e.g. right-click on the
# empty area), do not show it; otherwise set up its entries for that server.
# A right-click on a column header has its own menu (the column menu), so this handler
# leaves that alone.
$ui.gridServers.add_ContextMenuOpening({
    param($sender, $e)
    Invoke-Safely 'Right-click menu' {
        $dep = $e.OriginalSource
        while ($dep -and $dep -is [System.Windows.Media.Visual]) {
            if ($dep -is [System.Windows.Controls.Primitives.DataGridColumnHeader]) { return }
            $dep = [System.Windows.Media.VisualTreeHelper]::GetParent($dep)
        }
        if (-not (Get-Selected)) { $e.Handled = $true; return }
        Update-ContextMenu
    }
})

# Keys inside the server list: Enter connects (Connect-Selected), Delete removes the
# selected server(s). PreviewKeyDown runs before the grid's own handling, which matters
# for Enter: by default the DataGrid would move the selection down one row.
# Setting $e.Handled = $true stops the grid from also acting on the key.
$ui.gridServers.add_PreviewKeyDown({
    param($sender, $e)
    Invoke-Safely 'Server list key' {
        switch ($e.Key) {
            'Return' { $e.Handled = $true; Connect-Selected }
            'Delete' { $e.Handled = $true; Remove-Server }
        }
    }
})

# Connection panel: refresh the preview line when anything that affects it changes.
$ui.txtUser.add_TextChanged({         Invoke-Safely 'Update preview' { Update-Preview } })
$ui.txtSshUser.add_TextChanged({      Invoke-Safely 'Update preview' { Update-Preview } })

# SSH session log: the check box is saved straight away (so it applies even if the app is
# closed without connecting); the buttons change or open the log folder.
$ui.chkSshLog.add_Click({ Invoke-Safely 'SSH session log option' {
    Save-Settings
    Update-Preview
    Write-Log INFO ("SSH session logging turned {0}" -f $(if ($ui.chkSshLog.IsChecked) { 'on' } else { 'off' }))
} })
$ui.btnSshLogFolder.add_Click({ Invoke-Safely 'Change SSH log folder' { Select-SshLogFolder } })
$ui.btnOpenSshLogs.add_Click({  Invoke-Safely 'Open SSH log folder'   { Open-SshLogFolder } })
$ui.chkAdminSession.add_Click({       Invoke-Safely 'Update preview' { Update-Preview } })
$ui.rbDns.add_Checked({               Invoke-Safely 'Update preview' { Update-Preview } })
$ui.rbIp.add_Checked({                Invoke-Safely 'Update preview' { Update-Preview } })

# Width/height boxes only make sense in windowed mode, so grey them out for full screen.
# (One-line property changes, so not wrapped in Invoke-Safely.)
$ui.rbFull.add_Checked({ $ui.pnlSize.IsEnabled = $false })
$ui.rbWin.add_Checked({ $ui.pnlSize.IsEnabled = $true })

# Window-wide keyboard shortcuts (work no matter which control has focus).
#   Ctrl+F search, Ctrl+N add, Ctrl+R reload the server list, Ctrl+D star / un-star the
#   selected server(s) as favorites, F2 edit, F5 check status,
#   Ctrl+Enter open the selected server's web page. It is handled here, before the server
#   list sees the key, so that the list's own Enter handler (Connect) does not also run.
#   Esc while typing in the search box or a text filter clears that box and returns focus
#   to the server list.
$window.add_PreviewKeyDown({
    param($sender, $e)
    Invoke-Safely 'Keyboard shortcut' {
        $ctrl = ([System.Windows.Input.Keyboard]::Modifiers -band [System.Windows.Input.ModifierKeys]::Control) -ne 0
        if ($ctrl -and $e.Key -eq 'Return') { $e.Handled = $true; Open-WebPage }
        elseif ($ctrl -and $e.Key -eq 'F') { $e.Handled = $true; $ui.txtSearch.Focus() | Out-Null; $ui.txtSearch.SelectAll() }
        elseif ($ctrl -and $e.Key -eq 'N') { $e.Handled = $true; Add-Server }
        elseif ($ctrl -and $e.Key -eq 'R') { $e.Handled = $true; Sync-ServerList -Manual }
        elseif ($ctrl -and $e.Key -eq 'D') { $e.Handled = $true; Switch-Favorite (Get-SelectedServers); Update-Grid }
        elseif ($e.Key -eq 'F2') { $e.Handled = $true; Edit-Server }
        elseif ($e.Key -eq 'F5') { $e.Handled = $true; Start-StatusCheck }
        elseif ($e.Key -eq 'Escape') {
            foreach ($box in $HintPairs.Keys) {
                if ($ui[$box].IsKeyboardFocused) {
                    $e.Handled = $true
                    $ui[$box].Text = ''
                    $ui.gridServers.Focus() | Out-Null
                    break
                }
            }
        }
    }
})

# Automatic refresh. Every 10 seconds (the same tick also makes the plain-text copies of
# finished SSH transcripts, see Update-SshTranscripts), a quick check of servers.json's last-modified time
# and size (Get-FileStamp). If it differs from what this app last read or wrote, someone
# else (or another copy of the app) changed the list, so it is reloaded (Sync-ServerList).
# It does nothing while the user is busy ($state.Busy, see Invoke-Safely) or while the code
# is changing filters ($state.Suppress); the next tick catches up.
# If the file cannot be reached at all (stamp is empty, e.g. the share is offline), the
# list on screen is kept rather than being emptied.
# A DispatcherTimer is used, rather than Windows' file-change notifications, because:
#   - its ticks run on the window's own thread, which is safe for PowerShell + WPF
#     (file-change notifications arrive on a background thread, which can crash a
#     PowerShell window app), and
#   - change notifications over network shares can be missed; a simple timed check cannot.
$refreshTimer = New-Object System.Windows.Threading.DispatcherTimer
$refreshTimer.Interval = [TimeSpan]::FromSeconds(10)
$refreshTimer.add_Tick({
    # Plain-text copies of SSH transcripts for PuTTY windows that have closed.
    try { Update-SshTranscripts } catch { Write-Log WARN "SSH transcript copy failed: $(Format-ErrorDetail $_)" }
    try {
        if ($state.Busy -gt 0 -or $state.Suppress) { return }
        $stampNow = Get-FileStamp $ServersFile
        if ($stampNow -and $stampNow -ne $state.FileStamp) { Sync-ServerList }
    } catch {
        Write-Log WARN "Automatic refresh failed: $(Format-ErrorDetail $_)"
    }
})

# Saved-password clean-up timer: once a minute, remove any Remote Desktop password that
# Windows saved (e.g. because "Remember me" was ticked in the sign-in prompt of a session
# started earlier). See Clear-SavedRdpPasswords. This runs whatever the user is doing,
# because it only talks to Credential Manager and never changes the list on screen.
$passwordTimer = New-Object System.Windows.Threading.DispatcherTimer
$passwordTimer.Interval = [TimeSpan]::FromSeconds(60)
$passwordTimer.add_Tick({
    try { [void](Clear-SavedRdpPasswords 'regular check') }
    catch { Write-Log WARN "Saved-password check failed: $(Format-ErrorDetail $_)" }
})

# Status check timers (see Start-StatusCheck):
#   $checkTimer    every 200 ms while a check is running: collects results, starts more.
#   $autoCheckTimer every "AutoCheckMinutes" minutes (Settings; 0 = off): starts an
#                  automatic check of all servers, unless the user is busy or one is running.
$checkTimer = New-Object System.Windows.Threading.DispatcherTimer
$checkTimer.Interval = [TimeSpan]::FromMilliseconds(200)
$checkTimer.add_Tick({
    try { Step-StatusCheck }
    catch {
        Write-Log WARN "Status check failed: $(Format-ErrorDetail $_)"
        $checkTimer.Stop(); $state.Check = $null; $ui.btnCheck.IsEnabled = $true
    }
})
$autoCheckTimer = New-Object System.Windows.Threading.DispatcherTimer
$autoCheckTimer.add_Tick({
    try { if ($state.Busy -eq 0 -and -not $state.Check) { Start-StatusCheck -Automatic } }
    catch { Write-Log WARN "Automatic status check failed: $(Format-ErrorDetail $_)" }
})
# Set-AutoCheckTimer: applies the AutoCheckMinutes setting (at start-up and after Settings).
function Set-AutoCheckTimer {
    $autoCheckTimer.Stop()
    $minutes = [int]$state.Settings.AutoCheckMinutes
    if ($minutes -gt 0) { $autoCheckTimer.Interval = [TimeSpan]::FromMinutes($minutes); $autoCheckTimer.Start() }
}

# Background work timer (see Start-BackgroundWork): every 250 ms while work is running,
# hands finished work back to the window. It stops itself when nothing is running.
$jobTimer = New-Object System.Windows.Threading.DispatcherTimer
$jobTimer.Interval = [TimeSpan]::FromMilliseconds(250)
$jobTimer.add_Tick({
    try { Step-BackgroundWork }
    catch { Write-Log WARN "Background work check failed: $(Format-ErrorDetail $_)" }
})

# Certificate check timer: every "CertCheckHours" hours (Settings; 0 = off, the check then
# only runs at start-up and from the Certificates window).
$certTimer = New-Object System.Windows.Threading.DispatcherTimer
$certTimer.add_Tick({
    try { if (-not $state.CertCheck) { Start-CertCheck -Automatic } }
    catch { Write-Log WARN "Automatic certificate check failed: $(Format-ErrorDetail $_)" }
})
# Set-CertCheckTimer: applies the CertCheckHours setting (at start-up and after Settings).
function Set-CertCheckTimer {
    $certTimer.Stop()
    $hours = [int]$state.Settings.CertCheckHours
    if ($hours -gt 0) { $certTimer.Interval = [TimeSpan]::FromHours($hours); $certTimer.Start() }
}

# Minimizing: with "Minimizing hides the window to the tray icon" on (and the tray icon
# shown), the window is hidden instead, leaving only the tray icon; the first time in a
# session a balloon says where it went. Otherwise the state is remembered, so restoring
# from the tray goes back to a normal or maximised window.
$window.add_StateChanged({
    try {
        if ($window.WindowState -ne 'Minimized') { $state.LastWindowState = [string]$window.WindowState; return }
        if ($state.Settings.MinimizeToTray -and $Tray) {
            $window.Hide()
            if (-not $state.TrayTipShown) {
                $state.TrayTipShown = $true
                $how = $(if ($state.Settings.HotKey) { "click the icon or press $($state.Settings.HotKey)" } else { 'click the icon' })
                $Tray.ShowBalloonTip(4000, 'RDP Launcher is still running', "It is here in the notification area - $how to open it.", [System.Windows.Forms.ToolTipIcon]::Info)
            }
        }
    } catch { Write-Log WARN "Minimize to tray failed: $(Format-ErrorDetail $_)" }
})

# When the window closes: stop the timers, remove the tray icon and hotkey, remove any
# saved Remote Desktop passwords one last time, save the usernames, display preferences and window layout (Save-WindowLayout),
# and write the last line of the session to the log.
$window.add_Closing({
    $refreshTimer.Stop()
    $passwordTimer.Stop()
    $checkTimer.Stop()
    $autoCheckTimer.Stop()
    $certTimer.Stop()
    $jobTimer.Stop()
    # Remove the tray icon (otherwise it stays until the mouse passes over it) and release
    # the global hotkey.
    try { if ($Tray) { $Tray.Visible = $false; $Tray.Dispose() } } catch { }
    try { if ($HotKey) { $HotKey.Dispose() } } catch { }
    # Close the background runspaces (any work still running is abandoned).
    try { if ($JobPool) { $JobPool.Close(); $JobPool.Dispose() } } catch { }
    try { Update-SshTranscripts } catch { }
    try { [void](Clear-SavedRdpPasswords 'closing') } catch { }
    Invoke-Safely 'Save settings' { Save-WindowLayout; Save-Settings }
    Write-Log INFO '==== RDP Launcher closed'
})

# Safety net for errors that happen inside WPF itself rather than in our handlers (for
# example while drawing the window). They are logged, marked as handled so the app keeps
# running, and the status bar says where to look. No message box here, because a drawing
# error can repeat many times a second.
$window.Dispatcher.add_UnhandledException({
    param($sender, $e)
    Write-Log ERROR ("Unexpected WPF error: " + ($e.Exception.ToString() -replace '\s+', ' '))
    $e.Handled = $true
    try { Set-Status 'An unexpected error occurred. Details are in the log (Open log folder).' } catch { }
})

# =========================================================================================
# 8. START-UP - load saved data and show the window
# =========================================================================================

# Housekeeping: versions before 1.3 wrote temporary RDPLauncher_*.rdp files to %TEMP%.
# Remove any that were left behind. (Current versions do not create these files.)
Get-ChildItem -Path $env:TEMP -Filter 'RDPLauncher_*.rdp' -ErrorAction SilentlyContinue |
    Remove-Item -Force -ErrorAction SilentlyContinue

# Remove any Remote Desktop passwords Windows saved since the launcher last ran.
[void](Clear-SavedRdpPasswords 'start-up')

# Read the saved settings, the personal "last connected" history and the personal data
# (favorites, own usernames, key files) - always from %APPDATA%\RDPLauncher.
Import-Settings
Import-History
Import-PersonalData

# Use the server list folder chosen in Settings. If it is not available right now (for
# example a network share is offline), this session falls back to the default folder and
# says so; the setting itself is kept, so the next start tries the chosen folder again.
$chosenDataFolder = Get-ConfiguredFolder 'DataFolder'
if (-not (Test-SameFolder $chosenDataFolder $AppDir)) {
    if (Test-Path -LiteralPath $chosenDataFolder) {
        $ServersFile = Join-Path $chosenDataFolder 'servers.json'
    } else {
        Write-Log WARN "Server list folder '$chosenDataFolder' is not available; using $AppDir for this session"
        [System.Windows.MessageBox]::Show(
            "The server list folder is not available:`n$chosenDataFolder`n`nThis session will use the list in the default folder instead:`n$AppDir`n`nYour setting is kept; the next time the app starts it will try the chosen folder again.",
            'RDP Launcher', 'OK', 'Warning') | Out-Null
    }
}
Write-Log INFO "Server list: $ServersFile | Application log: $LogFile"

# Read the server list from the file chosen above, then check whether this user may change
# it (read-only mode, see Update-ReadOnlyState).
Import-Servers
Update-ReadOnlyState

# Put the saved settings into the connection panel.
# (Named $startSettings, not $set: PowerShell variable names ignore upper/lower case, so a
# script-level $set would be the same variable as $Set, the Settings window's data, and
# the Settings window would then write its controls into the settings. Fixed in 2.0.1.)
$startSettings = $state.Settings
$ui.txtUser.Text           = [string]$startSettings.Username
$ui.txtSshUser.Text        = [string]$startSettings.SshUsername
$ui.chkSshLog.IsChecked    = [bool]$startSettings.SshLogEnabled
$ui.txtSshLogFolder.Text   = "Saved in: $(Get-SshLogFolder)"
$ui.rbIp.IsChecked         = ($startSettings.ConnectBy -eq 'IP')
$ui.rbDns.IsChecked        = ($startSettings.ConnectBy -ne 'IP')
$ui.rbFull.IsChecked       = [bool]$startSettings.FullScreen
$ui.rbWin.IsChecked        = -not [bool]$startSettings.FullScreen
$ui.pnlSize.IsEnabled      = -not [bool]$startSettings.FullScreen
$ui.txtWidth.Text          = [string]$startSettings.Width
$ui.txtHeight.Text         = [string]$startSettings.Height
$ui.chkMulti.IsChecked     = [bool]$startSettings.MultiMonitor

# Remember the original column layout (for "Reset columns"), then put the window, columns
# (widths, order, hidden ones) and sort back the way they were last time.
$DefaultColumnLayout = @($ui.gridServers.Columns | ForEach-Object {
    [pscustomobject]@{ Key = $_.SortMemberPath; Index = $_.DisplayIndex; Width = $_.Width }
})
Restore-WindowLayout

# Fill the filter drop-downs. Suppress stops their SelectionChanged handlers from rebuilding
# the list during set-up; it is built once below.
$state.Suppress = $true
$ui.cbType.ItemsSource   = $TypeFilters
$ui.cbType.SelectedIndex = 0
$state.Suppress = $false
Update-GroupFilter
Update-Hints

# Fill the server list, and once the window is drawn put keyboard focus on the list so the
# arrow keys and Enter work straight away.
Update-Grid
# Once the window is on screen: focus the list, offer an update if the master copy is
# newer (Test-ScriptUpdate), and run the first automatic status and certificate checks.
$window.add_ContentRendered({
    $ui.gridServers.Focus() | Out-Null
    Invoke-Safely 'Update check' { Test-ScriptUpdate }
    if ([int]$state.Settings.AutoCheckMinutes -gt 0) { Invoke-Safely 'Status check' { Start-StatusCheck -Automatic } }
    Invoke-Safely 'Certificate check' { Start-CertCheck -Automatic }
})
Write-Log DEBUG "Window ready: $($state.Servers.Count) server(s) shown"

# Start checking for changes made by others (see the refresh timer in section 7), the
# once-a-minute saved-password clean-up and the automatic status check.
$refreshTimer.Start()
$passwordTimer.Start()
Set-AutoCheckTimer
Set-CertCheckTimer

# Tray icon and global hotkey (Settings). Problems are logged and never stop the app.
try { Set-TrayIcon } catch { Write-Log WARN "Tray icon could not be shown: $(Format-ErrorDetail $_)" }
Set-GlobalHotkey

# SSH transcript housekeeping: delete old ones, make missing plain-text copies.
try { Update-SshTranscripts -Startup } catch { Write-Log WARN "SSH transcript housekeeping failed: $(Format-ErrorDetail $_)" }

# Show the window and run the app until it closes. Dispatcher.Run() processes the window's
# events (and the tray icon's and hotkey's) until InvokeShutdown is called when the window
# has closed, which keeps the script - and therefore the app - running.
# (Before 2.4 this was $window.ShowDialog(). A window shown with ShowDialog cannot be
# hidden without ending ShowDialog, which would end the app, so "minimize to tray" needs
# Show() plus Dispatcher.Run().)
# The try/catch logs any unexpected error and shows it in a message box, because the
# console is normally hidden and the error would otherwise be invisible.
$window.add_Closed({ $window.Dispatcher.InvokeShutdown() })
try {
    $window.Show()
    [System.Windows.Threading.Dispatcher]::Run()
} catch {
    Write-Log ERROR "The main window failed: $(Format-ErrorDetail $_)"
    [System.Windows.MessageBox]::Show("RDP Launcher hit an error:`n$($_.Exception.Message)`n`nDetails were saved to $LogFile", 'RDP Launcher', 'OK', 'Error') | Out-Null
}
