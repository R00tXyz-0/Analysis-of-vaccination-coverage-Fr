## Task : visualize vaccination coverage rates

library(tidyverse)

df <- read.csv("data.csv", fileEncoding = "UTF-8-SIG")


df_region <- df %>% 
    filter(an_mesure == 2025, age_mois == 21) %>%
    group_by(reglib) %>%
    summarise(
    taux_moyen = mean(taux_couverture)) %>%
arrange(desc(taux_moyen))

ggplot(df_region, aes(x = reorder(reglib, taux_moyen), y = taux_moyen)) +geom_col(fill = "steelblue") +
    coord_flip() +
    labs(
        title = "Couverture vaccinale par région en 2025",
        x = "Région",   
        y = "Taux de couverture moyen (%)"
)
theme_minimal()


p <- ggplot(df, aes(an_mesure, taux_couverture)) + geom_point()
print(p)
