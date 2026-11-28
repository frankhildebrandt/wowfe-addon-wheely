# Wheely

![Illustration des Emote-Rings mit acht Gesten](assets/wheely.png)

Wheely bringt 96 Emotes an den Mauszeiger in **World of Warcraft: Forever**. Halte eine Taste, zeige in Richtung eines Emotes und lass los. Beim nächsten Öffnen liegen deine acht häufigsten Emotes auf der ersten Seite.

## Installation

1. Den Ordner **Wheely** nach `Interface/AddOns/` in deinem Forever-Spielordner kopieren.
2. Die Datei muss unter `Interface/AddOns/Wheely/Wheely.toc` liegen, ohne zusätzlichen Unterordner dazwischen.
3. Spiel neu starten und Wheely in der Addon-Liste aktivieren.
4. Unter **Optionen → Tastaturbelegung → Wheely** eine Taste für **Emote-Ring (halten)** vergeben, beispielsweise `ALT-E`. Vorhandene Tasten werden nicht automatisch überschrieben.

## Bedienung

- **Auswählen** – Halte die belegte Taste und bewege die Maus vom Mittelpunkt in Richtung des gewünschten Emotes. Beim Loslassen wird es ausgeführt. Mit der Umschalt-Belegung oder `/wheely` bestätigst du per Linksklick.
- **Blättern** – Rechtsklick öffnet die nächste der zwölf Seiten. Mit dem Mausrad blätterst du in beide Richtungen. Jede Öffnung beginnt auf Seite 1.
- **Abbrechen** – Drücke Escape oder lass die Taste in der Mitte oder außerhalb des Rings los.
- **Ziel wählen** – Öffne den Ring über einer Einheit oder ihrem Einheitenframe. Wheely merkt sich das Mouseover-Ziel für diese Auswahl. Ohne Mouseover gelten die Zielregeln des Spiels. Bei NPCs kann die Namensauflösung im Client fehlschlagen.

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

## Kompatibilität und Lizenz

Für Forever 1.60.1 (Interface 16001), mit deutschen und englischen Beschriftungen. Hinweise zur Entwicklung und zu den Lua-Tests stehen in [AGENTS.md](AGENTS.md). Wheely steht unter der [MIT-Lizenz](LICENSE).
