################################################################################
# Questão 2: Curva de Phillips Brasileira
# Grupo 05
################################################################################

library(dplyr)
library(ggplot2)
library(tidyr)
library(jsonlite)

# ==============================================================================
# Gerenciamento de Caminhos e Diretórios (Garante consistência)
# ==============================================================================
# Se as variáveis globais não existirem (porque o script foi rodado isolado), define-as:
if (!exists("TMPDIR")) {
  # Se o R estiver apontando para dentro da pasta 'code', volta um nível para a raiz
  if (basename(getwd()) == "code") {
    ROOT <- dirname(getwd())
  } else {
    ROOT <- getwd()
  }
  TMPDIR <- file.path(ROOT, "tmp")
  OUTDIR <- file.path(ROOT, "output")
}

# Garante que as pastas físicas existam no seu computador (se não existirem, o R cria)
dir.create(TMPDIR, showWarnings = FALSE, recursive = TRUE)
dir.create(OUTDIR, showWarnings = FALSE, recursive = TRUE)

print("Iniciando a coleta de dados da Questão 2 via API do Banco Central...")

# 1. IPCA - Taxa de variação mensal (%) -> Código SGS: 433
ipca <- importar_sgs(433) %>% select(data, inf = valor)

# 2. Taxa de desemprego - PNAD Contínua (%) -> Código SGS: 24369
# (Nota: Esta série mensal da PNAD começou em março de 2012)
desemprego <- importar_sgs(24369) %>% select(data, desemp = valor)

# 3. Expectativa de inflação IPCA (Focus) para os próximos 12 meses (%) -> Código SGS: 11427
# Esta é a série "Expectativa de inflação - IPCA - Mediana - Suavizada" do Focus
expectativa_focus <- importar_sgs(11427) %>% select(data, exp_inf = valor)

# ==============================================================================
# Juntando as Séries Temporais (Merge)
# ==============================================================================
# Unimos pela data. Como a PNAD começou em 2012, o inner_join filtrará a partir dali automaticamente.
base_phillips <- ipca %>%
  inner_join(desemprego, by = "data") %>%
  inner_join(expectativa_focus, by = "data") %>%
  arrange(data)

# Visualizando as primeiras linhas para checar se deu certo
print(head(base_phillips))

# Salvando no diretório temporário para conversarem com os outros scripts
saveRDS(base_phillips, file.path(TMPDIR, "base_phillips_q2.rds"))

# ==============================================================================
# Item 1: Organização Visual e Gráfico das Séries Temporais
# ==============================================================================
print("Gerando os gráficos das séries temporais...")

# Transformando a base para o formato 'longo' para facilitar o facet_wrap do ggplot2
base_grafico <- base_phillips %>%
  pivot_longer(
    cols = c(inf, desemp, exp_inf), 
    names_to = "serie", 
    values_to = "valor"
  ) %>%
  mutate(
    serie = case_when(
      serie == "inf" ~ "Inflação Mensal (IPCA)",
      serie == "desemp" ~ "Taxa de Desemprego (PNAD Contínua)",
      serie == "exp_inf" ~ "Expectativa de Inflação (Focus 12m)"
    )
  )

# Criando o gráfico estruturado
grafico_séries <- ggplot(base_grafico, aes(x = data, y = valor, color = serie)) +
  geom_line(size = 0.8) +
  facet_wrap(~serie, scales = "free_y", ncol = 1) +
  labs(
    title = "Evolução dos Indicadores Macroeconômicos no Brasil",
    subtitle = "Período: 2012 a 2026",
    x = "Ano",
    y = "Percentual (%)",
    caption = "Fonte: SGS / Banco Central do Brasil"
  ) +
  theme_minimal() +
  theme(
    legend.position = "none",
    strip.text = element_text(face = "bold", size = 11),
    plot.title = element_text(face = "bold", size = 14)
  )

# Salvando o gráfico automaticamente na pasta de outputs do grupo
ggsave(
  filename = file.path(OUTDIR, "grafico_series_phillips.png"), 
  plot = grafico_séries, 
  width = 10, 
  height = 7, 
  dpi = 300
)

#Exibindo gráfico em "Plots"
grafico_séries

print("Gráfico salvo com sucesso na pasta output!")

# Carregar pacotes necessários para os testes (garanta que estão instalados)
# install.packages("lmtest")
library(lmtest) 

# ==============================================================================
# Item 2: Estimação da Curva de Phillips Estática
# Modelando: pi_t = alpha + beta * u_t + e_t
# ==============================================================================
print("Estimando a Curva de Phillips Estática (Item 2)...")

modelo_estatico <- lm(inf ~ desemp, data = base_phillips)

# Exibe o resultado da regressão na tela
summary(modelo_estatico)

# ==============================================================================
# Item 4: Testes de Autocorrelação nos Resíduos
# ==============================================================================
print("Realizando testes de autocorrelação nos resíduos (Item 4)...")

# 1. Teste de Durbin-Watson
teste_dw <- dwtest(modelo_estatico)
print(teste_dw)

# 2. Teste de Breusch-Godfrey (lmtest::bgtest) - ordem 1 (1 defasagem)
teste_bg <- bgtest(modelo_estatico, order = 1)
print(teste_bg)

