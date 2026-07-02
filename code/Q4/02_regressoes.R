# ==============================================================================
# 02_REGRESSOES.R - ESPECIFICAÇÃO COM LOG DO PIB PER CAPITA E ERROS ROBUSTOS
# ==============================================================================
library(dplyr)
library(here)
library(stargazer) 
library(sandwich) # Para erros robustos (White HC1)
library(lmtest)   

# 1. Carregar a base de dados limpa e atualizada (com pib_per_capita)
caminho_base <- here::here("tmp", "base_2017.rds")
base <- readRDS(caminho_base)

# 2. Filtrar os dados para as análises regionais específicas
base_nordeste <- base %>% filter(sigla_uf %in% c("BA", "SE", "AL", "PE", "PB", "RN", "CE", "PI", "MA"))
base_sudeste  <- base %>% filter(sigla_uf %in% c("SP", "RJ", "ES", "MG"))

# 3. Estimar os modelos de regressão linear usando LOG do PIB Per Capita
# Nota: Como o 01_prepara_dados.R já garante pib_per_capita > 0, o log é seguro.
modelo_a <- lm(ideb ~ capacidade_backhaul + log(pib_per_capita), data = base)
modelo_b <- lm(ideb ~ capacidade_backhaul + log(pib_per_capita), data = base_nordeste)
modelo_c <- lm(ideb ~ capacidade_backhaul + log(pib_per_capita), data = base_sudeste)

# 4. Calcular erros-padrão robustos de White (HC1) devido à heterocedasticidade municipal
se_a <- sqrt(diag(vcovHC(modelo_a, type = "HC1")))
se_b <- sqrt(diag(vcovHC(modelo_b, type = "HC1")))
se_c <- sqrt(diag(vcovHC(modelo_c, type = "HC1")))

# 5. Definir caminhos e salvar output
caminho_tabela <- here::here("output", "tabela_regressoes.tex")
dir.create(here::here("output"), showWarnings = FALSE, recursive = TRUE)

# 6. Gerar a tabela LaTeX formatada para nível de publicação acadêmica
stargazer(modelo_a, modelo_b, modelo_c,
          type = "latex",
          se = list(se_a, se_b, se_c),
          title = "Impacto da Infraestrutura de Conectividade no IDEB Municipal (2017)",
          column.labels = c("Brasil", "Nordeste", "Sudeste"),
          covariate.labels = c("Capacidade Backhaul (Fibra)", "Log do PIB Per Capita"),
          dependent.variable.labels = "Nota do IDEB (Ensino Fundamental)",
          header = FALSE, # Remove poluição de cabeçalho do stargazer
          out = caminho_tabela)

print("Regressões calculadas com PIB Per Capita e tabela LaTeX exportada com sucesso!")
