<img src="assets/icon.svg" width="64" height="64" alt="">

# Wheely

Ein Emote-Ring für **World of Warcraft: Forever**, ohne zusätzliche Bibliotheken.

## Optik

Wheely verwendet ausschließlich Texturen, die Blizzards eigenes Forever-UI (1.60.1.70938) selbst referenziert. Damit ist sichergestellt, dass der Client sie mitliefert. Jedes Emote sitzt in einem **runden Button im Stil der Minimap-Knöpfe**: Messingring (`MiniMap-TrackingBorder`), rund maskiertes Icon (`TempPortraitAlphaMask`) mit abgeschnittenem quadratischem Icon-Rand und ein dunkler Schlagschatten, damit die Icons auch vor hellen Landschaften lesbar bleiben. Die Auswahl leuchtet golden (`minimap-glow`) mit dem Minimap-Highlight darüber. Die Mitte ist eine dunkle Tooltip-Fläche mit dem originalen Tooltip-Rand. Eigene Bilddateien werden nicht benötigt. Die Flächen zwischen den Emotes bleiben frei, damit die Spielwelt sichtbar ist.

Die meisten dieser Dateien zeichnen ihren Kreis nicht mittig (der Auswahlglanz liegt z. B. oben links in einer 256-px-Fläche). Wheely platziert deshalb jede Textur nach dem aus der Clientdatei vermessenen Kreiszentrum und -radius (`Theme.Art`), nicht nach der Dateimitte.

Bis 0.5.2 nutzte die Auswahl `UI-ActionButton-Border`. Diese Textur wird im Forever-UI nirgends referenziert, ihre Verfügbarkeit war also nicht belegt. Sie ist ersetzt.

Der Ring zeigt keine Bedienhinweise. In der Mitte stehen der Titel, das ausgewählte Emote und die Seitenzahl; die Hilfe bleibt über `/wheely help` abrufbar.

## Installation

1. Den Ordner **Wheely** nach `Interface/AddOns/` in deinem Forever-Spielordner kopieren.
2. Die Datei muss unter `Interface/AddOns/Wheely/Wheely.toc` liegen, ohne zusätzlichen Unterordner dazwischen.
3. Spiel neu starten und Wheely in der Addon-Liste aktivieren.
4. Unter **Optionen → Tastaturbelegung → Wheely** eine Taste für **Emote-Ring (halten)** vergeben, beispielsweise `ALT-E`. Vorhandene Tasten werden nicht automatisch überschrieben.

## Bedienung

**Taste halten → Maus in eine Richtung bewegen → Taste loslassen.** Das hervorgehobene Emote wird einmal ausgeführt. Die Maus muss keine Schaltfläche genau treffen.

Alternativ die Belegung **Emote-Ring (umschalten)** oder `/wheely` verwenden und mit Linksklick bestätigen. Erneutes Umschalten schließt den Ring.

Beim Öffnen fliegen die Icons **nacheinander im Uhrzeigersinn aus der Mitte** heraus (240 ms Flug), wachsen dabei, schießen leicht über ihre Größe hinaus, federn zurück und blitzen beim Landen kurz golden auf (Cooldown-Blitz `star4`). Das letzte Icon startet nach 240 ms. Beim Schließen schrumpft der ganze Ring in 120 ms zur Mitte und blendet aus. Die Eingabe wird sofort freigegeben und ein gewähltes Emote ohne Verzögerung ausgeführt. Auch Escape spielt die Ausblendanimation ab. Wird der Ring während des Ausblendens erneut geöffnet, startet der Einflug neu.

## Performance

- **Animationen laufen nativ:** Einflug, Landeblitz und Ausblenden sind WoW-`AnimationGroup`s. Der Client rechnet sie selbst, pro Frame läuft dafür kein Lua.
- **Ruhende Maus kostet fast nichts:** Solange der Ring offen ist, fragt Wheely pro Frame nur `GetCursorPosition()` ab. Erst wenn sich der Zeiger bewegt, wird der Sektor berechnet.
- **Nur Änderungen werden gezeichnet:** Ein Auswahlwechsel schaltet die Hervorhebung von genau zwei Buttons um. Icons und Beschriftungen werden nur beim Öffnen und beim Seitenwechsel gesetzt.
- **Mitlernen nur bei Bedarf:** Die Rangfolge wird erst nach einem bestätigten Emote, `/wheely set` oder dem Laden neu berechnet, nicht bei jedem Öffnen.
- Die UI-Skalierung wird beim Öffnen einmal gelesen. Ändert sie sich, schließt Wheely den Ring ohnehin.

