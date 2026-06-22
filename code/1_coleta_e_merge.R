# Objetivo: Coletar dados do PIB 2010, Tordesilhas e preparar o merge com 1872
# Inputs: API Base dos Dados / geobr
# Outputs: base_parcial_q1.rds em tmp/

# 1. Carregando os pacotes
library(dplyr)
library(geobr)
library(sf)
library(basedosdados)

# 2. Dados geográficos e Calculo de Tordesilhas
munis <- read_municipality(year = 2010, showProgress = FALSE)
ctd <- st_centroid(munis) # Acha o meio de cada município

# Cria a linha imaginária de Tordesilhas com eixo longitudinal
tord <- st_sfc(st_linestring(rbind(c(-46.62, -34), c(-46.62, 6))), crs = 4674)

# Menor distância de cada município até a linha em km
ctd$dist_tordesilhas_km <- as.numeric(st_distance(ctd, tord)) / 1000

# Limpa a base espacial para manter só o código do município e a distância
base_tordesilhas <- ctd %>%
  st_drop_geometry() %>%
  select(id_municipio = code_muni, dist_tordesilhas_km) %>%
  mutate(id_municipio = as.character(id_municipio)) # Garante que o código é texto

# 3. Puxando o PIB de 2010 (Variável Dependente)
set_billing_id("trab-econometria-g5")

query_pib <- "
  SELECT id_municipio, pib 
  FROM `basedosdados.br_ibge_pib.municipio` 
  WHERE ano = 2010
"
base_pib <- read_sql(query_pib) %>%
  mutate(id_municipio = as.character(id_municipio)) # Garante que o código é texto

# 4. O Primeiro Merge (Tordesilhas + PIB)
base_parcial <- left_join(base_pib, base_tordesilhas, by = "id_municipio")

# 5. Salvando na pasta de arquivos temporários
saveRDS(base_parcial, file.path(TMPDIR, "base_parcial_q1.rds"))

# 6. Puxando e filtrando os dados do Censo de 1872
base_1872_bruta <- read_csv2(file.path(INPDIR, "Censo_1872_dados_tidy_versao2.csv"), locale = locale(encoding = "latin1"))

base_1872 <- base_1872_bruta %>%
  # Seleciona as colunas que usaremos
  select(id_municipio = MunicId, condicao = Sexo_Condicao, total = Total_Almas) %>%
  # Filtra as duas linhas do total de livres e escravizados
  filter(condicao %in% c("Total Livres", "Total Escravizados")) %>%
  # Desempilha essas duas linhas
  pivot_wider(
    id_cols = id_municipio, 
    names_from = condicao, 
    values_from = total
  ) %>%
  # Renomeia para nomes simples sem espaços
  rename(
    pop_livre = `Total Livres`,
    pop_escrava = `Total Escravizados`
  ) %>%
  # Finaliza o cálculo
  mutate(
    id_municipio = as.character(id_municipio),
    pct_escravizados = pop_escrava / (pop_livre + pop_escrava)
  )

# 7. Merge (Tordesilhas + PIB + Censo 1872)
base_final_q1 <- left_join(base_parcial, base_1872, by = "id_municipio")

# 8. Auditoria
# Conta quantos municípios de 2010 ficaram com vazios nos dados de 1872
municipios_sem_match <- sum(is.na(base_final_q1$populacao_escrava))
print(paste("ATENÇÃO: Municípios de 2010 sem dados em 1872:", municipios_sem_match))

# 9. Salvando a base consolidada e finalizada
saveRDS(base_final_q1, file.path(TMPDIR, "base_completa_q1.rds"))

