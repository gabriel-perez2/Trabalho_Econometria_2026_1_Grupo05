# =============================================================
# Objetivo: Montar a base de corte transversal da Questao 1
#           (PIB 2010 + distancia a Tordesilhas + Censo 1872).
# Autores : Grupo 5 - Econometria I 2026.1
# Data    : 22/06/2026
# Inputs  : input/Censo_1872_dados_tidy_versao2.csv ; Base dos Dados (PIB) ; geobr
# Outputs : tmp/base_q1.rds
# Obs.: roda apos o _master.R (que define ROOT/INPDIR/TMPDIR e carrega os pacotes).
# =============================================================

library(dplyr); library(tidyr); library(readr)
library(stringi); library(sf); library(geobr); library(tibble)
library(basedosdados)

# -------------------------------------------------------------
# PARTE A - Censo de 1872: ler e agregar (escravos x livres)
# -------------------------------------------------------------

# A.1 ler o CSV (separador ; e acentos em Latin1)
b1872 <- read_csv2(
  file.path(INPDIR, "Censo_1872_dados_tidy_versao2.csv"),
  locale = locale(encoding = "Latin1")
)

# A.2 agregar: uma linha por municipio, com pop escrava/livre
b1872_limpa <- b1872 |>
  select(ProvId, PrimeiroDeProvincia, MunicId, PrimeiroDeMunicipio,
         Sexo_Condicao, Total_Almas) |>
  # mantem so as 4 linhas desagregadas (descarta "Total" e "Total Livres")
  filter(Sexo_Condicao %in% c("Homem Escravizado", "Mulher Escravizada",
                              "Homem Livre", "Mulher Livre")) |>
  mutate(condicao = if_else(
    Sexo_Condicao %in% c("Homem Escravizado", "Mulher Escravizada"),
    "escrava", "livre")) |>
  group_by(ProvId, PrimeiroDeProvincia, MunicId, PrimeiroDeMunicipio, condicao) |>
  summarise(pop = sum(Total_Almas, na.rm = TRUE), .groups = "drop") |>
  pivot_wider(names_from = condicao, values_from = pop, names_prefix = "pop_") |>
  mutate(
    pop_total        = pop_escrava + pop_livre,
    pct_escravizados = pop_escrava / pop_total
  )

# -------------------------------------------------------------
# PARTE B - Crosswalk 1872 -> codigo IBGE (por nome + UF)
# -------------------------------------------------------------

# B.1 de-para provincia (grafia de 1872) -> sigla UF atual
prov_para_uf <- tribble(
  ~PrimeiroDeProvincia,                        ~uf,
  "Alagoas",                                   "AL",
  "Amazonas",                                  "AM",
  "Bahia",                                     "BA",
  "Ceará",                                     "CE",
  "Espírito Santo",                            "ES",
  "Goyaz",                                     "GO",
  "Maranhão",                                  "MA",
  "Matto Grosso",                              "MT",
  "Minas Geraes",                              "MG",
  "Municipio Neutro ( Município da Corte)",    "RJ",
  "Parahyba",                                  "PB",
  "Paraná",                                    "PR",
  "Pará",                                      "PA",
  "Pernambuco",                                "PE",
  "Piauhy",                                    "PI",
  "Rio Grande do Norte",                       "RN",
  "Rio Grande do Sul",                         "RS",
  "Rio de Janeiro",                            "RJ",
  "Santa Catharina",                           "SC",
  "Sergipe",                                   "SE",
  "São Paulo",                                 "SP"
)

# B.2 funcao que padroniza nomes (acento, caixa, espacos, grafia antiga)
padroniza <- function(x) {
  x <- stri_trans_general(x, "Latin-ASCII")  # tira acentos
  x <- toupper(x)
  x <- trimws(x)
  x <- gsub("\\s+", " ", x)   # espacos extras
  # modernizacao ortografica (grafia de 1872 -> atual)
  x <- gsub("LL", "L", x)     # Barcellos -> Barcelos
  x <- gsub("FF", "F", x)     # Teffe -> Tefe
  x <- gsub("TT", "T", x)     # Matto -> Mato
  x <- gsub("NN", "N", x)
  x <- gsub("PH", "F", x)
  x <- gsub("TH", "T", x)
  x <- gsub("Y",  "I", x)     # Bayao -> Baiao
  x
}