Mit **Rechtsklick** öffnest du die nächste der **zwölf Seiten mit je acht Emotes**. Das **Mausrad** wechselt weiterhin vorwärts und rückwärts. Die Mitte zeigt die aktuelle Seite an. Nach der letzten Seite folgt wieder die erste; jedes erneute Öffnen beginnt auf Seite 1. Die kleinen Zahlen an den Emotes entsprechen ihren Plätzen für `/wheely set`.

- **Abbrechen:** Maus in die Mitte oder aus dem Ring bewegen und bestätigen beziehungsweise die Taste loslassen, oder Escape drücken.
- Ohne Mausbewegung wird beim Loslassen kein Emote ausgeführt.
- Am Bildschirmrand verschiebt sich der Mittelpunkt nach innen, damit der Ring sichtbar bleibt.
- Das Mouseover-Ziel beim Öffnen des Rings wird als Emote-Ziel gemerkt. Ohne Mouseover gelten die normalen WoW-Zielregeln; Wheely wechselt dein ausgewähltes Ziel nicht.
- Deutsche Clients erhalten deutsche Beschriftungen, alle anderen englische. Die Emote-Tokens funktionieren unabhängig von der Sprache.

Ohne Nutzungsdaten startet Seite 1 oben beginnend im Uhrzeigersinn mit **Winken · Danke · Jubeln · Lachen · Nicken · Nein · Salutieren · Entschuldigen**.

- **Seite 2:** Verbeugen, Tanzen, Applaus, Zeigen, Weinen, Kuss, Unhöflich, Schlafen.
- **Seite 3:** Umarmen, Liebe, Lächeln, Zwinkern, Schmunzeln, Gratulieren, Willkommen, Flirten.
- **Seite 4:** Hilfe!, Folgt mir!, Warten, Achselzucken, Bitten, Wütend, Langweilen, Brüllen.
- **Seite 5:** Hallo, Tschüss, Grüßen, Ehrengruß, Beifall, Golfapplaus, Loben, Gern geschehen.
- **Seite 6:** Feinde!, Angriff!, Flieht!, Mein Ziel!, Feuer frei!, Heilt mich!, Kein Mana!, Sieg.
- **Seite 7:** Sitzen, Knien, Hinlegen, Beten, Ergeben, Knicksen, Flehen, Kriechen.
- **Seite 8:** Kichern, Hämisch lachen, Grölen, Totlachen, Schadenfreude, Witz, Feigling, Verspotten.
- **Seite 9:** Reden, Aufgeregt, Fragen, Rufen, Singen, Geige, Zunge zeigen, Beleidigen.
- **Seite 10:** Verwirrt, Neugierig, Grübeln, Rätseln, Fassungslos, Verlaufen, Zweifeln, Hoppla.
- **Seite 11:** Schüchtern, Verlegen, Erröten, Keuchen, Wow!, Trauern, Gnade, Stupsen.
- **Seite 12:** Essen, Trinken, Muskeln, Knurren, Beschuldigen, Einspruch, Widersprechen, Zustimmen.

Seit 0.7.0 enthält Wheely **alle 63 Forever-Emotes mit Charakteranimation**, die bis dahin fehlten (Seiten 5–12). **Zustimmen** (`AGREE`, nur Chattext) füllt die letzte Seite auf. Bestehende Installationen behalten ihre Plätze 1–32 samt eigener und gelernter Belegung; die neuen Emotes werden dahinter auf den Plätzen 33–96 ergänzt. Die rund 150 weiteren reinen Chattext-Emotes von Forever sind bewusst nicht enthalten, damit das Blättern bedienbar bleibt. Tokens ohne Datensatz im Client (z. B. `STAND`, `LEAN`, `READ`, `TRAIN`, `MOUNTSPECIAL`, `FORTHEALLIANCE`/`FORTHEHORDE`) sind ausgeschlossen.

