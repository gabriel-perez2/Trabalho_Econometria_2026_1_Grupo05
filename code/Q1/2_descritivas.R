# Objetivo: criar dummies regionais e estatísticas descritivas da Q1
# Inputs : tmp/base_q1.rds
# Outputs: output/descritivas_q1.tex (ou .html)

library(dplyr); library(stargazer)

base_q1 <- readRDS(file.path(TMPDIR, "base_q1.rds"))

# depara UF -> região
uf_regiao <- tribble(
  ~uf, ~regiao,
  "AC","Norte","AP","Norte","AM","Norte","PA","Norte","RO","Norte","RR","Norte","TO","Norte",
  "AL","Nordeste","BA","Nordeste","CE","Nordeste","MA","Nordeste","PB","Nordeste",
  "PE","Nordeste","PI","Nordeste","RN","Nordeste","SE","Nordeste",
  "DF","Centro-Oeste","GO","Centro-Oeste","MT","Centro-Oeste","MS","Centro-Oeste",
  "ES","Sudeste","MG","Sudeste","RJ","Sudeste","SP","Sudeste",
  "PR","Sul","RS","Sul","SC","Sul"
)

base_q1 <- base_q1 |>
  left_join(uf_regiao, by = "uf") |>
  mutate(regiao = factor(regiao))

# estatísticas descritivas
vars_desc <- base_q1 |>
  filter(!is.na(pct_escravizados)) |>          # só a amostra de análise (os 345)
  select(log_pib_pc, pct_escravizados, dist_tordesilhas_km, populacao, pop_total)

stargazer(as.data.frame(vars_desc),
          type = "latex",
          out = file.path(OUTDIR, "descritivas_q1.tex"),
          title = "Estatísticas descritivas - Questão 1",
          digits = 2)
