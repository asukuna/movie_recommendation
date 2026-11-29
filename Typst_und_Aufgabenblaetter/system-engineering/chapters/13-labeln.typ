#let grau = rgb("#586870")
#let hell = rgb("#F4F6F7")

= Labeln

Echte Labels aus Use Case 4 gibt es noch nicht. Die MovieLens-Daten ersetzen sie nur teilweise, denn kulturell neue Filme machen dort nur 2,9 Prozent der Bewertungen aus (Kapitel 11). Wir labeln deshalb selbst einen kleinen Teil des Katalogs. Dieses Kapitel beschreibt das geplante Vorgehen, Ergebnisse liegen noch nicht vor.

== Zusätzliche Labels von Hand

Wir gehen vor wie in der Vorlesung. Wir teilen den Katalog in wenige Cluster, labeln pro Cluster einige Filme und leiten aus dem Ergebnis Features und Preprocessing ab. Drei Labels ergänzen den Datensatz.

#[
  #set text(size: 8.5pt)
  #set par(justify: false)
  #table(
    columns: (2.6cm, 6.4cm, 3cm, 3.6cm),
    inset: 3.5pt,
    stroke: 0.5pt + grau,
    fill: (x, y) => if y == 0 { hell } else { white },
    [*Label*], [*Vorgehen*], [*Umfang*], [*Zweck*],
    [Passt zur Referenz], [Wir nehmen die Testprofile aus Kapitel 9 (Genres, Referenzfilme) und beurteilen Kandidaten mit „passt“ oder „passt nicht“. Jedes Paar bewerten zwei Personen, bei Streit entscheidet die dritte.], [150 Paare, die Hälfte mit kulturell neuen Filmen, rund 5 Stunden (Schätzung)], [Precision\@5 für kulturell neue Filme prüfen, was MovieLens nicht kann],
    [Thema des Clusters], [Pro Cluster lesen wir fünf Titel mit Beschreibung und geben dem Cluster einen Namen, etwa „Rachethriller“.], [rund 30 Cluster, 150 Filme], [Subgenre für B01 und neues Feature (unten)],
    [Kulturell neu stimmt], [Wir prüfen Filme, bei denen die Markierung aus Land und die aus Originalsprache auseinanderliegen (9,4 % Koproduktionen).], [100 Filme aus dieser Gruppe], [Fehler der Regel aus Kapitel 5 finden],
  )
]

Die Labels stammen von drei Teammitgliedern, die nicht für unsere Zielgruppe stehen. Wir nutzen sie deshalb nur, um Heuristik und Features zu prüfen, und nicht als Trainingslabels für das Produktivmodell. Dort zählen  die Rückmeldungen aus Use Case 4.

== Neues Feature: Themen-Cluster

Das Genre trennt Filme schlecht (Drama steckt in 55 Prozent, AUC 0,56), und Subgenres fehlen ganz. B01 verlangt sie aber, und das erste Pipeline-Ergebnis in Kapitel 9 hat die Lücke gezeigt. Die Embeddings der Beschreibung allein haben als Ähnlichkeit wenig gebracht (AUC 0,534). Als grobe Themen, die wir von Hand benennen, können sie trotzdem helfen.

+ Wir nehmen die Embeddings der Beschreibung aus Kapitel 12 (384 Dimensionen).
+ Wir teilen sie mit k-Means in rund 30 Cluster und zeigen sie mit UMAP in 2D. Die Zahl 30 ist eine Annahme, die wir an der Ansicht prüfen. Cluster, die nur Drama abbilden, teilen wir weiter.
+ Wir benennen die Cluster von Hand (Label „Thema“).
+ Das Feature ist die Cluster-ID als One-Hot-Spalten und der Anteil der Referenzfilme im selben Cluster wie der Kandidat. Filme ohne Beschreibung (2,3 Prozent) bekommen den Cluster „unbekannt“.

Die Clusterzentren bestimmen wir nur auf den Trainingsdaten und speichern sie wie die übrigen Parameter, damit die Validierung unverfälscht bleibt. Das Feature behalten wir für die Ähnlichkeit nur, wenn die AUC pro Person im Test aus Kapitel 11 über der Genre-Ähnlichkeit (0,557) liegt. Sonst dient es nur der Vielfaltsregel aus B01 als Subgenre.
