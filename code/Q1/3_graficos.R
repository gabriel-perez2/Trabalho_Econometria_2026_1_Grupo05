# Objetivo: scatterplot da Q1 (log PIB pc vs distância a Tordesilhas) - item 2
# Inputs : tmp/base_q1.rds
# Outputs: output/scatter_q1.png

library(dplyr); library(ggplot2)

base_q1 <- readRDS(file.path(TMPDIR, "base_q1.rds"))

# só a amostra de análise (os 345 que casaram)
dados_plot <- base_q1 |> filter(!is.na(pct_escravizados))

g <- ggplot(dados_plot, aes(x = dist_tordesilhas_km, y = log_pib_pc)) +
  geom_point(alpha = 0.5) +                          # pontos (alpha = transparência)
  geom_smooth(method = "lm", se = TRUE) +            # reta de MQO + faixa de confiança
  labs(
    title = "PIB per capita (2010) vs. distância à linha de Tordesilhas",
    x = "Distância à linha de Tordesilhas (km)",
    y = "log do PIB per capita (2010)"
  ) +
  theme_minimal()

print(g)   # mostra no painel Plots

# salvar pro documento
ggsave(file.path(OUTDIR, "scatter_q1.png"), plot = g, width = 7, height = 5, dpi = 300)
