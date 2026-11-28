# Arbeiten an Wheely

## Einstieg und lokale Prüfung

- Das installierbare Add-on liegt vollständig in `Wheely/`. Die TOC bestimmt Ladefolge, Version, Interface und die accountweite Variable `WheelyDB`. README und Bildmaterial im Verzeichnis `assets/` gehören zur Projektseite.
- Aus dem Repository-Stamm prüft `luajit tests/run.lua` die Logik mit simulierter WoW-API. Alternativ funktioniert Lua 5.1. Für Fehlerkorrekturen den konkreten Fall zuerst im passenden Test nachstellen.
- Auf dem Entwicklungs-Mac liegt der Client unter `/Volumes/MacContainer/Apps/World of Warcraft/_forever_/`. Der AddOns-Eintrag für Wheely verweist per Symlink auf den Haupt-Checkout. Bei einem Installationstest aus einem Worktree zuerst das Linkziel beachten. Nach Übernahme in den Haupt-Checkout lädt `/reload` den neuen Stand. Vorhandene Spielerdaten in `WTF/` beim Testen erhalten.

## Forever-Verträge

- Zielclient ist Forever 1.60.1, Interface 16001. Stand der Realm-Prüfung ist Build 71139. Wheely braucht keine Realm-ID. Bei einem Buildwechsel zuerst die tatsächlich verwendeten APIs in Core.lua abgleichen.
- Beim Öffnen das Mouseover einmal erfassen. Spielernamen mit Camelots `NameUtil.GetFullNameWithoutRealm` formatieren, für NPCs den ersten Rückgabewert von `UnitName` verwenden. Eingeschränkte Identitäten vor Vergleich oder Verkettung erkennen. Bei unlesbarem Ziel abbrechen. Die tatsächliche NPC-Auflösung erfordert einen Test im Client.
- Für die Emote-Ausführung gilt Blizzards Chat-Handler. Bei `C_ChatInfo.PerformEmote` bedeutet der Rückgabewert `true` eine Sperre. Chat-Lockdown respektieren. Der geprüfte [Forever-Quellstand](https://github.com/Gethe/wow-ui-source/tree/bebcb6bf309cf41b41bd74f8ca651e6a105b2676/Interface/AddOns) enthält ChatFrameBase, API-Dokumentation und den Camelot-Formatter.

## Katalog und Darstellung

- Neue Tokens in den Forever-Tabellen EmotesText und EmotesTextData prüfen. EmoteID 0 bedeutet reinen Chattext. Deutsche und englische Anzeige pflegen. Bestehende Plätze, Aliase und Lernzähler bei Erweiterungen migrieren. [EmotesText für Build 70938](https://wago.tools/db2/EmotesText?build=1.60.1.70938)
- Nur bestätigte Ausführungen zählen. Die Belegung bleibt während der Auswahl stabil. Ranking nach Änderungen aktualisieren.
- Für Ringelemente im Forever-UI belegte Texturen verwenden. Kreiszentrum und Radius in Theme.Art berücksichtigen. Animationen mit nativen AnimationGroups ausführen. Bei ruhender Maus Geometrie überspringen und beim Auswahlwechsel nur die betroffenen Hervorhebungen aktualisieren.
- Offline-Tests prüfen Logik und API-Aufrufe. Eingabe im Kampf, Zielauflösung, Textursitz und Animation bei verschiedenen UI-Skalierungen im Spiel prüfen, wenn diese Pfade geändert wurden.
