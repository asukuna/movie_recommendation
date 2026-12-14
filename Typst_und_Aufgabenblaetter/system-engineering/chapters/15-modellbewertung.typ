#let grau = rgb("#586870")
#let hell = rgb("#F4F6F7")
#let rosa = rgb("#FDECEE")

= Modellbewertung

Das erste Modell ist die logistische Regression aus Kapitel 14 auf dem Ersatzlabel aus Kapitel 11. 456 Personen bilden das Training, 195 den Test, getrennt nach Person.

== Bias und Varianz

#[
  #set text(size: 8.5pt)
  #set par(justify: false)
  #figure(
    table(
      columns: (4.6cm, 3.2cm, 3.2cm),
      inset: 3.5pt,
      stroke: 0.5pt + grau,
      fill: (x, y) => if y == 0 { hell } else { white },
      [*Metrik*], [*Training*], [*Test*],
      [AUC pro Person], [0,690], [0,692],
      [Log-Loss], [0,619], [0,642],
      [Genauigkeit], [65,9 %], [63,3 %],
    ),
    caption: [Logistische Regression, Training gegen Test],
  )
]

Training und Test liegen bei der AUC auf 0,690 und 0,692. Das Modell prägt sich die Trainingspersonen nicht ein. Ein Random Forest mit denselben Merkmalen kommt im Test auf 0,693. Das Optimum liegt bei der einfachen Regression, der Restfehler steckt in den Merkmalen. Die bayessche Bewertung allein erreicht schon 0,678.

== Confusion Matrix

#[
  #set text(size: 8.5pt)
  #set par(justify: false)
  #figure(
    table(
      columns: (3.6cm, 3.2cm, 3.2cm),
      inset: 3.5pt,
      stroke: 0.5pt + grau,
      align: (x, y) => if x == 0 { left + horizon } else { center + horizon },
      fill: (x, y) => if y == 0 or x == 0 { hell } else if (x == 2 and y == 1) or (x == 1 and y == 2) { rosa } else { white },
      [], [vorhergesagt: gefällt nicht], [vorhergesagt: gefällt],
      [tatsächlich: gefällt nicht], [8.072], [5.566],
      [tatsächlich: gefällt], [4.430], [9.146],
    ),
    caption: [Testzeilen bei Schwelle 0,5. Rosa Zellen sind Fehler.],
  )
]

Die Genauigkeit ist 63 %. Die Klassen sind mit 51 zu 49 ausgeglichen, die Matrix verdeckt also keine seltene Klasse. 5.566 Filme werden trotzdem als passend markiert, und 4.430 gemochte Filme werden verworfen. Der Log-Loss ist 0,642. Kapitel 7 verlangt unter 0,55, reines Raten liegt bei 0,69.

== Einzelne Vorhersagen

#[
  #set text(size: 8.5pt)
  #set par(justify: false)
  #figure(
    table(
      columns: (4.1cm, 1.3cm, 1.3cm, 1.6cm, 1.2cm, 2.7cm),
      inset: 3.5pt,
      stroke: 0.5pt + grau,
      fill: (x, y) => if y == 0 { hell } else if y == 2 { rosa } else { white },
      [*Film*], [*Note*], [*WR*], [*Genre*], [*p*], [*Befund*],
      [The Shawshank Redemption], [4,0], [9,3], [0,60], [0,91], [sicher richtig],
      [Battlefield Earth], [4,0], [2,5], [0,47], [0,01], [sicher falsch],
      [Private Parts], [4,0], [6,9], [0,35], [0,50], [unsicher],
    ),
    caption: [Drei Testfilme mit Note 4. WR ist die bayessche Bewertung, Genre die Ähnlichkeit, p die Wahrscheinlichkeit.],
  )
]

Die sichersten Treffer teilen ein extremes Qualitätssignal. Shawshank liegt bei 0,91, zwei Personen bekommen 0,91 und 0,90. Battlefield Earth hat dieselbe Note und die höhere Genre-Ähnlichkeit, die Wahrscheinlichkeit ist 0,01. Es fehlt ein Merkmal, das persönlichen Geschmack über die Qualität stellen kann. Private Parts liegt bei 0,50: mittlere Qualität, die Genre-Ähnlichkeit kippt die Entscheidung nicht. Das sind keine widersprüchlichen Labels, sondern Filmtypen, die die Merkmale nicht tragen.

Auf bekannten Filmen liegt die Precision\@5 bei 75 % und damit über dem Ziel von 60 %. Im Produktpool aus Kapitel 9 fällt sie auf 59 %. Das Setup generalisiert und sortiert nach Filmqualität, eine persönliche Liste entsteht daraus noch nicht. Die Heuristik bleibt im Betrieb.
