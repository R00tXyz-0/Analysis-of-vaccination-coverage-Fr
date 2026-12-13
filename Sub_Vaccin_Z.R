
vaccination <- read.csv("data.csv", encoding = "UTF-8", colClasses = c(dep = "character"))
names(vaccination)[grepl("an_mesure$", names(vaccination))] <- "an_mesure"

# persistance des faibles couvertures
top10 <- vaccination %>%
  group_by(an_mesure, age_mois, vaccin, doses) %>%
  arrange(taux_couverture, .by_group = TRUE) %>%
  filter(row_number() <= 10) %>%
  ungroup()

# Pour chaque département : part des années où il apparaît dans un top 10
persistants <- vaccination %>%
  distinct(an_mesure, age_mois, vaccin, doses, dep, libgeo) %>%
  count(an_mesure, dep, libgeo, name = "groupes") %>%
  left_join(count(top10, an_mesure, dep, name = "apparitions"),
            by = c("an_mesure", "dep")) %>%
  mutate(apparitions = coalesce(apparitions, 0L),
         taux = round(apparitions / groupes * 100, 2)) %>%
  group_by(dep, libgeo) %>%
  summarise(annees = n(), annees_top10 = sum(apparitions > 0),
            taux_moyen = mean(taux), .groups = "drop") %>%
  mutate(pct = round(annees_top10 / annees * 100, 2)) %>%
  arrange(desc(pct), desc(annees_top10), desc(taux_moyen)) %>%
  slice_head(n = 17)

g1 <- ggplot(persistants, aes(reorder(libgeo, pct), pct)) +
  geom_col(fill = "#2878B5") +
  geom_text(aes(label = paste0(pct, "%")), hjust = -0.15, size = 3.5) +
  coord_flip() +
  scale_y_continuous(limits = c(0, 115), breaks = seq(0, 100, 20)) +
  labs(title = "Persistance des faibles couvertures vaccinales",
       subtitle = "17 départements les plus récurrents",
       x = "Département", y = "Persistance (%)",
       caption = "Source : Dataset du projet") +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold", size = 14))

print(g1)
ggsave("visualisations/01_persistance_departements.png", g1,
       width = 10, height = 7, dpi = 300)




# départements les plus faibles par vaccin
faibles <- vaccination %>%
  group_by(vaccin, dep, libgeo) %>%
  summarise(moyenne = mean(taux_couverture, na.rm = TRUE), .groups = "drop") %>%
  group_by(vaccin) %>%
  slice_min(moyenne, n = 15, with_ties = FALSE) %>%
  ungroup()

g2 <- ggplot(faibles, aes(reorder(libgeo, moyenne), moyenne)) +
  geom_col(fill = "#D97757") +
  coord_flip() +
  facet_wrap(~ vaccin, scales = "free_y") +
  labs(title = "Départements ayant les couvertures moyennes les plus faibles",
       subtitle = "Comparaison séparée pour chaque vaccin",
       x = "Département", y = "Couverture moyenne (%)",
       caption = "Source : Dataset du projet") +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold", size = 13),
        strip.text = element_text(face = "bold"))

print(g2)
ggsave("visualisations/02_couverture_par_vaccin.png", g2,
       width = 14, height = 10, dpi = 300)


# carte de la couverture moyenne par région (2025)

moy_region <- vaccination %>%
  filter(an_mesure == 2025) %>%
  group_by(reglib, vaccin) %>%
  summarise(m = mean(taux_couverture, na.rm = TRUE), .groups = "drop") %>%
  group_by(reglib) %>%
  summarise(Couverture_moyenne = mean(m, na.rm = TRUE))

# Départements GADM -> régions (fusion des géométries) + moyennes
carte <- st_as_sf(terra::unwrap(readRDS("Data/gadm/gadm41_FRA_2_pk.rds"))) %>%
  left_join(distinct(vaccination, dep, reglib), by = c("CC_2" = "dep")) %>%
  filter(!is.na(reglib)) %>%
  group_by(reglib) %>%
  summarise(.groups = "drop") %>%
  left_join(moy_region, by = "reglib")

etiquettes <- st_point_on_surface(carte) %>%
  mutate(etiquette = paste0(round(Couverture_moyenne, 1), "%"))

g13 <- ggplot(carte) +
  geom_sf(aes(fill = Couverture_moyenne), color = "white", linewidth = 0.6) +
  geom_sf_text(data = etiquettes, aes(label = etiquette),
               color = "white", fontface = "bold", size = 3.5) +
  scale_fill_gradient(low = "#FEE8C8", high = "#B2182B",
                      name = "Couverture\nmoyenne (%)") +
  labs(title = "Couverture vaccinale moyenne par région",
       subtitle = "Moyenne des six vaccins - Année 2025",
       caption = "Source : données de couverture vaccinale du projet. Pourcentages affichés dans chaque région.") +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold", size = 17),
        plot.subtitle = element_text(size = 12),
        axis.text = element_blank(), axis.title = element_blank(),
        panel.grid = element_blank())

print(g13)
ggsave("visualisations/13_carte_regionale_avec_pourcentages.png", g13,
       width = 13, height = 10, dpi = 300)