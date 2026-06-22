# ###############################################################################
# Questão 2: Curva de Phillips Brasileira
# Grupo 05 - Econometria I (2026.1)
# ###############################################################################

# ==============================================================================
# 1. Carregamento de Pacotes e Verificação de Diretórios Globais
# ==============================================================================
library(dplyr)
library(ggplot2)
library(tidyr)
library(jsonlite)
library(lmtest) 
library(sandwich)
library(stargazer)

# Se as variáveis de ambiente globais do _master.R não existirem, define caminhos padrão
if (!exists("OUTDIR")) {
  ROOT <- if (basename(getwd()) == "code") dirname(getwd()) else getwd()
  TMPDIR <- file.path(ROOT, "tmp")
  OUTDIR <- file.path(ROOT, "output")
}

print("Iniciando a coleta de dados da Questão 2 via API do Banco Central...")

# ==============================================================================
# 2. Importação e Tratamento das Séries Temporais (Com Correção de Unidade)
# ==============================================================================
# 433: IPCA - Taxa de variação mensal (%)
ipca <- importar_sgs(433) %>% select(data, inf = valor)

# 24369: Taxa de desemprego - PNAD Contínua (%) [Início em Março/2012]
desemprego <- importar_sgs(24369) %>% select(data, desemp = valor)

# 11427: Expectativa de inflação IPCA (Focus) - Mediana Suavizada 12m (%)
expectativa_focus <- importar_sgs(11427) %>% select(data, exp_inf = valor)

# Cruzamento das bases e AJUSTE DA PEGADINHA MACROECONÔMICA
base_phillips <- ipca %>%
  inner_join(desemprego, by = "data") %>%
  inner_join(expectativa_focus, by = "data") %>%
  arrange(data) %>%
  mutate(
    # Resolvendo o descasamento: dividindo a expectativa de 12m por 12 
    # para obter a expectativa mensal correspondente à inflação do período
    exp_inf_mensal = exp_inf / 12  
  )

# Backup de segurança para comunicação entre scripts
saveRDS(base_phillips, file.path(TMPDIR, "base_phillips_q2.rds"))

# ==============================================================================
# 3. Item 1: Visualização Gráfica das Séries Temporais
# ==============================================================================
print("Gerando os gráficos das séries temporais...")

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
      serie == "exp_inf" ~ "Expectativa de Inflação (Focus 12m Acumulada)"
    )
  )

grafico_series <- ggplot(base_grafico, aes(x = data, y = valor, color = serie)) +
  geom_line(linewidth = 0.8) +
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

ggsave(filename = file.path(OUTDIR, "grafico_series_phillips.png"), plot = grafico_series, width = 10, height = 7, dpi = 300)

# ==============================================================================
# 4. Gráficos de Dispersão: Estático vs. Dinâmico
# ==============================================================================
print("Gerando gráficos de dispersão da Curva de Phillips...")

# Versão A: Reta Linear Clássica (Visão do Modelo Estático)
grafico_linear <- ggplot(base_phillips, aes(x = desemp, y = inf)) +
  geom_point(color = "royalblue", alpha = 0.7, size = 2) +
  geom_smooth(method = "lm", formula = y ~ x, color = "darkred", se = TRUE, linewidth = 1) +
  labs(
    title = "Dispersão da Curva de Phillips no Brasil (Aproximação Linear)",
    subtitle = "Relação estática entre Inflação (IPCA) e Desemprego",
    x = "Taxa de Desemprego (%)",
    y = "Inflação Mensal (IPCA, %)",
    caption = "Fonte: SGS / Banco Central do Brasil"
  ) +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold", size = 12), axis.title = element_text(face = "bold"))

ggsave(filename = file.path(OUTDIR, "grafico_phillips_linear.png"), plot = grafico_linear, width = 8, height = 6, dpi = 300)

# Versão B: Não-linear com Trajetória Temporal (Visão Real/Dinâmica)
grafico_trajetoria <- ggplot(base_phillips, aes(x = desemp, y = inf)) +
  geom_path(aes(group = 1), color = "gray85", linewidth = 0.5) +
  geom_point(aes(color = as.numeric(format(data, "%Y"))), alpha = 0.8, size = 2.5) +
  geom_smooth(method = "loess", formula = y ~ x, color = "darkred", se = TRUE, linewidth = 1.2, span = 0.75) + 
  scale_color_viridis_c(name = "Ano", option = "plasma") +
  labs(
    title = "A Dinâmica Deslocada da Curva de Phillips no Brasil",
    subtitle = "Trajetória cronológica e tendência não-linear (IPCA vs. Desemprego)",
    x = "Taxa de Desemprego (PNAD Contínua, %)",
    y = "Inflação Mensal (IPCA, %)",
    caption = "Fonte: SGS / BCB. Linhas cinzas conectam a evolução dos meses no tempo."
  ) +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold", size = 12), axis.title = element_text(face = "bold"), legend.position = "right")

ggsave(filename = file.path(OUTDIR, "grafico_phillips_trajetoria.png"), plot = grafico_trajetoria, width = 9, height = 6, dpi = 300)

