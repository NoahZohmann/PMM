# Praxistest PMM, 9. Dezember 2026 — Aufgabe 1: Teiglinge in der Bäckerei

# 1. Einlesen: Die Datei verwendet ";" als Trennzeichen und "," als Dezimalzeichen.
library(readr)

teiglinge <- read_csv2(
  "daten/teiglinge.csv",
  locale = locale(decimal_mark = ",", encoding = "UTF-8"),
  show_col_types = FALSE
)

# Kontrolle: Die ersten Gewichte in R müssen zu den Werten in der CSV passen
# (z. B. 79,3 g in der Datei -> 79.3 in R).
print(head(teiglinge, 10))

# 2. Spalte is_ok: "in_Toleranz" zwischen 78,5 g und 81,5 g, sonst "ausserhalb".
#    Fehlende Gewichte bleiben NA.
teiglinge$is_ok <- ifelse(
  is.na(teiglinge$gewicht_g),
  NA_character_,
  ifelse(
    teiglinge$gewicht_g >= 78.5 & teiglinge$gewicht_g <= 81.5,
    "in_Toleranz",
    "ausserhalb"
  )
)

# 3. Kreuztabelle Backlinie x is_ok (NA werden dabei ausgelassen)
kreuztabelle <- table(teiglinge$linie, teiglinge$is_ok)
cat("\nKreuztabelle Backlinie x is_ok:\n")
print(kreuztabelle)

# Zur Sicherheit auch mit den fehlenden Werten anzeigen
cat("\nKreuztabelle inklusive NA:\n")
print(table(teiglinge$linie, teiglinge$is_ok, useNA = "ifany"))

# 4. Chi-Quadrat-Test auf der Kreuztabelle
test <- chisq.test(kreuztabelle)
cat("\nChi-Quadrat-Test:\n")
print(test)
