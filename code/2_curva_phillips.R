# ###############################################################################
# Questão 2: Curva de Phillips Brasileira
# Autor: João Pedro Brauna Torres de Melo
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
  
  # Garante que as pastas existam
  dir.create(TMPDIR, showWarnings = FALSE, recursive = TRUE)
  dir.create(OUTDIR, showWarnings = FALSE, recursive = TRUE)
}

# ==============================================================================
# 2. Função Utilitária: Importar dados do SGS/Banco Central
# ==============================================================================
importar_sgs <- function(codigo) {
  url <- paste0("https://api.bcb.gov.br/dados/serie/bcdata.sgs.", codigo, "/dados?formato=json")
  dados <- fromJSON(url)
  dados <- dados %>%
    mutate(
      data = as.Date(data, format = "%d/%m/%Y"),
      valor = as.numeric(valor)
    )
  return(dados)
}

# ==============================================================================
# 3. Importação e Tratamento das Séries Temporais (Com Correção de Unidade)
# ==============================================================================
print("Iniciando a coleta de dados da Questão 2 via API do Banco Central...")

# 433: IPCA - Taxa de variação mensal (%)
ipca <- importar_sgs(433) %>% select(data, inf = valor)

# 24369: Taxa de desemprego - PNAD Contínua (%) [Início em Março/2012]
desemprego <- importar_sgs(24369) %>% select(data, desemp = valor)

# 11427: Expectativa de inflação IPCA (Focus) - Mediana Suavizada 12m (%)
expectativa_focus <- importar_sgs(11427) %>% select(data, exp_inf = valor)

# Cruzamento das bases e AJUSTE DA EXPECTATIVA MENSAL
base_phillips <- ipca %>%
  inner_join(desemprego, by = "data") %>%
  inner_join(expectativa_focus, by = "data") %>%
  arrange(data) %>%
  mutate(
    # Dividindo a expectativa de 12m por 12 para obter a expectativa mensal
    exp_inf_mensal = exp_inf / 12  
  )

# Backup de segurança para comunicação entre scripts
saveRDS(base_phillips, file.path(TMPDIR, "base_phillips_q2.rds"))

# ==============================================================================
# 4. SCRIPT DE AUDITORIA: CHECAGEM DE SANIDADE DOS DADOS
# ==============================================================================
cat("\n==================================================================\n")
cat("📊 PROTOCOLO DE VALIDAÇÃO DA BASE DE DADOS\n")
cat("==================================================================\n\n")

cat("1. ESTRUTURA E DIMENSÕES DA BASE:\n")
cat("Total de observações (linhas):", nrow(base_phillips), "\n")
cat("Total de variáveis (colunas):", ncol(base_phillips), "\n\n")

cat("2. VERIFICAÇÃO DO FORMATO DA DATA:\n")
cat("Período efetivo da base:", as.character(min(base_phillips$data)), "até", as.character(max(base_phillips$data)), "\n\n")

cat("3. CONTAGEM DE DADOS FALTANTES (NAs):\n")
colunas_interesse <- c("data", "inf", "desemp", "exp_inf_mensal")
print(colSums(is.na(base_phillips[, colunas_interesse, drop = FALSE])))

cat("\n4. VERIFICAÇÃO DE CONTINUIDADE (Buracos na série):\n")
dif_dias <- as.numeric(diff(sort(base_phillips$data)))
if (any(dif_dias > 32)) {
  cat("⚠️ ALERTA: Existem quebras ou meses faltando na sequência cronológica!\n")
} else {
  cat("✅ Sucesso: A série é perfeitamente contínua cronologicamente (mensal).\n")
}
cat("\n==================================================================\n\n")

# ==============================================================================
# 5. Visualização Gráfica das Séries Temporais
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
    x = "Ano", y = "Percentual (%)", caption = "Fonte: SGS / Banco Central do Brasil"
  ) +
  theme_minimal() +
  theme(legend.position = "none", strip.text = element_text(face = "bold", size = 11), plot.title = element_text(face = "bold", size = 14))

ggsave(filename = file.path(OUTDIR, "grafico_series_phillips.png"), plot = grafico_series, width = 10, height = 7, dpi = 300)

# ==============================================================================
# 6. Gráficos de Dispersão: Estático vs. Dinâmico
# ==============================================================================
print("Gerando gráficos de dispersão da Curva de Phillips...")

# Reta Linear Clássica
grafico_linear <- ggplot(base_phillips, aes(x = desemp, y = inf)) +
  geom_point(color = "royalblue", alpha = 0.7, size = 2) +
  geom_smooth(method = "lm", formula = y ~ x, color = "darkred", se = TRUE, linewidth = 1) +
  labs(
    title = "Dispersão da Curva de Phillips no Brasil (Aproximação Linear)",
    subtitle = "Relação estática entre Inflação (IPCA) e Desemprego",
    x = "Taxa de Desemprego (%)", y = "Inflação Mensal (IPCA, %)", caption = "Fonte: SGS / BCB"
  ) + theme_minimal()