# B.3 cria a chave (NOME_MUNICIPIO + UF) na base de 1872
b1872_chave <- b1872_limpa |>
  left_join(prov_para_uf, by = "PrimeiroDeProvincia") |>
  mutate(chave = paste(padroniza(PrimeiroDeMunicipio), uf, sep = "_"))

# B.4 referencia: municipios 2010 (geobr) com a MESMA chave -> id_municipio
ref_muni <- read_municipality(year = 2010, showProgress = FALSE) |>
  st_drop_geometry() |>
  transmute(
    id_municipio = as.character(code_muni),
    chave        = paste(padroniza(name_muni), abbrev_state, sep = "_")
  )

# B.5 o crosswalk: casa 1872 com IBGE pela chave nome+UF
b1872_com_id <- left_join(b1872_chave, ref_muni, by = "chave") |>
  mutate(id_municipio = as.character(id_municipio))

# B.6 auditoria do crosswalk (item 1 da questao pede isto)
cat("Total de municipios em 1872:", nrow(b1872_com_id), "\n")
cat("Casaram com IBGE:", sum(!is.na(b1872_com_id$id_municipio)), "\n")
cat("NAO casaram:", sum(is.na(b1872_com_id$id_municipio)), "\n")

# -------------------------------------------------------------
# PARTE C - PIB 2010 + distancia a linha de Tordesilhas
# -------------------------------------------------------------

# C.1 geometria dos municipios + distancia a Tordesilhas (-46.62 graus)
munis <- read_municipality(year = 2010, showProgress = FALSE)
ctd   <- st_centroid(munis)
tord  <- st_sfc(st_linestring(rbind(c(-46.62, -34), c(-46.62, 6))), crs = 4674)
ctd$dist_tordesilhas_km <- as.numeric(st_distance(ctd, tord)) / 1000

base_tordesilhas <- ctd |>
  st_drop_geometry() |>
  select(id_municipio = code_muni, dist_tordesilhas_km) |>
  mutate(id_municipio = as.character(id_municipio))

# C.2 PIB 2010 via Base dos Dados (variavel dependente)
set_billing_id("trab-econometria-g5")
query_pib <- "
  SELECT id_municipio, pib
  FROM `basedosdados.br_ibge_pib.municipio`
  WHERE ano = 2010
"
base_pib <- read_sql(query_pib) |>
  mutate(id_municipio = as.character(id_municipio))

# C.2b População 2010 (para calcular o per capita)
query_pop <- "
  SELECT id_municipio, populacao
  FROM `basedosdados.br_ibge_populacao.municipio`
  WHERE ano = 2010
"
base_pop <- read_sql(query_pop) |>
  mutate(id_municipio = as.character(id_municipio))

# C.3 PIB + Tordesilhas
base_parcial <- base_pib |>
  left_join(base_pop,         by = "id_municipio") |>
  left_join(base_tordesilhas, by = "id_municipio")

# -------------------------------------------------------------
# PARTE D - Merge final + Auditoria
# -------------------------------------------------------------

# D.1 base-mae = municipios 2010 (PIB); cola o historico de 1872
base_q1 <- base_parcial |>
  left_join(b1872_com_id, by = "id_municipio")

# D.1b criar a variável dependente: PIB per capita em log
base_q1 <- base_q1 |>
  mutate(
    pib_pc     = pib / populacao,   # PIB per capita
    log_pib_pc = log(pib_pc)        # variável dependente (log)
  )

# D.2 auditoria do merge final
cat("Municipios com PIB:", nrow(base_q1), "\n")
cat("Com dado de 1872 tambem:", sum(!is.na(base_q1$pct_escravizados)), "\n")

# D.3 salvar a base consolidada
saveRDS(base_q1, file.path(TMPDIR, "base_q1.rds"))