Die Liste ist zusätzlich mit den aus Forever **1.60.1.70938** extrahierten Tabellen [EmotesText](https://wago.tools/db2/EmotesText?build=1.60.1.70938) und [EmotesTextData](https://wago.tools/db2/EmotesTextData?build=1.60.1.70938) abgeglichen: Alle 96 Tokens haben einen Datensatz und passende Chattexte. **Umarmen, Liebe, Lächeln, Zwinkern, Entschuldigen, Langweilen und Zustimmen** haben dort keine Charakteranimation (`EmoteID = 0`). Sie bleiben als gültige Textemotes enthalten. `/wheely list` kennzeichnet sie mit **„nur Chattext“**.

Die Tabellen belegen die Clientdaten, keine vollständige Ingame-Funktionsprüfung für jede Rasse, Gestalt und Spielsituation. Eine eingetragene Animation garantiert insbesondere keine hörbare Sprachausgabe.

## Mouseover-Ziele

Bewege die Maus über einen Spieler, NPC oder dessen Einheitenframe und öffne Wheely. Das dortige Mouseover-Ziel bleibt für diese Ringöffnung gespeichert, auch wenn du danach die Maus zu einem Emote bewegst oder die Seite wechselst. Forever liefert Vorname und Nachname; Wheely setzt sie mit Blizzards Forever-Formatter zu einem vollständigen Namen zusammen (beispielsweise `Azazel Malak`). Es hängt keinen vermeintlichen Realm an. Wheely ändert dafür weder das ausgewählte Ziel noch den Fokus.

Seit 0.5.2 unterscheidet die Erfassung mit `UnitIsPlayer("mouseover")` zwischen Spielern und NPCs. Für Spieler bleibt die Vollnamensformatierung erhalten. Für NPCs wird ausschließlich der erste Rückgabewert von `UnitName("mouseover")` verwendet, einschließlich möglicher Leerzeichen im NPC-Namen. Ein von `UnitFullName` gelieferter Serverbestandteil wird nicht als NPC-Namensbestandteil verwendet. NPCs benötigen keinen Spielernamen-Formatter.

Ohne Mouseover wird kein expliziter Zielname übergeben; dann gelten die normalen Zielregeln des Spiels. Ist ein vorhandenes Mouseover-Ziel nicht lesbar oder seine Identität eingeschränkt, bricht Wheely das Emote mit einem Hinweis ab. Es wird dann kein anderes Ziel als Ersatz benutzt. Beim Schließen wird der gespeicherte Name gelöscht und nicht in den Einstellungen gespeichert. Die eigentliche Namensauflösung und die Reichweiten-/Emote-Regeln bleiben beim Spiel.

## Mitlernen

Wheely zählt die über den Ring bestätigten Emotes und zeigt beim nächsten Öffnen die **acht häufigsten auf Seite 1** an, absteigend nach Nutzung. Während der Ring geöffnet ist oder ausblendet, ändern sich die Positionen nicht. Bei Gleichstand bleibt die bisherige Reihenfolge erhalten. Die übrigen Emotes behalten untereinander ihre Reihenfolge auf den weiteren Seiten. Doppelte eigene Zuweisungen belegen höchstens einen der acht gelernten Plätze, solange genügend unterschiedliche Emotes vorhanden sind.

Abbrüche, fehlende Emote-Funktionen und vom Client als gesperrt gemeldete Aufrufe erhöhen keinen Zähler. Manuell im Chat oder über andere Addons ausgeführte Emotes werden nicht erfasst. Die Zähler werden zusammen mit der Belegung accountweit lokal beim Ausloggen oder `/reload` gespeichert und nach Neustarts weiterverwendet.

`/wheely reset` löscht die Lernzähler und stellt die Standardbelegung wieder her. Eigene Zuweisungen mit `/wheely set` sind weiterhin möglich; beim nächsten Öffnen wird die erste Seite wieder nach Nutzung sortiert.

## Anpassen

| Befehl | Wirkung |
| --- | --- |
| `/wheely` | Ring öffnen/schließen |
| `/wheely help` | Kurzhilfe |
| `/wheely list` | Verfügbare Emote-Tokens anzeigen |
| `/wheely set 1 KISS` | Oberen Platz mit „Kuss“ belegen |
| `/wheely set 17 WINK` | Oberen Platz auf Seite 3 mit „Zwinkern“ belegen |
| `/wheely reset` | Alle 96 Plätze und Lernzähler zurücksetzen |

Plätze **1–8**, **9–16** usw. bis **89–96** laufen auf der jeweiligen Seite von oben im Uhrzeigersinn. Die Belegung wird accountweit beim Ausloggen oder `/reload` gespeichert. Bestehende Belegungen bleiben erhalten, neue Plätze werden automatisch ergänzt.

Beim Update auf 0.2.1 werden bestehende Plätze einmalig in die neue Reihenfolge verschoben. Eigene Zuweisungen ziehen dabei mit um. Weitere Änderungen bleiben bei folgenden Neustarts erhalten.

Seit 0.4.2 werden die alten Tokens `YES`, `SORRY` und `FOLLOWME` automatisch in `NOD`, `APOLOGIZE` und `FOLLOW` umgewandelt, auch an selbst gewählten oder durch das Mitlernen verschobenen Positionen. Die zugehörigen Lernzähler werden zusammengeführt. Die alten Namen werden bei `/wheely set` weiterhin als Aliase akzeptiert; an die Spiel-API gehen ausschließlich die korrekten Tokens.

## Kompatibilität und Tests

Die TOC verwendet vorläufig **Interface 16001** für Forever 1.60.1 ([Forever-Entwicklervorlage](https://github.com/ryangerada55/wow-forever-toolkit)). Die tatsächliche Interface-Nummer lässt sich im Spiel mit `/dump select(4, GetBuildInfo())` prüfen und bei Bedarf in `Wheely/Wheely.toc` eintragen.

Wheely verwendet `C_ChatInfo.PerformEmote` mit `DoEmote` als Fallback. Die [Forever-API](https://github.com/Gethe/wow-ui-source/blob/bebcb6bf309cf41b41bd74f8ca651e6a105b2676/Interface/AddOns/Blizzard_APIDocumentationGenerated/ChatInfoDocumentation.lua) kennzeichnet die Funktion als eingeschränkt. Meldet der Client `InChatMessagingLockdown()`, führt Wheely kein Emote aus und zeigt einen Hinweis. Client-Sperren werden nicht umgangen. Die Existenz der Funktion oder eines Klick-Callbacks allein garantiert keine Berechtigung in jedem Spielkontext.

Der Rückgabewert der Emote-Funktion wird wie in [Blizzards Chat-Handler](https://github.com/Gethe/wow-ui-source/blob/bebcb6bf309cf41b41bd74f8ca651e6a105b2676/Interface/AddOns/Blizzard_ChatFrameBase/Shared/ChatFrameEditBox.lua) ausgewertet: `true` bedeutet gesperrt; `false` oder `nil` lösen keine Fehlermeldung aus. Die generierte Dokumentation benennt den Wert dagegen `success`; für die Implementierung ist hier das Verhalten des Blizzard-Aufrufers maßgeblich.

### API-Prüfung vom 13. November 2026

Geprüft mit dem Skill `wow-lua-api` gegen Forever **1.60.1.70938**, Commit `bebcb6bf309cf41b41bd74f8ca651e6a105b2676`. Die installierte `.build.info` nennt denselben Build. Quellen für Emote-Tokens, TOC/Ladepfad, Chat-Aufrufer und Chat-API wurden aus einem commitgebundenen Quellarchiv mit ihren SHA-256-Manifesten abgeglichen.

Alle 96 Emotes wurden gegen [Blizzards Token-Katalog](https://github.com/Gethe/wow-ui-source/blob/bebcb6bf309cf41b41bd74f8ca651e6a105b2676/Interface/AddOns/Blizzard_ChatFrameBase/Mainline/ChatEmoteConstants.lua) geprüft. Drei Chat-Aliase waren fälschlich als API-Tokens eingetragen und sind korrigiert. Eine daraus abgeleitete Test-Fixture hält die geprüften Token-IDs und den Quellhash fest. Unbekannte Tokens werden vor dem API-Aufruf abgewiesen und erhöhen keinen Lernzähler.

Der zusätzliche Datenabgleich in 0.4.3 prüft pro Token Datenbank-ID, Animationszuordnung und vorhandene Textvarianten. `tests/fixtures/forever-emote-data.lua` hält die extrahierten Werte, die buildgebundenen Download-URLs und die SHA-256-Hashes der beiden CSV-Dateien fest. Lua-Tokenindizes und Datenbank-IDs werden dabei getrennt behandelt. Es wurden keine weiteren ungültigen Einträge im aktuellen 32er-Katalog gefunden und keine gültigen Textemotes entfernt.

Am 28. November 2026 wurde gegen den neuesten Forever-Build **1.60.1.71139** (Commit `d9c22e32cb240afb82bb2ecefbb78ef935333f59`) erneut abgeglichen: Token-Katalog und beide Tabellen sind byte-identisch zu 70938 (gleiche SHA-256-Hashes). Die Fixtures decken jetzt alle 96 Emotes ab. Neu ist `tests/fixtures/forever-icons.lua`: Jedes verwendete Icon steht mit seiner FileDataID in der [Dateiliste des Builds](https://wago.tools/files?build=1.60.1.71139), und ein Test lässt keine anderen Icons zu. Ob jedes Icon ingame korrekt angezeigt wird, ist damit noch nicht geprüft.

Wheely verändert eigene gewöhnliche Frames, ohne SecureActionButton-Templates oder geschützte Aktionsattribute. Seit 0.5.0 verwendet es für Mouseover `UnitExists("mouseover")` und `UnitFullName("mouseover")` gemäß dem [Forever-Unit-Vertrag](https://github.com/Gethe/wow-ui-source/blob/bebcb6bf309cf41b41bd74f8ca651e6a105b2676/Interface/AddOns/Blizzard_APIDocumentationGenerated/UnitDocumentation.lua). Vorhandene Identitätssperren werden über `C_Secrets.ShouldUnitIdentityBeSecret` berücksichtigt und die Rückgaben vor Vergleichen oder Verkettung mit `issecretvalue` geprüft. Der lesbare Name geht als zweites Argument `targetName` an `C_ChatInfo.PerformEmote`; es erfolgen keine geschützten Zielwechsel. Kampf- oder Aura-Daten werden nicht gelesen. Die Prüfung bestätigt Quellenverträge und Offline-Verhalten; sie enthält keinen neuen Ingame-Test von Taint, Hardwareeingaben, Kampfsperren oder Texturverfügbarkeit.

Logiktests mit simulierter WoW-API, aus dem Repository-Verzeichnis:

```sh
lua tests/run.lua      # Lua 5.1
luajit tests/run.lua   # gleichwertig, z. B. per `brew install luajit`
```

Die Tests prüfen Richtungswahl, Totzone, UI-Skalierung, Bildschirmränder, Halten/Loslassen, Klicks, Abbruch, Einstellungen, API-Sperren, Migration alter Belegungen, Seitenwechsel sowie Aufbau und Ablauf der nativen Animationen (Staffelung, Ursprung in der Ringmitte, exakte Endgröße, Landeblitz, Ausblenden, Neustart, kein `OnUpdate`). Die Performance-Tests sichern ab, dass eine ruhende Maus keine Geometrie berechnet, Auswahlwechsel keine Texturen neu laden und das Ranking nur nach Änderungen läuft. Ein Theme-Test erlaubt nur Texturpfade, die im Forever-UI belegt sind. Zusätzlich prüfen sie Lernzähler, Rangfolge, Gleichstände, doppelte Zuweisungen, unveränderte Positionen während der Auswahl, Speicherung, Zurücksetzen, den kanonischen Emote-Katalog und die Migration alter Token-Namen. Sie ersetzen keinen Test im Spiel.

**Ingame noch zu prüfen:** Laden im konkreten Forever-Build, beide Tastaturbelegungen (auch mit Modifikatortasten), Emotes mit/ohne Ziel, Escape/Rechtsklick, Sitz des Icons im Minimap-Ring, Wirkung von Einflug und Landeblitz, Darstellung bei verschiedenen UI-Skalierungen und Verhalten bei clientseitigen Sperren.

Die Mouseover-Tests verwenden seit 0.5.1 eine aus [Blizzards Camelot-NameUtil](https://github.com/Gethe/wow-ui-source/blob/bebcb6bf309cf41b41bd74f8ca651e6a105b2676/Interface/AddOns/Blizzard_FrameXMLUtil/Camelot/NameUtil.lua) übernommene Formatter-Fixture. `NameUtil.GetFullNameWithoutRealm` berücksichtigt den nativen `CHARACTERNAME_SURNAME_SEPARATOR`; der [TOC-Ladepfad](https://github.com/Gethe/wow-ui-source/blob/bebcb6bf309cf41b41bd74f8ca651e6a105b2676/Interface/AddOns/Blizzard_FrameXMLUtil/Blizzard_FrameXMLUtil.toc) wählt diese Implementierung ausdrücklich für Camelot. Der generische Name-Realm-Test aus 0.5.0 war für Forever falsch und ist ersetzt. Geprüft werden Vor-/Nachnamen, NPCs, fehlende Ziele, Seitenwechsel, Abbruch, fehlende Formatierung, der Legacy-Fallback und eingeschränkte Identitäten. Secret-Sentinels sind keine echten nativen Secret Values. Das Erfassen von Welt-/Frame-Mouseover und die tatsächliche Emote-Namensauflösung sind zusätzlich im Spiel zu prüfen.
