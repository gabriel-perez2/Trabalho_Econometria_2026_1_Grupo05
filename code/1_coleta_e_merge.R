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

# 6. Puxando e tratando os dados do Censo de 1872 via CSV
base_1872_bruta <- read_csv2(file.path(INPDIR, "Censo_1872_dados_tidy_versao2.csv"), locale = locale(encoding = "latin1"))

base_1872 <- base_1872_bruta %>%
  # Mantém só o ID e as duas colunas que importam para a população
  select(id_municipio = MunicId, Sexo_Condicao, Total_Almas) %>%
  
  # Desagrupa a coluna de Condicao
  # Cria uma coluna para Livres e outra para Escravos
  pivot_wider(
    id_cols = id_municipio, 
    names_from = Sexo_Condicao, 
    values_from = Total_Almas, 
    values_fn = sum # Soma os valores caso haja múltiplas linhas por município
  ) %>%
  
  # Como as colunas recém-criadas terão nomes estranhos do próprio arquivo, 
  # nós padronizamos os nomes para ficarem fáceis de calcular.
  rename(
    pop_livre = `1_Livre`,      
    pop_escrava = `2_Escravo`   
  ) %>%
  
  # Garante que o ID é texto para o merge e calcula a proporção final
  mutate(id_municipio = as.character(id_municipio)) %>%
  mutate(pct_escravizados = pop_escrava / (pop_livre + pop_escrava))

# 7. Merge Final (Tordesilhas + PIB + Censo 1872)
base_final_q1 <- left_join(base_parcial, base_1872, by = "id_municipio")

# 8. Auditoria
# Conta quantos municípios de 2010 ficaram com vazios nos dados de 1872
municipios_sem_match <- sum(is.na(base_final_q1$populacao_escrava))
print(paste("ATENÇÃO: Municípios de 2010 sem dados em 1872:", municipios_sem_match))

# 9. Salvando a base consolidada e finalizada
saveRDS(base_final_q1, file.path(TMPDIR, "base_completa_q1.rds"))