ggsave(filename = file.path(OUTDIR, "grafico_phillips_linear.png"), plot = grafico_linear, width = 8, height = 6, dpi = 300)

# Não-linear com Trajetória Temporal
grafico_trajetoria <- ggplot(base_phillips, aes(x = desemp, y = inf)) +
  geom_path(aes(group = 1), color = "gray85", linewidth = 0.5) +
  geom_point(aes(color = as.numeric(format(data, "%Y"))), alpha = 0.8, size = 2.5) +
  geom_smooth(method = "loess", formula = y ~ x, color = "darkred", se = TRUE, linewidth = 1.2, span = 0.75) + 
  scale_color_viridis_c(name = "Ano", option = "plasma") +
  labs(
    title = "A Dinâmica Deslocada da Curva de Phillips no Brasil",
    subtitle = "Trajetória cronológica e tendência não-linear",
    x = "Taxa de Desemprego (%)", y = "Inflação Mensal (IPCA, %)", caption = "Fonte: SGS / BCB"
  ) + theme_minimal()

ggsave(filename = file.path(OUTDIR, "grafico_phillips_trajetoria.png"), plot = grafico_trajetoria, width = 9, height = 6, dpi = 300)

# ==============================================================================
# 7. Estimação Estática, Testes e Exportação das Tabelas (TXT e LaTeX)
# ==============================================================================
print("Estimando a Curva de Phillips Estática (Item 2)...")
modelo_estatico <- lm(inf ~ desemp, data = base_phillips)

print("Realizando testes de autocorrelação nos resíduos (Item 4)...")
print(dwtest(modelo_estatico))
print(bgtest(modelo_estatico, order = 1))

stargazer(modelo_estatico, 
          type = "text", 
          title = "Curva de Phillips Estática para o Brasil",
          out = file.path(OUTDIR, "tabela_modelo_estatico.txt"))

stargazer(modelo_estatico, 
          type = "latex", header = FALSE,
          title = "Curva de Phillips Estática para o Brasil",
          covariate.labels = c("Taxa de Desemprego"), dep.var.labels = c("Inflação Mensal (IPCA)"),
          out = file.path(OUTDIR, "tabela_modelo_estatico.tex"))

# ==============================================================================
# 8. Estimação da Curva de Phillips Dinâmica e Efeitos de Longo Prazo
# ==============================================================================
cat("\n==================================================================\n")
cat("🚀 ESTIMANDO O MODELO DINÂMICO CORRIGIDO (ITEM 5)\n")
cat("==================================================================\n\n")

base_dinamica <- base_phillips %>% arrange(data) %>% mutate(inf_lag1 = dplyr::lag(inf, 1)) %>% drop_na()
modelo_dinamico <- lm(inf ~ desemp + inf_lag1 + exp_inf_mensal, data = base_dinamica)

# Teste de Breusch-Godfrey para o Modelo Dinâmico
print(bgtest(modelo_dinamico, order = 1))

# Cálculo do Efeito de Longo Prazo
coefs <- coef(modelo_dinamico)
efeito_lp <- coefs["desemp"] / (1 - coefs["inf_lag1"])
cat("\nEfeito de LONGO PRAZO do Desemprego:", round(efeito_lp, 4), "\n\n")

# ==============================================================================
# 9. Correção de Erros-Padrão HAC (Newey-West) e Exportação Final
# ==============================================================================
cat("\n==================================================================\n")
cat("🛡️ CORREÇÃO DE ERROS-PADRÃO HAC - NEWEY-WEST (ITEM 6)\n")
cat("==================================================================\n\n")

matriz_hac <- NeweyWest(modelo_dinamico, prewhite = FALSE, adjust = TRUE)
se_hac <- sqrt(diag(matriz_hac))

stargazer(modelo_dinamico, modelo_dinamico,
          se = list(NULL, se_hac), 
          type = "text", 
          title = "Curva de Phillips Dinâmica: MQO vs. Correção HAC",
          out = file.path(OUTDIR, "tabela_modelo_dinamico.txt"))

stargazer(modelo_dinamico, modelo_dinamico,
          type = "latex", header = FALSE,
          se = list(NULL, se_hac), 
          title = "Curva de Phillips Dinâmica: MQO vs. Correção HAC",
          covariate.labels = c("Taxa de Desemprego", "Inflação Defasada (t-1)", "Expectativa de Inflação"),
          dep.var.labels = c("Inflação Mensal (IPCA)"), column.labels = c("MQO", "HAC (Newey-West)"),
          out = file.path(OUTDIR, "tabela_modelo_dinamico.tex"))

print("Script executado com sucesso. Todos os formatos (.txt e .tex) e gráficos foram salvos na pasta output!")