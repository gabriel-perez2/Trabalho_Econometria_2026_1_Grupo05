# Master
# Grupo 5 - Econometria I 2026.1

# 1. Carregamento Centralizado de Pacotes (Boas Práticas)
if (!require("pacman")) install.packages("pacman")
pacman::p_load(tidyverse, stargazer, lmtest, sandwich, car, plm, fixest, plotly, basedosdados, wooldridge, geobr, sf)

# 2. Gerenciamento Inteligente de Caminhos e Diretórios
# Impede erros caso o script seja executado de dentro da pasta 'code' ou da raiz
ROOT <- if (basename(getwd()) == "code") dirname(getwd()) else getwd() 

INPDIR <- file.path(ROOT, "input")
OUTDIR <- file.path(ROOT, "output")
TMPDIR <- file.path(ROOT, "tmp")
CODDIR <- file.path(ROOT, "code")
MISDIR <- file.path(ROOT, "misc")

# Garante de forma automática que todas as pastas obrigatórias existam na raiz
dir.create(INPDIR, showWarnings = FALSE, recursive = TRUE)
dir.create(OUTDIR, showWarnings = FALSE, recursive = TRUE)
dir.create(TMPDIR, showWarnings = FALSE, recursive = TRUE)
dir.create(MISDIR, showWarnings = FALSE, recursive = TRUE)

# ==============================================================================
# 3. Ordem de Execução dos Scripts (Pipeline do Projeto)
# ==============================================================================

# Questão 1
print("Executando Q1...")
source(file.path(CODDIR, "1_coleta_e_merge.R"))
source(file.path(CODDIR, "2_descritivas.R"))
source(file.path(CODDIR, "3_graficos.R"))
source(file.path(CODDIR, "4_regressoes.R"))
source(file.path(CODDIR, "5_testes_f.R"))

# Questão 2
print("Executando Q2...")
source(file.path(CODDIR, "2_curva_phillips.R"))

# Adicionaremos os próximos scripts conforme o avanço das demais questões da Entrega 2:
# source(file.path(CODDIR, "3_analise_painel_q3.R"))

print("Todo o pipeline do projeto foi executado com sucesso a partir do Master!")
