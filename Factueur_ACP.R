
# Task 3 : 

library(tidyverse)

df <- read.csv("data.csv")

variables <- c(
  "syn_revenu_median_eur",
  "syn_taux_pauvrete_pct",
  "syn_taux_chomage_pct",
  "syn_part_diplomes_sup_pct",
  "syn_densite_generalistes_100k",
  "syn_densite_pediatres_100k",
  "syn_centres_pmi_100k_enfants",
  "syn_distance_moy_medecin_km"
)


# 1. Create the Matrix :  
X <- df %>%
  filter(an_mesure == 2025) %>%
  distinct(dep, .keep_all = TRUE) %>%
  select(all_of(variables))


# 2. Centrage of Matrix per calculate the mean of each variable and subtract it from each value of the variable. 
X_centre <- scale(X, center = TRUE, scale = FALSE)


# Reduction of variables :
X_reduit <- scale(X_centre, center = FALSE, scale = TRUE)


# Matrix of correlation and Créer la Heatmap :
Matrix_Corrr <- cor(X)

R_df <- as.data.frame(as.table(Matrix_Corrr))

corre <- ggplot(R_df, aes(x = Var1, y = Var2, fill = Freq)) +
  geom_tile(color = "white") +
  geom_text(aes(label = round(Freq, 2)), size = 3) +
  scale_fill_gradient2(
    low = "blue",
    mid = "white",
    high = "red",
    midpoint = 0,
    limits = c(-1, 1)
  ) +
  coord_fixed() +
  labs(
    title = "Matrice de corrélation",
    x = "",
    y = "",
    fill = "Corrélation"
  ) +
  theme_minimal() +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    panel.grid = element_blank()
)
print(corre)

ggsave(
  "~/Bureau/Vizz/Task2/Matrix_Corr.png",
  plot = last_plot(),
  width = 10,
  height = 7,
  dpi = 300
)


# Les Valuer Porpres et les vecteurs propres :

eig <- eigen(R)
eig$values
eig$vectors


valeurs_propres <- data.frame(
  Axe = paste0("PC", 1:8),
  Valeur_propre = eig$values
)

print(valeurs_propres)


# clalculate la variance expliquée de chaque PC de 1 a 8:

variance <- eig$values / sum(eig$values) * 100

resultats <- data.frame(
  Axe = paste0("PC", 1:8),
  Valeur_propre = eig$values,
  Variance = variance,
)

resultats <- resultats %>%
  mutate(across(where(is.numeric), ~ round(.x, 2)))

print(resultats)


#### Etape 7 : Calcul des coordonnées des départements

scores <- as.matrix(X_reduit) %*% eig$vectors


dep_names <- df %>%
  filter(an_mesure == 2025) %>%
  distinct(dep, .keep_all = TRUE) %>%
  pull(libgeo)

rownames(scores) <- dep_names

scores_2d <- as.data.frame(scores[, 1:2])

colnames(scores_2d) <- c("PC1", "PC2")


##  Vizualisatuion Of deps in 2D Matrix


#Cercels
loadings <- eig$vectors[, 1:2] %*%
  diag(sqrt(eig$values[1:2]))

colnames(loadings) <- c("PC1", "PC2")

loadings_df <- as.data.frame(loadings)
loadings_df$Variable <- rownames(loadings_df)

ggplot(loadings_df, aes(x = PC1, y = PC2)) +
  geom_hline(yintercept = 0, color = "gray70") +
  geom_vline(xintercept = 0, color = "gray70") +
  geom_segment(
    aes(x = 0, y = 0, xend = PC1, yend = PC2),
    arrow = arrow(length = unit(0.2, "cm")),
    color = "blue"
  ) +
  geom_text(aes(label = Variable), size = 3, vjust = -0.5) +
  coord_equal() +
  theme_minimal() +
  labs(
    title = "Cercle des corrélations",
    x = "PC1 (62.60%)",
    y = "PC2 (16.56%)"
)


# Nuage de points des départements sur le plan factoriel :
 