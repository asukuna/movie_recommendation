#let grau = rgb("#586870")
#let hell = rgb("#F4F6F7")
#let prio-fill = rgb("#FDECEE")

= Modellauswahl

Das erste Modell soll einfach und erklärbar sein und E01 (5 Sekunden) und E02 (5 Minuten) einhalten. Es bewertet jeden Kandidaten als passend oder unpassend und kann erst trainiert werden, wenn Rückmeldungen aus Use Case 4 vorliegen. Bis dahin läuft die Heuristik.

== Vorauswahl

Naive Bayes haben wir in Kapitel 12 ausgeschlossen, die End-to-End-Lösung in Kapitel 6. Wir vergleichen deshalb vier klassische Verfahren und ein neuronales Netz.

== Entscheidungsmatrix
#v(0.5em)
Die Punkte von 0 bis 5 sind unsere Einschätzung, gemessen haben wir noch nichts.

#[
  #set text(size: 8.5pt)
  #set par(justify: false)
  #table(
    columns: (3.6cm, 1.6cm, 1.6cm, 1.9cm, 1.6cm, 1.6cm, 1.6cm, 1.5cm),
    inset: 3.5pt,
    stroke: 0.5pt + grau,
    align: (x, y) => if x == 0 { left + horizon } else { center + horizon },
    fill: (x, y) => if y < 2 { hell } else if y == 2 { prio-fill } else { white },
    table.header(
      [],
      table.cell(colspan: 2)[*Implementierung*],
      table.cell(colspan: 2)[*Verständlichkeit*],
      table.cell(colspan: 2)[*Deployment*],
      [],
      [*Modell*],
      [Weit verbreitet],
      [Geprüfte Umsetzung],
      [Feature-Importance],
      [Einfach zu debuggen],
      [Inference-Zeit],
      [Training-Zeit],
      [*Score*],
    ),
    [Logistic Regression (scikit-learn)], [5/5], [5/5], [5/5], [4/5], [5/5], [5/5], [*29/30*],
    [Decision Tree (scikit-learn)], [5/5], [5/5], [5/5], [3/5], [5/5], [5/5], [28/30],
    [Random Forest (scikit-learn)], [5/5], [5/5], [4/5], [3/5], [4/5], [4/5], [25/30],
    [k-NN, Kosinus (scikit-learn)], [5/5], [5/5], [2/5], [4/5], [3/5], [5/5], [24/30],
    [Neuronales Netz (Keras)], [5/5], [4/5], [1/5], [2/5], [4/5], [2/5], [18/30],
  )
]
#v(0.5em)
== Entscheidung

Logistic Regression und der Decision Tree liegen fast gleichauf, wir entscheiden deshalb nach den Mustern der Daten.

- *Skala.* Wir standardisieren die Merkmale schon (Kapitel 12), und genau das braucht die Logistic Regression.
- *Zusammenhang.* Schon ein einfaches Modell erreicht eine AUC von 0,69 (Kapitel 11). Ein stark nichtlinearer Zusammenhang ist nicht zu erkennen, und einen zeitlichen Aspekt gibt es nicht.
- *Wahrscheinlichkeiten.* Rangfolge und Log-Loss (Kapitel 7) brauchen fein abgestufte Werte. Ein einzelner Baum liefert nur grobe und schwankt stark mit den Daten.
- *Erklärbarkeit.* Die Koeffizienten helfen bei den Begründungen (B02) und beim Nachvollziehen (W01).
#v(0.5em)
Unser erstes Modell ist deshalb die *Logistic Regression*. Den Random Forest trainieren wir nach dem ersten Lauf und vergleichen beide mit der Heuristik (Kapitel 8). Bleibt ein Modell unter den Zielwerten aus Kapitel 7, bleibt die Heuristik im Betrieb.
