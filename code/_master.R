# Carregando pacotes e configurando pastas do projeto
source('code/01_prepara_dados.R')

# Carregar pacotes com pacman
if (!require("pacman")) install.packages("pacman")
pacman::p_load(tidyverse, fixest, stargazer)

# Definir caminhos das pastas do projeto
root <- here::here()
path_input <- file.path(root, "input")
path_code <- file.path(root, "code")
path_tmp <- file.path(root, "tmp")
path_output <- file.path(root, "output")
path_misc <- file.path(root, "misc")