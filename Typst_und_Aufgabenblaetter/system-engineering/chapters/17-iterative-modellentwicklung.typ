#let grau = rgb("#586870")
#let hell = rgb("#F4F6F7")

= Iterative Modellentwicklung

Kapitel 9 hat die nächste Iteration auf die Modellseite gelegt. Die Ausgabeform mit fünf Filmen ist brauchbar, die Filmauswahl nicht. Kapitel 15 und 16 präzisieren das: die logistische Regression generalisiert, sie sortiert aber nach Filmqualität. Ein Random Forest hebt den Test nicht. Wir bleiben deshalb bei der logistischen Regression und ändern die Merkmale, die aus den Bottlenecks 1 und 4 folgen. Die Koeffizienten bleiben lesbar, daran erkennen wir, ob die neuen Merkmale ankommen.

== Was sich ändert

Beide Versionen sehen dieselben Personen, dieselben Referenzfilme und dieselben Kandidaten. Sonst wäre der Vergleich ein anderer Datensatz.

- *Nischen-Faktor statt logarithmierter Stimmenzahl.* Bottleneck 1: die Popularität ist gesättigt, weniger Stimmen sollen zählen. Der Faktor ist 1 bei 50 Stimmen und 0 ab 40.000. Darüber bleibt er 0.
- *Abgelehnte Referenzfilme stoßen ab.* Bottleneck 4: „nicht gefallen“ hat in der Heuristik nichts verändert. Wir bilden die Genre-Ähnlichkeit zu bis zu drei Filmen mit Bewertung bis 2 als eigenes Merkmal. 89 % der Personen haben mindestens einen solchen Film. Die Richtung soll negativ sein.

Qualität, Ähnlichkeit zu den gemochten Filmen und das Flag kulturell neu bleiben. Der Skalierer wird neu nur auf den Trainingszeilen bestimmt.

== Ergebnis

#figure(
  image("../figures/modell-iteration.png", width: 17cm),
  caption: [AUC pro Person und Precision\@5 auf den 195 Testpersonen. Die gestrichelte Linie ist Zufall.],
)

#[
  #set text(size: 8.5pt)
  #set par(justify: false)
  #figure(
    table(
      columns: (4.4cm, 2.4cm, 2.6cm, 2.4cm, 2.2cm),
      inset: 3.5pt,
      stroke: 0.5pt + grau,
      fill: (x, y) => if y == 0 { hell } else { white },
      [*Verfahren*], [*AUC*], [*Precision\@5*], [*Hit-Rate\@5*], [*Log-Loss*],
      [Heuristik], [0,628], [69,0 %], [96,4 %], [—],
      [Logistische Regression], [0,692], [75,4 %], [100 %], [0,642],
      [Random Forest], [0,693], [74,8 %], [99,0 %], [0,642],
      [Iteration], [0,691], [74,7 %], [98,5 %], [0,644],
    ),
    caption: [Testpersonen, alle bewerteten Kandidaten. Die Heuristik hat keinen kalibrierten Score und damit keinen Log-Loss.],
  )
]

Auf dem gesamten Test bleibt die Iteration auf dem Niveau der ersten Regression. Die AUC geht von 0,692 auf 0,691, die Precision\@5 von 75,4 % auf 74,7 %, der Log-Loss von 0,642 auf 0,644. Im Training liegt die AUC bei 0,689, auch diese Version prägt sich die Personen nicht ein.

Im Produktpool (50 bis 40.000 Stimmen, 122 Personen) steigt die AUC von 0,673 auf 0,680. Precision\@5 und Hit-Rate\@5 bleiben bei 59 % und 89 % und damit unter den Zielwerten aus Kapitel 7.

Die Koeffizienten haben die erwartete Richtung. Die bayessche Bewertung bleibt mit +0,86 das größte Gewicht. Der Nischen-Faktor liegt bei +0,13, weniger bekannte Filme werden also leicht bevorzugt. Die Ähnlichkeit zu gemochten Filmen liegt bei +0,17, die zu abgelehnten Filmen bei −0,08. Das Flag kulturell neu bleibt bei +0,02.

== Warum die Metriken stehen bleiben

Der Nischen-Faktor allein hat auf diesem Label eine AUC von 0,464. Die MovieLens-Personen mögen die bekannteren Filme häufiger, das Produkt will genau diese Filme abwerten. Ein Merkmal, das dem Produkt dient, kann einen Test nicht gewinnen, dessen Label die Bekanntheit belohnt. Die negative Genre-Ähnlichkeit hat das richtige Vorzeichen und ein kleines Gewicht, weil breite Genres wie Drama auch bei abgelehnten Filmen vorkommen. Sie trennt den Geschmack deshalb nur schwach.

Die Heuristik bleibt die ausgespielte Liste. Sie wird erst abgelöst, wenn Log-Loss, Precision\@5 und Hit-Rate\@5 die Zielwerte aus Kapitel 7 im Produktpool erreichen.

== Nächste Iteration

+ Rückmeldungen aus Use Case 4, auf ungesehenen Filmen und mit mehr kulturell neuen Filmen. Im Ersatzlabel stellen sie nur 2,3 % der Testzeilen.
+ Nischen-Faktor und Ähnlichkeit zu abgelehnten Filmen behalten. Die Vorzeichen stimmen.
+ Bei der logistischen Regression bleiben. Der Random Forest hebt den Test nicht.
+ Quote, Länder und Subgenre weiter als Regeln führen. Ein Subgenre fehlt in den IMDb-Genres noch (Kapitel 9). Embeddings prüfen wir erst mit den neuen Labels (Kapitel 12).

Die nächste Runde ist eine Datenrunde. Sobald einige hundert echte Labels vorliegen, wiederholen wir AUC, Precision\@5, Log-Loss und die Koeffizienten auf demselben Split nach Person.