# ==============================================================================
# 5. Item 2 e 4: Estimação Estática, Testes e Exportação das Tabelas (TXT e LaTeX)
# ==============================================================================
print("Estimando a Curva de Phillips Estática (Item 2)...")
modelo_estatico <- lm(inf ~ desemp, data = base_phillips)
summary(modelo_estatico)

print("Realizando testes de autocorrelação nos resíduos (Item 4)...")
teste_dw <- dwtest(modelo_estatico)
teste_bg <- bgtest(modelo_estatico, order = 1)

print(teste_dw)
print(teste_bg)

# VERSÃO TEXTO (Para leitura rápida ou R Markdown)
stargazer(modelo_estatico, 
          type = "text", 
          title = "Curva de Phillips Estática para o Brasil",
          covariate.labels = c("Taxa de Desemprego"),
          dep.var.labels = c("Inflação Mensal (IPCA)"),
          out = file.path(OUTDIR, "tabela_modelo_estatico.txt"))

# VERSÃO LATEX (Pronta para o Overleaf / TeXStudio)
stargazer(modelo_estatico, 
          type = "latex", 
          title = "Curva de Phillips Estática para o Brasil",
          covariate.labels = c("Taxa de Desemprego"),
          dep.var.labels = c("Inflação Mensal (IPCA)"),
          out = file.path(OUTDIR, "tabela_modelo_estatico.tex"))

# ==============================================================================
# 6. Item 5: Estimação da Curva de Phillips Dinâmica (Variável Corrigida)
# ==============================================================================
cat("\n==================================================================\n")
cat("🚀 ESTIMANDO O MODELO DINÂMICO CORRIGIDO (ITEM 5)\n")
cat("==================================================================\n\n")

base_dinamica <- base_phillips %>%
  arrange(data) %>%
  mutate(inf_lag1 = dplyr::lag(inf, 1)) %>%
  drop_na()

# Utiliza a expectativa corrigida para a escala mensal (exp_inf_mensal)
modelo_dinamico <- lm(inf ~ desemp + inf_lag1 + exp_inf_mensal, data = base_dinamica)
summary(modelo_dinamico)

cat("\n--- Teste de Breusch-Godfrey para o Modelo Dinâmico ---\n")
teste_bg_dinamico <- bgtest(modelo_dinamico, order = 1)
print(teste_bg_dinamico)

# Extração de coeficientes e cálculo do Efeito de Longo Prazo (ELP)
coefs <- coef(modelo_dinamico)
beta_u   <- coefs["desemp"]
gamma_pi <- coefs["inf_lag1"]
efeito_lp <- beta_u / (1 - gamma_pi)

cat("\n------------------------------------------------------------------\n")
cat("ANÁLISE ECONÔMICA EM LONGO PRAZO:\n")
cat("Inércia Inflacionária (gamma):", round(gamma_pi, 4), "\n")
cat("Efeito de Curto Prazo (beta):", round(beta_u, 4), "\n")
cat("Efeito de LONGO PRAZO do Desemprego:", round(efeito_lp, 4), "\n")
cat("------------------------------------------------------------------\n\n")

# ==============================================================================
# 7. Item 6: Correção de Erros-Padrão HAC (Newey-West) e Exportação Final (TXT e LaTeX)
# ==============================================================================
cat("\n==================================================================\n")
cat("🛡️ CORREÇÃO DE ERROS-PADRÃO HAC - NEWEY-WEST (ITEM 6)\n")
cat("==================================================================\n\n")

matriz_hac <- NeweyWest(modelo_dinamico, prewhite = FALSE, adjust = TRUE)
coeftest_hac <- coeftest(modelo_dinamico, vcov = matriz_hac)
print(coeftest_hac)

# Extrai os desvios padrão corrigidos para alimentar a tabela do relatório
se_hac <- sqrt(diag(matriz_hac))

# EXPORTAÇÃO COMPLETA EM TEXTO (MQO vs HAC)
stargazer(modelo_dinamico, modelo_dinamico,
          se = list(NULL, se_hac), 
          type = "text", 
          header = FALSE, 
          title = "Curva de Phillips Dinâmica: MQO vs. Correção HAC",
          covariate.labels = c("Taxa de Desemprego", "Inflação Defasada (t-1)", "Expectativa de Inflação (Mensalizada)"),
          dep.var.labels = c("Inflação Mensal (IPCA)"),
          column.labels = c("MQO Convencional", "Erros-Padrão HAC"),
          out = file.path(OUTDIR, "tabela_modelo_dinamico.txt"))

# EXPORTAÇÃO COMPLETA EM LATEX (MQO vs HAC)
stargazer(modelo_dinamico, modelo_dinamico,
          type = "latex",
          header = FALSE,
          se = list(NULL, se_hac), # Aqui dizemos: coluna 1 usa padrão, coluna 2 usa HAC
          title = "Curva de Phillips Dinâmica: MQO vs. Correção HAC",
          covariate.labels = c("Taxa de Desemprego", "Inflação Defasada (t-1)", "Expectativa de Inflação"),
          dep.var.labels = c("Inflação Mensal (IPCA)"),
          column.labels = c("MQO", "HAC (Newey-West)"),
          out = file.path(OUTDIR, "tabela_modelo_dinamico.tex"))

print("Script executado com sucesso. Todos os formatos (.txt e .tex) foram salvos na pasta output!")