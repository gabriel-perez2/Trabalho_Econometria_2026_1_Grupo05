# Objetivo: regressão múltipla da Q1 (item 3) - Tordesilhas + controles
# Inputs : tmp/base_q1.rds
# Outputs: output/regressoes_q1.tex

library(dplyr); library(stargazer)

base_q1 <- readRDS(file.path(TMPDIR, "base_q1.rds"))

# recriar a região (caso este script rode sozinho)
uf_regiao <- tibble::tribble(
  ~uf, ~regiao,
  "AC","Norte","AP","Norte","AM","Norte","PA","Norte","RO","Norte","RR","Norte","TO","Norte",
  "AL","Nordeste","BA","Nordeste","CE","Nordeste","MA","Nordeste","PB","Nordeste",
  "PE","Nordeste","PI","Nordeste","RN","Nordeste","SE","Nordeste",
  "DF","Centro-Oeste","GO","Centro-Oeste","MT","Centro-Oeste","MS","Centro-Oeste",
  "ES","Sudeste","MG","Sudeste","RJ","Sudeste","SP","Sudeste",
  "PR","Sul","RS","Sul","SC","Sul"
)

# amostra de análise: os 345, com distância reescalada para CENTENAS de km
dados <- base_q1 |>
  filter(!is.na(pct_escravizados)) |>
  left_join(uf_regiao, by = "uf") |>
  mutate(
    regiao   = relevel(factor(regiao), ref = "Sudeste"),
    dist_100 = dist_tordesilhas_km / 100      # agora 1 unidade = 100 km
  )

# Modelo 1 — sem controle de população
m1 <- lm(log_pib_pc ~ dist_100 + I(dist_100^2) +
           pct_escravizados + regiao +
           dist_100:regiao,
         data = dados)

# Modelo 2 — com log(população)
m2 <- lm(log_pib_pc ~ dist_100 + I(dist_100^2) +
           pct_escravizados + regiao +
           dist_100:regiao +
           log(populacao),
         data = dados)

stargazer(m1, m2, type = "text",
          title = "Q1 - Regressões (item 3)",
          dep.var.labels = "log do PIB per capita (2010)",
          digits = 4)
