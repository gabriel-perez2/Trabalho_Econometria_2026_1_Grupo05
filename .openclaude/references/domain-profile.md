# Domain Profile

## Field

**Primary:** Economia da Educação, Avaliação de Políticas Públicas, Econometria Aplicada.
**Adjacent subfields:** Economia Regional, Economia da Infraestrutura.

---

## Target Journals (ranked by tier)

| Tier | Journals |
|------|----------|
| Top field | Revista Brasileira de Economia (RBE), Estudos Econômicos |
| Strong field | Pesquisa e Planejamento Econômico (PPE), Revista Economia da ANPEC |

---

## Common Data Sources

| Dataset | Type | Access | Notes |
|---------|------|--------|-------|
| INEP (IDEB) | Censo/Admin | Público | Contém notas padronizadas e fluxo escolar. Chave: id_municipio. |
| Anatel (Backhaul) | Admin | Público | Lista infraestrutura. Municípios ausentes devem ser tratados como 0 (sem backhaul). |
| IBGE (PIB/Diretórios) | Censo/Admin | Público | Usado para controles populacionais, geográficos e econômicos. |

---

## Common Identification Strategies

| Strategy | Typical Application | Key Assumption to Defend |
|----------|-------------------|------------------------|
| MQO (Cross-section) | Efeitos de infraestrutura no IDEB (2017) | Seleção em observáveis (embora saibamos haver forte risco de viés de variável omitida e endogeneidade na alocação de backhaul). |

---

## Field Conventions

- **Programação em R:** Uso estrito do ecossistema Tidyverse (`dplyr`, `tidyr`, `readr`) para manipulação de dados.
- **Modelagem Econométrica:** Uso de pacotes padrão como `lm()` ou `fixest::feols()`.
- **Tratamento de Dados:** Ao realizar `left_join` com bases de infraestrutura (Anatel), transformar `NAs` em `0` para criar a variável *dummy*.
- **Controles Contínuos:** Variáveis com alta variância e assimetria (ex: PIB e População) devem ser transformadas via `log()` para interpretar semielasticidades e reduzir peso de *outliers*.
- **Erros-Padrão:** Sempre reportar regressões com erros-padrão robustos à heterocedasticidade (ex: HC1 ou HC3) usando pacotes como `sandwich` e `lmtest`, ou via `fixest`.

---

## Notation Conventions

| Symbol | Meaning | Anti-pattern |
|--------|---------|-------------|
| $Y_i$ | Variável dependente: IDEB do município i | Não usar $Y$ sem subscrito de município |
| $D_i$ ou $X_i$ | Variável de interesse: Dummy de Backhaul do município i | |
| $\varepsilon_i$ | Termo de erro aleatório | |

---

## Field-Specific Referee Concerns

- "Endogeneidade na alocação da infraestrutura" — Municípios mais ricos recebem backhaul primeiro.
- "Viés de variável omitida" — Fatores não observados (ex: qualidade da gestão municipal) afetam tanto a chegada da internet quanto o IDEB.
- "Causalidade" — Devemos ser modestos e afirmar que os resultados apontam correlações/associações, e não relações estritamente causais, dada a limitação do cross-section simples.