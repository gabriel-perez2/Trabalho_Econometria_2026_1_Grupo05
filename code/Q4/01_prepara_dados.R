# ==============================================================================
# 01_PREPARA_DADOS.R - TRATAMENTO CORRIGIDO COM CÁLCULO DE PIB PER CAPITA (2017)
# ==============================================================================
if (!require("pacman")) install.packages("pacman")
pacman::p_load(tidyverse, here)

# Definir caminhos
path_input <- here::here("input")
path_tmp   <- here::here("tmp")

# Ler dados brutos (Incluindo a nova base de população)
anatel    <- read_csv(file.path(path_input, "br_anatel_banda_larga_fixa_backhaul.csv.gz"))
diretorios <- read_csv(file.path(path_input, "br_bd_diretorios_brasil_municipio.csv.gz"))
pib       <- read_csv(file.path(path_input, "br_ibge_pib_municipio.csv.gz"))
ideb      <- read_csv(file.path(path_input, "br_inep_ideb_municipio.csv.gz"))
populacao <- read_csv(file.path(path_input, "br_ibge_populacao_municipio.csv.gz"))

# 1. DIRETÓRIOS: Garantir estritamente uma linha por município (remover distritos)
diretorios_unicos <- diretorios %>%
  distinct(id_municipio, sigla_uf, nome_regiao)

# 2. ANATEL: Capturamos o estoque de capacidade acumulado até o ano de 2017
anatel_acumulado <- anatel %>%
  filter(ano_atendimento <= 2017) %>%
  group_by(id_municipio, sigla_uf) %>%
  summarise(capacidade_backhaul = max(capacidade_backhaul, na.rm = TRUE), .groups = "drop")

# 3. PIB: Filtrar ano de 2017
pib_2017 <- pib %>% 
  filter(ano == 2017) %>%
  select(id_municipio, pib)

# 3.1 POPULAÇÃO (Novo): Filtrar ano de 2017 para o pareamento temporal perfeito
pop_2017 <- populacao %>%
  filter(ano == 2017) %>%
  select(id_municipio, populacao)

# 4. IDEB: Filtrar ano de 2017 E extrair a média do fundamental público municipal
ideb_2017 <- ideb %>%
  filter(ano == 2017,
         rede == "publica", 
         ensino == "fundamental") %>% 
  group_by(id_municipio) %>%
  summarise(ideb = mean(ideb, na.rm = TRUE), .groups = "drop")

# 5. CRUZAMENTO DE DADOS (Left Join Seguro com Cálculo do Per Capita)
base_2017 <- diretorios_unicos %>%
  left_join(anatel_acumulado, by = c("id_municipio", "sigla_uf")) %>%
  left_join(pib_2017, by = "id_municipio") %>%
  left_join(pop_2017, by = "id_municipio") %>% # Adicionando a população de 2017
  left_join(ideb_2017, by = "id_municipio") %>%
  # 1. Substitui NAs por 0 na capacidade da ANATEL
  mutate(capacidade_backhaul = replace_na(capacidade_backhaul, 0)) %>%
  # 2. Calcular o PIB per capita dividindo as colunas do mesmo ano (2017)
  mutate(pib_per_capita = pib / populacao) %>%
  # 3. Mantém apenas quem tem o par de variáveis necessárias (IDEB e PIB Per Capita válidos)
  filter(!is.na(ideb), !is.na(pib_per_capita), pib_per_capita > 0)

# Verificar na tela se salvou municípios antes de gravar o arquivo
print(paste("Amostra final gerada com sucesso:", nrow(base_2017), "municípios."))

# Salvar a base final
saveRDS(base_2017, file = file.path(path_tmp, "base_2017.rds"))
print("Base de dados preparada com sucesso, com PIB Per Capita e sem duplicações!")
