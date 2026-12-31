SIGNAL JAMMER  v1.3.0
Author / Autor: Detrix/Hxze420
Story mode, GTA VI 1.0.2.1, needs VODKA with VISE 0.6.0 or newer
(English below)

=== DEUTSCH ===

WAS DIE MOD MACHT
Solange du in einem geklauten Auto mit verbessertem Peilsender sitzt, sendet er nicht.
Steigst du aus, ist der Peilsender wieder im Auto. Zeugen und Polizisten, die den
Diebstahl sehen, reagieren weiterhin. In Missionen tut die Mod nichts.

INSTALLIEREN
1. Den Inhalt des Ordners "scripts" in den Ordner "scripts" neben vodka.exe kopieren:
     scripts\signal_jammer.luau
   Damit laeuft die Mod schon. F6 schaltet sie an / aus. Beim ersten Start ist sie an.
2. Eintrag unter "Plug-ins von Drittanbietern" (Handy > Einstellungen):
   Braucht vicerpf 0.5.0 oder neuer (github.com/0x000NULL/vicerpf) und etwa 500 MB Platz.
   Das Spiel muss geschlossen sein.
   ACHTUNG: Hast du schon eine selbst gepackte mods\rpf\data.rpf, die nicht mit
   "vicerpf mod install" installiert wurde, sichere sie vorher. Sie wird sonst ersetzt.
   Im Ordner von vicerpf.exe ein Terminal oeffnen, die Pfade anpassen:

  .\vicerpf.exe mod loader --mods "C:\VODKA\mods"
  .\vicerpf.exe mod install "C:\GTA VI\game" "C:\Downloads\signal-jammer-phone-row-1.3.0.zip" --mods "C:\VODKA\mods"

   Die erste Zeile laedt den Mod-Loader und wird nur gebraucht, wenn
   mods\vicerpf_mods.dll noch fehlt.
   Danach schaltet ein Tipp auf signal_jammer_v1.3.0 die Mod an / aus. Die Liste
   erscheint erst, wenn das Spiel sie in der Story freischaltet.
   Damit die Zeile in die Spieldatei passt, fehlen in den Handy-Einstellungen die kleinen
   Schloss-Symbole. Gesperrte Eintraege bleiben gesperrt.

EINSTELLUNGEN
Oben in signal_jammer.luau unter CONFIG:
  toggle_key       Taste (F6)
  block_standard   true: auch den normalen Peilsender blockieren
  in_missions      true: auch in Missionen (kann Missionen stoeren)

ENTFERNEN
Erst die Mod ausschalten oder aus dem Auto steigen, dann signal_jammer.luau
loeschen. Die Handy-Zeile:
  .\vicerpf.exe mod uninstall "C:\GTA VI\game" signal-jammer-phone-row --mods "C:\VODKA\mods"

PROBLEME
- Nach einem Spiel-Update: Zeile deinstallieren und auf eine neue Version warten.
- vise.log neben vodka.exe zeigt jeden Schritt mit "signal_jammer:". Bitte bei Fehlern mitschicken.

=== ENGLISH ===

WHAT IT DOES
While you sit in a stolen car with an advanced tracker, the tracker stays silent. When you
get out, it is back in the car. Witnesses and cops who see the theft still react.
The mod does nothing during missions.

INSTALL
1. Copy the contents of the folder "scripts" into the folder "scripts" next to vodka.exe:
     scripts\signal_jammer.luau
   The mod works now. F6 switches it on / off. It is on at first start.
2. Entry under the third-party plug-ins (phone > Settings):
   Needs vicerpf 0.5.0 or newer (github.com/0x000NULL/vicerpf) and about 500 MB of space.
   The game must be closed.
   WARNING: if you already have a mods\rpf\data.rpf that you packed yourself and did not
   install with "vicerpf mod install", back it up first. It gets replaced otherwise.
   Open a terminal in the folder of vicerpf.exe and adjust the paths:

  .\vicerpf.exe mod loader --mods "C:\VODKA\mods"
  .\vicerpf.exe mod install "C:\GTA VI\game" "C:\Downloads\signal-jammer-phone-row-1.3.0.zip" --mods "C:\VODKA\mods"

   The first line downloads the mod loader. You only need it if mods\vicerpf_mods.dll
   is missing.
   After that, a tap on signal_jammer_v1.3.0 switches the mod on / off. The list only
   shows once the game unlocks it in the story.
   To make the row fit into the game's file, the small lock icons in the phone's settings
   are gone. Locked entries stay locked.

SETTINGS
At the top of signal_jammer.luau, under CONFIG:
  toggle_key       key (F6)
  block_standard   true: also block the standard tracker
  in_missions      true: also during missions (may break missions)

REMOVE
Switch the mod off or get out of the car first, then delete
signal_jammer.luau. The phone row:
  .\vicerpf.exe mod uninstall "C:\GTA VI\game" signal-jammer-phone-row --mods "C:\VODKA\mods"

PROBLEMS
- After a game update: uninstall the row and wait for a new version.
- vise.log next to vodka.exe shows every step as "signal_jammer:". Please attach it to bug reports.
