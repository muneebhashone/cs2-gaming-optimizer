=========================================================
  CS2 GAMING ZONE OPTIMIZER
  Apply my optimized settings on any Windows 10/11 PC
=========================================================

WHAT'S IN THIS FOLDER
---------------------
  optimize-win10.bat   -> Run this on Windows 10 machines
  optimize-win11.bat   -> Run this on Windows 11 machines
  autoexec.cfg         -> CS2 config, copied into Steam (and cloud-synced folder)
  README.txt           -> This file

HOW TO USE (at a gaming zone)
-----------------------------
1. Copy the whole folder to a USB stick.
2. Plug it into the gaming PC.
3. Right-click the right .bat -> "Run as administrator".
   (Or double-click it; it will auto-request admin rights.)
4. It finds Steam, copies your autoexec, applies power/TCP/game
   settings, and prints a summary.
5. Launch CS2. The +exec launch option makes your config load.
   (If the zone PC has a different Steam account, your config still
   applies as long as the autoexec is in the game folder.)

STEAM CLOUD SYNC
----------------
Your autoexec.cfg is ALSO copied into every Steam account's
  userdata\<ID>\730\local\cfg\
folder, which is what Steam Cloud syncs for CS2. So once you run the
script once on your main PC (or at a zone while logged in), your
autoexec rides along with your Steam account to any PC. On a fresh
zone PC, the script does the same copy automatically.

The Steam LAUNCH OPTION (+exec autoexec.cfg) does NOT sync via cloud,
so on a brand-new PC you may need to close Steam and rerun the script
to set it — or just launch CS2 and type  exec autoexec.cfg  in console.

WHAT EACH SCRIPT DOES
---------------------
  - Switches to High Performance power plan
  - Disables Nagle's algorithm + delayed ACK on your network adapter
    (lower ping / better hit registration)
  - Disables Game DVR background recording (input lag)
  - Adds Steam + CS2 to Defender exclusions (no scan hitches)
  - Copies your autoexec.cfg into the CS2 config folder(s)
  - Sets the +exec autoexec.cfg Steam launch option for CS2
  - (Win11 only) Disables Virtualization-Based Security micro-stutters

WHAT IT WON'T DO
----------------
  - Won't uninstall or disable any apps
  - Won't touch your files
  - Won't modify BIOS
  - Reversible: power plan, registry entries, Defender exclusions can
    all be restored. (The .bak files are kept.)

TROUBLESHOOTING
---------------
  - If Steam is running: close it first, then re-run the script.
  - If CS2 settings don't apply in-game: launch CS2, open console (~),
    type:  exec autoexec.cfg
  - Windows may show "Open File - Security Warning" for downloaded
    .bat files. Click "Run anyway" — these scripts are safe and local.

NOTE: For gaming zones, the Ethernet cable and the zone's internet
quality are the biggest factors in ping. This script fixes YOUR side
of the connection, not the zone's router.
