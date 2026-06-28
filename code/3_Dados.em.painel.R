# Baixando TODAS as Libraries necessárias #

 library(plm)
 library(stargazer)
 library(ggplot2)
 library(lmtest)
 library(sandwich)
 library(fixest)

# Baixando pacote de dados e Plotando lista de estatísticas dos dados
# 1 #
data('Crime', package = 'plm')

stargazer(Crime, type = 'text', title = 'Estatísticas Descritivas')

# Confirma valores de locais, anos e amostras #

length(unique(Crime$county))
lenght(unique(Crime$year))
nrow(Crime) == 90 * 7

# Tabela com dados desses parâmetros especificados #

stargazer(as.data.frame(Crime[, c("crmrte","prbarr","polpc","density","taxpc")]),
            +           type = "text", title = "Estatísticas descritivas.2")

# 2 Faz a regressão do modelo linear/ Traz o resumo do modelo/ Plota os valores em lista

pooled <- plm(log(crmrte) ~ log(prbarr) + log(polpc) +
                  +                   log(density) + log(taxpc),
                +               data = Crime, model = "pooling",
                +               index = c("county", "year"))
 summary(pooled)
 stargazer(pooled, type = "text")

# 3.a Traz um gráfico dos resíduos ao quadrado

 Crime$ucha <- residuals(pooled)
 Crime$ucha2 <- Crime$ucha^2
 Crime$ycha <- fitted(pooled)
  vars <- c("log(prbarr)" = log(Crime$prbarr),
              +           "log(polpc)"  = log(Crime$polpc),
              +           "density"     = Crime$density,
              +           "fitted"      = Crime$ycha)
 plots <- lapply(names(vars), function(nm)
  +     ggplot(Crime, aes(x = vars[[nm]], y = ucha2)) +
    +         geom_point(alpha = .4, size = .8) +
    +         geom_smooth(method = "loess", se = FALSE) +
    +         labs(x = nm, y = expression(hat(u)^2)) +
    +         theme_minimal())
 wrap_plots(plots, ncol = 2
             + + Crime$ucha  <- residuals(pooled))
            
# 3.b Teste BP #

k <- 4 
 n <- nrow(Crime)
 aux_bp <- lm(ucha2 ~ log(prbarr) + log(polpc) +
                 +                  log(density) + log(taxpc),
               +              data = Crime)
 BP <- n * summary(aux_bp)$r.squared
 pval_bp <- pchisq(BP, df = k, lower.tail = FALSE)
  c(BP = BP, critico = qchisq(0.95, k), pvalor = pval_bp)

# 3.c Teste White #

 aux_white <- lm(ucha2 ~ log(prbarr) + log(polpc) +
                    +                     I(log(prbarr)^2) + I(log(polpc)^2) +
                    +                     I(log(prbarr)*log(polpc)),
                  +                 data = Crime)
 W <- n * summary(aux_white)$r.squared
 p <- length(coef(aux_white)) - 1
 pval_w <- pchisq(W, df = p, lower.tail = FALSE)
 
 #3.d#
 
 bptest(pooled)

# 3.d Confirmação com pacotes e correção HC1 #

bptest(pooled)
bptest(pooled, ~ log(prbarr) + log(polpc) +
         I(log(prbarr)^2) + I(log(polpc)^2) +
         I(log(prbarr)*log(polpc)), data = as.data.frame(Crime))

pooled_hc1 <- coeftest(pooled, vcov = vcovHC(pooled, type = "HC1"))
stargazer(pooled, pooled_hc1, type = "text",
          column.labels = c("OLS usual", "OLS + HC1"))

# 4 Efeitos fixos within e comparação com pooled # 

fe_county <- plm(log(crmrte) ~ log(prbarr) + log(polpc) +
                   log(density) + log(taxpc),
                 data = Crime, model = "within",
                 effect = "individual",
                 index = c("county", "year"))
summary(fe_county)
stargazer(pooled, fe_county, type = "text",
          column.labels = c("Pooled OLS", "Efeitos Fixos"))

# 5 Efeitos fixos de dois sentidos #

fe_twoway <- plm(log(crmrte) ~ log(prbarr) + log(polpc) +
                   log(density) + log(taxpc),
                 data = Crime, model = "within",
                 effect = "twoways",
                 index = c("county", "year"))
summary(fe_twoway)
stargazer(fe_county, fe_twoway, type = "text",
          column.labels = c("FE condado", "FE dois sentidos"))

# 6 Erros clusterizados

fe_cl <- coeftest(fe_twoway,
                  vcov = vcovCR(fe_twoway,
                                cluster = Crime$county,
                                type = "CR1"))
stargazer(fe_twoway, fe_cl, type = "text",
          column.labels = c("FE two-way (SE usual)", "FE two-way (cluster condado)"))
