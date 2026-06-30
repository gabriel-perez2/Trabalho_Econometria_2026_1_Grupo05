# Script para leitura e preparação dos dados

# Definindo caminhos dos arquivos de entrada
file_ideb <- file.path("input", "br_inep_ideb_municipio.csv.gz")
file_backhaul <- file.path("input", "br_anatel_banda_larga_fixa_backhaul.csv.gz")
file_pib <- file.path("input", "br_ibge_pib_municipio.csv.gz")
file_diretorios <- file.path("input", "br_bd_diretorios_brasil_municipio.csv.gz")

# Lendo os dados e aplicando os filtros necessários
library(tidyverse)

data_ideb <- read_csv(file_ideb) %>%
  filter(ano == 2017, rede == "publica", ensino == "fundamental_anos_finais") %>%
  select(id_municipio, ideb)

data_backhaul <- read_csv(file_backhaul) %>%
  mutate(backhaul_dummy = 1)

data_pib <- read_csv(file_pib) %>%
  filter(ano == 2017) %>%
  select(id_municipio, pib)

data_diretorios <- read_csv(file_diretorios) %>%
  select(id_municipio, populacao, area) %>%
  mutate(
    log_pib_per_capita = log(pib / populacao),
    densidade = populacao / area
  )

# Realizando os merges
base_2017 <- data_ideb %>%
  left_join(data_backhaul, by = "id_municipio") %>%
  mutate(backhaul_dummy = replace_na(backhaul_dummy, 0)) %>%
  left_join(data_pib, by = "id_municipio") %>%
  left_join(data_diretorios, by = "id_municipio")

# Salvando o resultado final
write_rds(base_2017, file.path("tmp", "base_2017.rds"))