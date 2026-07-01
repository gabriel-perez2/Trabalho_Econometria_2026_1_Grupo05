# Objetivo: testes F da Q1 (item 6)
# Inputs : modelo m1 (rodar 4_regressoes.R antes para m1 existir)
library(car)

# Teste (a) - significância conjunta das dummies regionais
teste_a <- linearHypothesis(m1, c(
  "regiaoCentro-Oeste = 0",
  "regiaoNordeste = 0",
  "regiaoNorte = 0",
  "regiaoSul = 0"
))
print(teste_a)

# Teste (b) - igualdade entre regiões (duas igualdades simultâneas)
teste_b <- linearHypothesis(m1, c(
  "regiaoNordeste = regiaoNorte",
  "regiaoSul = regiaoCentro-Oeste"
))
print(teste_b)

# média amostral da distância (na escala usada no modelo: centenas de km)
x_bar <- mean(dados$dist_100, na.rm = TRUE)
print(x_bar)   # anota esse valor

# Teste (c) - derivada média = 0, interação = 0, quadrático = 0 (3 restrições)
teste_c <- linearHypothesis(m1, c(
  paste0("dist_100 + ", 2 * x_bar, "*I(dist_100^2) = 0"),  # derivada média
  "dist_100:regiaoNordeste = 0",                            # uma interação
  "I(dist_100^2) = 0"                                       # o quadrático
))
print(teste_c)

# resumo dos testes t dos coeficientes
summary(m1)
summary(m2)
