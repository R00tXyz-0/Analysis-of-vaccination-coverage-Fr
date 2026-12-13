## Task1 : visualize vaccination coverage rates

library(tidyverse)
df <- read.csv("data.csv", encoding = "UTF-8")



# Comparaison des taux par région :

df_region <- df %>% 
    filter(an_mesure == 2025, age_mois == 21) %>%
    group_by(reglib) %>%
    summarise(
    taux_moyen = mean(taux_couverture)) %>%
arrange(desc(taux_moyen))

p1 <- ggplot(df_region, aes(x = reorder(reglib, taux_moyen), y = taux_moyen)) +geom_col(fill = "steelblue") +
    coord_flip() +
    labs(
        title = "Couverture vaccinale par région en 2025",
        x = "Région",   
        y = "Taux de couverture moyen (%)"
)
theme_minimal()
print(p1)




# Comparaison selon le type de vaccin :

df_vaccin <- df %>%
    filter(an_mesure == 2025, age_mois == 21) %>%
    group_by(vaccin) %>%
    summarise(taux_moyen = mean(taux_couverture, na.rm = TRUE))

p <- ggplot(df_vaccin, aes(x = reorder(vaccin, taux_moyen), y = taux_moyen)) +
    geom_col(fill = "darkseagreen") +
    coord_flip() +
    labs(
        title = "Couverture vaccinale par type de vaccin (21 mois, 2025)",
        x = "Type de vaccin",
        y = "Taux moyen (%)"
) +
  theme_minimal()
print(p)


# Evolution de la couverture vaccinale au fil du temps :


df_evolution <- df %>%
    filter(age_mois == 21) %>%
    mutate(libelle = paste0(vaccin, " (", doses, ")")) %>%
    group_by(an_mesure, libelle) %>%
    summarise(taux_moyen = mean(taux_couverture, na.rm = TRUE), .groups = "drop")

p <- ggplot(df_evolution, aes(x = an_mesure, y = taux_moyen, color = libelle)) +
    geom_line(linewidth = 1) +
    geom_point(size = 2) +
    scale_x_continuous(breaks = 2018:2025) +
    labs(
        title = "Évolution de la couverture vaccinale à 21 mois",
        x = "Année",
        y = "Taux moyen (%)",
        color = "Vaccin"
    ) +
theme_minimal() +
theme(legend.position = "bottom")
print(p)