#let rot = rgb("#E00018")
#let grau = rgb("#586870")
#let hell = rgb("#F4F6F7")
#let prio-fill = rgb("#FDECEE")

#let schritt(body, breite: 2.15cm) = box(
  width: breite,
  height: 1.85cm,
  inset: 3pt,
  radius: 3pt,
  fill: prio-fill,
  stroke: 0.8pt + rot,
  align(center + horizon, text(size: 7.5pt, par(justify: false, leading: 0.22em, body))),
)

#let pfeil = box(width: 0.32cm, align(center + horizon, text(fill: grau, size: 12pt)[→]))

= Data-Flow-Debugging

Eine Pipeline kann ohne Abbruch falsche Listen liefern. Ein Log-Loss fällt erst auf, wenn das Modell schon trainiert ist, und auch dann sieht ein Leck oft wie ein gutes Modell aus. Wir prüfen den Fluss deshalb vorher, an den Stellen aus Kapitel 8, erst an kleinen Beispielen und danach als feste Tests. Die 15 Tests stehen in `skripte/test_dataflow.py` und sind grün. Der Ladetest liest den echten Katalog, die übrigen Tests nutzen kleine Tabellen, damit ein Fehler in der Formel schnell sichtbar bleibt.

#figure(
  align(center, stack(
    dir: ltr,
    schritt([*1 Eingabe*\ Test A\ Katalog, Fragebogen]),
    pfeil,
    schritt([*2 Säubern*\ Test B\ IDs, Dubletten]),
    pfeil,
    schritt([*3 Vorfilter*\ Test B\ Stimmen, Neu-Flag]),
    pfeil,
    schritt([*4 Score*\ Test C und D\ Merkmale, Modell]),
    pfeil,
    schritt([*5 Re-Ranking*\ Test E\ Quote, Länder]),
    pfeil,
    schritt([*6 Ausgabe*\ Test E\ 5 Filme, Text]),
  )),
  caption: [Überwachungspunkte entlang der Inference-Pipeline aus Kapitel 8],
)

== Test A: Laden

Nach dem Einlesen muss eine Tabelle vorliegen, mit den Spalten, die Vorfilter und Score voraussetzen: IMDb-ID, Titel, Genre, Land, Bewertung und Stimmenzahl. Jede dieser Spalten ist zu mindestens 95 % gefüllt, die Stimmenzahl hat eine Streuung größer als null, die Bewertung liegt zwischen 0 und 10, und der Katalog enthält mehr als 1.000 Filme.

Wir setzen den Test hier an, weil ein leerer Export oder eine konstante Spalte später trotzdem eine Zahl erzeugt. Eine konstante Stimmenzahl würde den Nischen-Faktor für alle Filme gleich machen, und die Liste würde sich nur noch nach Genre ordnen. Der Test liest `data/merged/filme.csv`, damit eine Änderung am Export auffällt und nicht erst ein leerer Lauf.

== Test B: Säubern und Vorfilter

Dubletten über die IMDb-ID fallen weg. Das Flag kulturell neu ist 0 oder 1: USA mit Englisch ergibt 0, Südkorea mit Koreanisch ergibt 1, Frankreich mit Englisch ergibt 0, weil die Sprachregel aus Kapitel 5 greift. Eine Spalte mit der mittleren MovieLens-Bewertung bricht die Bereinigung ab. Dieselbe Spalte ist in der Merkmalsliste des Modells nicht enthalten.

Der Test sitzt vor dem Score, weil jede entfernte oder mitgeschleppte Spalte ein möglicher Prädiktor ist. Dubletten würden einen Film mehrfach gewichten. Die mittlere Fremdbewertung wäre beim Aufruf nicht da und würde das Training schöner aussehen lassen, als die Inference sein kann. Genau dieses Leck hat Kapitel 11 ausgeschlossen. Der Test macht die Entscheidung zu einer Prüfung, die bei jeder Änderung erneut läuft.

== Test C: Merkmale

Hier prüfen wir die Werte, noch nicht ihre Wichtigkeit. Die bayessche Bewertung fällt ohne Stimmen auf den Katalogmittelwert und bei sehr vielen Stimmen auf die Rohbewertung. Ein Film mit 1.000 Stimmen und einer 8,0 liegt dazwischen. Der Nischen-Faktor ist 1 bei 50 Stimmen, 0 bei 40.000 und 0 darüber, und er fällt mit steigender Stimmenzahl. Die Jaccard-Ähnlichkeit ist 1 bei gleichen Genres, 0 bei verschiedenen und 0 ohne Referenzfilme. Das Ersatzlabel schneidet bei der Note 4.

Falsche Grenzen wären später schwer zu sehen. Ein umgedrehter Nischen-Faktor würde bekannte Filme belohnen und Bottleneck 1 wieder öffnen. Eine bayessche Bewertung außerhalb der Noten 1 bis 10 würde die Standardisierung verschieben. Die Genre-Ähnlichkeit von leeren Mengen muss 0 sein, sonst bekäme eine Person ohne Referenzfilme einen Zufallsscore und der Fallback aus Z01 wäre unbrauchbar.

== Test D: Format und Modellausgabe

Training und Test teilen sich keine Person. Die Wahrscheinlichkeiten haben die Form „Anzahl der Filme mal zwei Klassen“, liegen zwischen 0 und 1 und summieren sich je Film auf 1. An vier klar trennbaren Punkten gibt das Modell nach dem Training die vorgegebenen Labels wieder aus. An zwei weiteren Punkten tauschen wir die Labels: die Wahrscheinlichkeit für denselben Eingabepunkt springt von über 0,5 auf unter 0,5.

Damit ist belegt, dass der Fluss von der Tabelle bis zur Ausgabe angeschlossen ist und dass das Modell die Eingabe benutzt. Bliebe die Wahrscheinlichkeit beim Tausch der Labels gleich, wären die Spalten verrutscht oder das Modell würde die Merkmale ignorieren. Die Vier-Punkte-Prüfung ersetzt keine Bewertung auf den 27.214 Testzeilen. Sie fängt den Fehler, bevor eine AUC ihn verdeckt. Den Split nach Person prüfen wir an der Trainings-Pipeline, weil die Inference selbst kein Training ausführt. Das gespeicherte Modell liegt in `artefakte/modell`. Die Tests sichern den Vertrag des Score-Schritts, solange im Betrieb noch die Heuristik läuft.

== Test E: Liste

Die Ausgabe hat genau fünf Filme. Jeder Score liegt zwischen 0 und 1, jede Begründung hat 80 bis 250 Zeichen. Genau zwei Filme sind kulturell neu, und die Liste nennt mindestens drei Länder. Eine Liste mit fünf vertrauten Filmen fällt durch, auch wenn jeder Score formal gültig ist.

Der Test sitzt auf Re-Ranking und Ausgabe, weil das Modell die Quote nicht garantiert. Kapitel 16 hat gezeigt, dass das Flag kulturell neu kein Gewicht bekommt. Ohne diese Prüfung könnte eine hohe Precision\@5 eine Liste durchlassen, die F01 und B02 verletzt. Die Länge der Begründung prüfen wir hier mit, damit der Text nicht wieder auf reine Metadaten zusammenschrumpft, wie in der ersten Pipeline.

Die Tests sichern Form, Wertebereich und die getroffenen Regeln. Sie sagen nicht, ob die Liste einer Person gefällt. Dafür bleiben Precision\@5, Hit-Rate\@5, Log-Loss und die Koeffizienten aus den Kapiteln 15 bis 17, sobald Labels aus Use Case 4 vorliegen.
