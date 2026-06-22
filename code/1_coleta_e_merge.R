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
tord <- st_sfc(st_linestring(rbind(c(-46.62, -34), c(-46.62, 6))), crs = 4326)

# Menor distância de cada município até a linha em km
ctd$dist_tordesilhas_km <- as.numeric(st_distance(ctd, tord)) / 1000

# Limpa a base espacial para manter só o código do município e a distância
base_tordesilhas <- ctd %>%
  st_drop_geometry() %>%
  select(id_municipio = code_muni, dist_tordesilhas_km) %>%
  mutate(id_municipio = as.character(id_municipio)) # Garante que o código é texto

# 3. Puxando o PIB de 2010 (Variável Dependente)
# ATENÇÃO: Para essa parte funcionar, você precisa do ID do projeto no Google Cloud
set_billing_id("COLOQUE_SEU_ID_DO_PROJETO_AQUI") 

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

