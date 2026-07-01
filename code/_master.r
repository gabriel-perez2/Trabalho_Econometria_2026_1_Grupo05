# Master
# Grupo 5 - Econometria I 2026.1
 
# 1. Carregamento centralizado de pacotes
if (!require("pacman")) install.packages("pacman")
pacman::p_load(tidyverse, stargazer, lmtest, sandwich, car, plm, fixest, patchwork, plotly, basedosdados, wooldridge, geobr, sf)
 
# 2. Caminhos e diretorios
# Funciona rodando da raiz do projeto OU de dentro de code/
ROOT   <- if (basename(getwd()) == "code") dirname(getwd()) else getwd()
INPDIR <- file.path(ROOT, "input")
OUTDIR <- file.path(ROOT, "output")
TMPDIR <- file.path(ROOT, "tmp")
CODDIR <- file.path(ROOT, "code")
MISDIR <- file.path(ROOT, "misc")
 
# Garante que as pastas obrigatorias existam
for (d in c(INPDIR, OUTDIR, TMPDIR, MISDIR)) {
  dir.create(d, showWarnings = FALSE, recursive = TRUE)
}
 
# ==============================================================================
# 3. Ordem de execucao dos scripts (pipeline do projeto)
# ==============================================================================
 
# Questao 1
message("Executando Q1...")
source(file.path(CODDIR, "Q1", "1_coleta_e_merge.R"))
source(file.path(CODDIR, "Q1", "2_descritivas.R"))
source(file.path(CODDIR, "Q1", "3_graficos.R"))
source(file.path(CODDIR, "Q1", "4_regressoes.R"))
source(file.path(CODDIR, "Q1", "5_testes_f.R"))
 
# Questao 2
message("Executando Q2...")
source(file.path(CODDIR, "Q2", "2_curva_phillips.R"))
 
# Questao 3
message("Executando Q3...")
source(file.path(CODDIR, "Q3", "3_Dados.em.painel.R"))
 
message("Pipeline executado com sucesso a partir do _master.r!")


# ==============================================================================
# 4. Scripts adicionais do merge (antigo _master.R da raiz)
# ==============================================================================

# Pacotes adicionais (fixest, stargazer e here já foram carregados no item 1,
# mas here talvez não esteja; se quiser garantir, adicione here:
if (!require("here")) install.packages("here")
library(here)

# Carregando scripts extras que estavam na raiz
# Usa CODDIR (já definido no item 2) para localizar os arquivos dentro de code/
source(file.path(CODDIR, "01_prepara_dados.R"))
source(file.path(CODDIR, "02_regressoes.R"))

message("Scripts adicionais executados com sucesso.")