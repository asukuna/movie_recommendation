#let grau = rgb("#586870")
#let hell = rgb("#F4F6F7")

= Feature Importance

Die logistische Regression gibt die Gewichte direkt aus. Die vier Merkmale sind standardisiert, ein positiver Koeffizient hebt die Wahrscheinlichkeit für „gefällt“.
#v(0.5em)
#figure(
  image("../figures/feature-importance.png", width: 15.5cm),
  caption: [Koeffizienten der logistischen Regression auf den standardisierten Merkmalen],
)
#v(0.5em)
Die bayessche Bewertung trägt 72 % des Betrags (+0,994), die logarithmierte Stimmenzahl 18 % (−0,242), die Genre-Ähnlichkeit 10 % (+0,141) und kulturell neu unter 1 % (−0,003). Der Random Forest aus Kapitel 15 bestätigt die Reihenfolge mit 75 %, 17 %, 8 % und unter 1 %. Die Richtung passt zu Kapitel 11: Qualität ist das stärkste Signal, und bei gleicher Qualität zählen weniger Stimmen. Genre-Ähnlichkeit und das Flag kulturell neu, also die Merkmale der Person, gehen kaum in die Entscheidung ein. Zwei Personen bekommen für denselben Film fast dieselbe Wahrscheinlichkeit. Die Quote von zwei neuen Filmen bleibt deshalb eine Regel im Re-Ranking. An der Feature-Wahl müssen wir nacharbeiten.
#v(0.5em)
== Datenleckage

Ein zu gutes Merkmal würde Training und Test zugleich unrealistisch heben. Der Log-Loss bleibt bei 0,642, im Produktpool liegt die Precision\@5 bei 59 %. Die mittlere MovieLens-Bewertung ist kein Merkmal, die Referenzfilme sind aus den Kandidaten entfernt, und der Split trennt nach Person. Die bayessche Bewertung hängt mit dieser Fremdbewertung zusammen (Spearman 0,84, Kapitel 11) und steht beim Aufruf zur Verfügung. Sie sortiert bekannt gute Filme nach oben und verwirft Battlefield Earth auch dann, wenn einer Person der Film gefällt.
