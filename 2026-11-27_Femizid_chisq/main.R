# Femizide in Österreich und die Nationalität der Täter
# Reproduktion des Chi-Quadrat-Anpassungstests für 2016–2020
# Datenquelle: IKF/BMJ-Justizaktenanalyse (Haller 2023) + Statistik Austria

library(tidyverse)

daten <- read_csv2(
  "data/femizide_nationalitaet_aggregiert.csv",
  locale = locale(decimal_mark = ","),
  show_col_types = FALSE
)

# ---- 1. Datensatz ansehen -------------------------------------------------
print(daten)

# ---- 2. Chi-Quadrat-Anpassungstest 2016–2020 ------------------------------
# H0: Die Nationalitätsverteilung der Täter entspricht der Verteilung
#     der männlichen Wohnbevölkerung.
# Dafür werden nur Täter mit bekannter Nationalität verwendet (n = 92).

zeile <- daten |> filter(zeitraum == "2016-2020")

beobachtet <- c(
  Oesterreich = zeile$taeter_oesterreich,
  Ausland     = zeile$taeter_auslaendisch
)

anteil_ausland <- zeile$maenner_auslaendisch / zeile$maenner_gesamt
n <- sum(beobachtet)
erwartet <- c(
  Oesterreich = n * (1 - anteil_ausland),
  Ausland     = n * anteil_ausland
)

cat("\nBevölkerungsanteil ausländischer Männer 2016–2020:",
    round(anteil_ausland * 100, 2), "%\n")
cat("Beobachtet:", beobachtet, "\n")
cat("Erwartet:  ", round(erwartet, 2), "\n")

test <- chisq.test(beobachtet, p = c(1 - anteil_ausland, anteil_ausland),
                   correct = FALSE)

print(test)

# Effektstärke und Odds Ratio (crude)
cramers_v <- sqrt(unname(test$statistic) / n)
odds_ratio <- (beobachtet["Ausland"] / beobachtet["Oesterreich"]) /
  (anteil_ausland / (1 - anteil_ausland))

cat("Cramérs V:", round(cramers_v, 3), "\n")
cat("Odds Ratio (crude):", round(odds_ratio, 2), "\n")

# ---- 3. Sensitivitätsrechnung mit anderen Bevölkerungsschlüsseln ----------
# 14,1 %: IKF-Durchschnitt 2010–2020; 17,51 %: Männer 2020
for (p in c(0.141, 0.1751)) {
  erwartet_p <- c(Oesterreich = n * (1 - p), Ausland = n * p)
  chisq_p <- sum((beobachtet - erwartet_p)^2 / erwartet_p)
  cat(
    "Bevölkerungsanteil", round(p * 100, 2), "%:",
    "chi2 =", round(chisq_p, 2),
    ", p =", format.pval(pchisq(chisq_p, df = 1, lower.tail = FALSE), digits = 4),
    "\n"
  )
}

# ---- 4. Hinweis ------------------------------------------------------------
cat("\nWichtig: Der Test ist nicht altersstandardisiert und sagt nichts über\n")
cat("Kausalität aus. Die AÖF-Medienzählung 2023–2025 ist wegen hoher\n")
cat("Nichtangaben (35 von 65 Tätern) nicht für Inferenz geeignet.\n")
