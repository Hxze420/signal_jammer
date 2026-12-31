# Signal Jammer

![Signal Jammer](images/1-cover.png)

**Author:** Detrix/Hxze420 · **Version:** 1.3.0 · **Game:** GTA VI 1.0.2.1, story mode · **Needs:** VISE

**For VODKA, Vodka Continued, larp, larp-more-better, VIctory, darner and Suspect Classic** (tested in game: VODKA and Suspect Classic)

**[Download Signal-Jammer-v1.3.0-all-launchers.zip](https://github.com/Hxze420/signal_jammer/raw/main/Signal-Jammer-v1.3.0-all-launchers.zip)**

[English](#english) · [Deutsch](#deutsch)

## English

**Short description:** Steal cars with an advanced tracker without setting it off. Switch it on and off from the phone's plug-in list.

### Description

Some cars have an advanced tracker that goes off when you steal them. Signal Jammer keeps it quiet: the tracker is out while you drive and back in the car when you get out.

**Features**
- New entry `signal_jammer_v1.3.0` under the third-party plug-ins in the phone's settings
- Tap the entry or press F6 to switch the mod on or off
- Short on-screen message when a tracker is blocked
- Your choice is saved
- English and German
- Settings for the key, standard trackers and missions

**Supported launchers**
- VODKA: tested in game
- Vodka Continued: not tested in game yet
- larp (LarpCity): not tested in game yet
- larp-more-better: not tested in game yet, experimental
- VIctory: not tested in game yet
- darner: not tested in game yet
- Suspect Classic: tested in game (3.2.1 with VISE 1.2.2)

If you try one of the untested ones, please leave a comment and say if it works.

**Requirements**
- GTA VI 1.0.2.1, story mode
- One of the launchers above
- VISE, installed for that launcher: https://github.com/letilav0/VISE/releases (VODKA: 0.6.0 or newer, all others: 1.2.2 or newer recommended)
- For the phone entry: 2 GB of free space during installation, about 500 MB after that (Suspect Classic: 25 KB)

**Good to know**
- Witnesses and cops who see the theft still react.
- The mod does nothing during missions, so it does not get in the way of the story.
- The plug-in list only shows once the game unlocks it in the story. F6 works without it.
- In Suspect Classic F6 also shows the mouse cursor. Pick another key under CONFIG if that is in the way.
- The small lock icons in the phone's settings are gone while the phone entry is installed. Locked entries stay locked.
- Works together with Wider Pause Map 1.1.0.
- The phone entry is built from your own game files. The download contains no game data.

### Installation

1. Install VISE for your launcher and start the game once.
2. Close the game and the launcher.
3. Unpack the whole ZIP and run `install.bat`.
4. Pick your launcher and choose whether you want the phone entry.
5. For the phone entry, enter your game folder (the one with `data.rpf` and `game_scarlett_master.exe`).
6. Enter your launcher's folder if asked:
   - VODKA: the one with `vodka.exe`
   - Vodka Continued: the one with `vodka-continued.exe`
   - larp-more-better: the one with `larp-launcher.exe`
   - Suspect Classic: the one with `suspect-classic.exe`, in `versions` in Suspect's data folder. Suspect makes a new one with every update: install VISE and this mod there again
7. For larp, VIctory and darner, enter the folder with `vise_core.dll`. That is where you installed VISE.
8. Start the game. The mod is on. The entry is under phone > Settings > third-party plug-ins.

**Only the script, without the installer:** copy `scripts\signal_jammer.luau` into the `scripts` folder next to `vise_core.dll`. F6 works then, the phone entry is missing.

**Settings:** at the top of `signal_jammer.luau`, under CONFIG. If you install again, your changed file is kept as `signal_jammer.luau.bak`.

**Uninstall:** get out of the car or switch the mod off, so the tracker is put back. Close the game and run `uninstall.bat`.

**Problems?**
- "There already is a data.rpf": you have a phone or map mod that you packed yourself. The script is installed and F6 works. Move that file away if you want the phone entry.
- Attach `vise.log` (next to `vise_core.dll`) to your report and name your launcher.
- After a game update, uninstall and wait for a new version.

**Author:** Detrix/Hxze420 · **Source:** https://github.com/Hxze420/signal_jammer
Includes the unmodified vicerpf 0.5.0 and vicerpf-modloader 0.2.0 and 0.2.10 by Ethan Aldrich (MIT License).
Unofficial fan mod, not affiliated with Rockstar Games or Take-Two.

## Deutsch

**Kurzbeschreibung:** Klau Autos mit verbessertem Peilsender, ohne dass er auslöst. An und aus geht über die Plug-in-Liste im Handy.

### Beschreibung

Manche Autos haben einen verbesserten Peilsender, der beim Klauen auslöst. Signal Jammer hält ihn still: Während du fährst, ist er draußen. Steigst du aus, ist er wieder im Auto.

**Funktionen**
- Neuer Eintrag `signal_jammer_v1.3.0` unter „Plug-ins von Drittanbietern“ in den Handy-Einstellungen
- An und aus per Tipp auf den Eintrag oder mit F6
- Kurze Meldung im Bild, wenn ein Peilsender blockiert wurde
- Deine Auswahl bleibt gespeichert
- Deutsch und Englisch
- Einstellbar: Taste, normale Peilsender, Missionen

**Unterstützte Starter**
- VODKA: im Spiel getestet
- Vodka Continued: noch nicht im Spiel getestet
- larp (LarpCity): noch nicht im Spiel getestet
- larp-more-better: noch nicht im Spiel getestet, experimentell
- VIctory: noch nicht im Spiel getestet
- darner: noch nicht im Spiel getestet
- Suspect Classic: im Spiel getestet (3.2.1 mit VISE 1.2.2)

Wenn du einen der ungetesteten nutzt, schreib bitte in die Kommentare, ob es klappt.

**Voraussetzungen**
- GTA VI 1.0.2.1, Story-Modus
- Einer der Starter oben
- VISE, installiert für diesen Starter: https://github.com/letilav0/VISE/releases (VODKA: ab 0.6.0, alle anderen: am besten ab 1.2.2)
- Für den Handy-Eintrag: 2 GB freier Platz bei der Installation, danach etwa 500 MB (Suspect Classic: 25 KB)

**Gut zu wissen**
- Zeugen und Polizisten, die den Diebstahl sehen, reagieren weiterhin.
- In Missionen tut die Mod nichts, damit sie der Story nicht in die Quere kommt.
- Die Plug-in-Liste erscheint erst, wenn das Spiel sie in der Story freischaltet. F6 geht auch ohne sie.
- In Suspect Classic blendet F6 auch den Mauszeiger ein. Stört das, unter CONFIG eine andere Taste wählen.
- Mit dem Handy-Eintrag fehlen in den Handy-Einstellungen die kleinen Schloss-Symbole. Gesperrte Einträge bleiben gesperrt.
- Läuft zusammen mit Wider Pause Map 1.1.0.
- Der Handy-Eintrag wird aus deinen eigenen Spieldateien gebaut. Der Download enthält keine Spieldaten.

### Installation

1. VISE für deinen Starter installieren und das Spiel einmal starten.
2. Spiel und Starter beenden.
3. Das ganze ZIP entpacken und `install.bat` starten.
4. Starter auswählen und entscheiden, ob du den Handy-Eintrag willst.
5. Für den Handy-Eintrag den Spielordner angeben (der mit `data.rpf` und `game_scarlett_master.exe`).
6. Falls gefragt, den Ordner deines Starters angeben:
   - VODKA: der mit `vodka.exe`
   - Vodka Continued: der mit `vodka-continued.exe`
   - larp-more-better: der mit `larp-launcher.exe`
   - Suspect Classic: der mit `suspect-classic.exe`, unter `versions` im Datenordner von Suspect. Suspect legt bei jedem Update einen neuen an: VISE und diese Mod dort neu installieren
7. Bei larp, VIctory und darner den Ordner mit `vise_core.dll` angeben. Dort hast du VISE installiert.
8. Spiel starten. Die Mod ist an. Den Eintrag findest du unter Handy > Einstellungen > Plug-ins von Drittanbietern.

**Nur das Skript, ohne Installer:** `scripts\signal_jammer.luau` in den Ordner `scripts` neben `vise_core.dll` kopieren. Dann geht F6, der Handy-Eintrag fehlt.

**Einstellungen:** oben in `signal_jammer.luau` unter CONFIG. Installierst du neu, bleibt deine geänderte Datei als `signal_jammer.luau.bak` erhalten.

**Deinstallieren:** Aus dem Auto steigen oder die Mod ausschalten, damit der Peilsender zurück ins Auto kommt. Spiel beenden und `uninstall.bat` starten.

**Probleme?**
- „Dort liegt schon eine data.rpf“: Du hast eine selbst gepackte Handy- oder Karten-Mod. Das Skript ist installiert und F6 geht. Für den Handy-Eintrag musst du die Datei verschieben.
- Häng die `vise.log` (neben `vise_core.dll`) an deine Meldung an und nenne deinen Starter.
- Nach einem Spiel-Update deinstallieren und auf eine neue Version warten.

**Autor:** Detrix/Hxze420 · **Quellcode:** https://github.com/Hxze420/signal_jammer
Enthält unverändert vicerpf 0.5.0 und vicerpf-modloader 0.2.0 und 0.2.10 von Ethan Aldrich (MIT-Lizenz).
Inoffizielle Fan-Mod, keine Verbindung zu Rockstar Games oder Take-Two.

---

The source of the installer is in `tools`. The programs it needs are only in the ZIP.
