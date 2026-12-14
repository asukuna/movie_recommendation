#let grau = rgb("#586870")
#let hell = rgb("#F4F6F7")
#let rot = rgb("#E00018")

#let platzhalter(titel, body) = block(
  width: 100%,
  inset: 12pt,
  radius: 3pt,
  fill: hell,
  stroke: (paint: rot, thickness: 0.8pt, dash: "dashed"),
)[
  #text(weight: "bold", fill: rot)[Platzhalter: #titel]
  #v(0.45em)
  #set par(justify: false)
  #body
]

= Anhang

Hier liegen die Belege, die im Haupttext nur angekündigt sind. Beide Stücke fehlen noch und werden vor der Abgabe eingesetzt.

== Eventstorming

Das Board steht in Miro und gehört laut Aufgabenstellung in den Text oder in den Anhang. Der Haupttext verweist noch nicht darauf.

#platzhalter(
  [Abbildung des Miro-Boards],
)[
  Screenshot des Boards einsetzen \
  #link("https://miro.com/app/board/uXjVEbGziIc=/")[miro.com/app/board/uXjVEbGziIc]

  Sichtbar sein müssen die fünf Schritte: Fragebogen, Aufbereitung der Filmdaten, Berechnung der Empfehlung, Anzeige mit Begründung, Feedback. Dazu die offenen Hotspots, unter anderem die Begründung, die Ablage ohne dauerhaftes Nutzerprofil und der Umgang mit fehlenden Filmdaten.
]

== Labelergebnisse

Kapitel 13 beschreibt das Vorgehen. Die drei Labelrunden sind noch nicht durchgeführt, die Tabelle bleibt leer, bis die Werte feststehen.

#platzhalter(
  [Ausgefüllte Labeltabelle],
)[
  #[
    #set text(size: 9pt)
    #table(
      columns: (3.4cm, 3.6cm, 1fr),
      inset: 4pt,
      stroke: 0.5pt + grau,
      fill: (x, y) => if y == 0 { white } else { hell },
      [*Label*], [*Ergebnis*], [*Was noch fehlt*],
      [Passt zur Referenz], [—], [150 Paare, zwei Personen, bei Streit die dritte],
      [Thema des Clusters], [—], [rund 30 Cluster benennen, je fünf Filme],
      [Kulturell neu stimmt], [—], [100 Filme, bei denen Land und Sprache auseinanderliegen],
    )
  ]
]
