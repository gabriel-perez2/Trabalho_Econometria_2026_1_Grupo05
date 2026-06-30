# Impacto da Infraestrutura de Backhaul no IDEB Municipal (2017)

## Pergunta de pesquisa
Qual é a relação entre a presença de infraestrutura de banda larga/conectividade e o desempenho educacional (IDEB) nos anos finais do ensino fundamental da rede pública dos municípios brasileiros em 2017?

## Literatura
Dialoga com a literatura de economia da educação e infraestrutura tecnológica; contribui para o debate sobre como o acesso à internet de alta capacidade nos municípios pode (ou não) se refletir na qualidade do ensino público.

## Dados
**1. Base do IDEB (br_inep_ideb_municipio.csv.gz)**
- **Fonte:** INEP / Base dos Dados.
- **Uso:** Nossa variável dependente (Y). Filtrar `ano == 2017`, `rede == "publica"` e `ensino == "fundamental_anos_finais"`. Extrair o `ideb` e a chave `id_municipio`.

**2. Base do Backhaul/Anatel (br_anatel_banda_larga_fixa_backhaul.csv.gz)**
- **Fonte:** Anatel / Base dos Dados.
- **Uso:** Nossa variável de interesse (X). Lista apenas municípios atendidos. Faremos um `left_join` pela chave `id_municipio`. Quem for cruzado recebe `backhaul_dummy = 1`. Os NAs gerados no join devem ser transformados em `backhaul_dummy = 0` (não atendidos).

**3. Base do PIB Municipal (br_ibge_pib_municipio.csv.gz)**
- **Fonte:** IBGE / Base dos Dados.
- **Uso:** Controle econômico. Filtrar `ano == 2017`. Extrair o `pib` total.

**4. Diretório de Municípios - IBGE (br_bd_diretorios_brasil_municipio.csv.gz)**
- **Fonte:** IBGE / Base dos Dados.
- **Uso:** Controles geográficos e demográficos. Extrair `populacao` e `area`. 
- **Criação de Variáveis:** - `log_pib_per_capita` = log(pib / populacao)
  - `densidade` = populacao / area

## Estrategia empirica
Estimação via Mínimos Quadrados Ordinários (MQO/OLS) para cross-section do ano de 2017. 
Modelo base: `IDEB_i = β0 + β1*backhaul_dummy_i + β2*log_pib_per_capita_i + β3*densidade_i + ε_i`

## Limitacoes (honestas)
Possível viés de variável omitida e endogeneidade na alocação de infraestrutura. A instalação de backhaul não é aleatória; municípios mais ricos, politicamente influentes ou com maior potencial econômico atraem a infraestrutura primeiro. Como a análise atual é cross-section (apenas 2017), os resultados revelam correlações e associações, mas não podemos reivindicar causalidade estrita.

## Secoes em revisao -- TRABALHE UMA DE CADA VEZ
1. Script R para Tratamento de Dados (Aguardando minhas instruções para iniciar).

## Secoes FINAIS -- nao mexer
- [Relatório Final / Tabelas e Gráficos]