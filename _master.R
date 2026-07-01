

# Carregar pacotes com pacman
if (!require("pacman")) install.packages("pacman")
pacman::p_load(tidyverse, fixest, stargazer, here)

# Definir caminhos das pastas do projeto
root <- here::here()
path_input <- here::here("input")
path_code <- here::here("code")
path_tmp <- here::here("tmp")
path_output <- here::here("output")
path_misc <- here::here("misc")

# Carregando pacotes e configurando pastas do projeto
source(file.path(path_code,'01_prepara_dados.R'))
source(file.path(path_code,'02_regressoes.R'))