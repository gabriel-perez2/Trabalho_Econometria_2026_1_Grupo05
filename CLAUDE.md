# CLAUDE.MD -- Projeto de Econometria: QUESTAO 4 (Educação x Conectividade)

**Project:** Conectividade e Resultados Educacionais (2017)
**Institution:** UFRJ - Instituto de Economia
**Task:** Análise descritiva (MQO) cruzando conectividade (Backhaul) e IDEB.

---

## Core Principles (Regras de Ouro)
1. **NÃO modifique NADA na pasta `input/`.** Os dados originais são sagrados.
2. Todo script R ou Python deve ser salvo na pasta `code/`.
3. Bases de dados intermediárias (limpas/mescladas) devem ir para a pasta `tmp/`.
4. Tabelas finais, gráficos e relatórios gerados devem ir para a pasta `output/`.
5. Qualquer outro arquivo (referências, dicionários) fica em `misc/`.
6. Sempre comente o código detalhadamente.
7. Verifique o resultado de cada passo (se o merge deu certo, tamanho da base, etc.) antes de prosseguir.

---

## Folder Structure
[Sua-Pasta-Raiz]/
├── CLAUDE.md               # Este arquivo (regras de sistema)
├── RESEARCH_BRIEF.md       # Escopo, variáveis e pergunta de pesquisa
├── MEMORY.md               # Memória da sessão e decisões tomadas
├── input/                  # Dados brutos em .csv.gz (INTOCÁVEIS)
├── code/                   # Scripts de análise (ex: 01_limpeza.R, 02_regressao.R)
├── tmp/                    # Arquivos temporários e bases de dados processadas
├── output/                 # Tabelas, gráficos e estatísticas descritivas geradas
└── misc/                   # Dicionários e rascunhos
---

## Output Organization
- Todo o código gerado deve ser modular e salvo em `code/`.
- Ao final de uma sessão, atualize o `MEMORY.md` com o que foi feito.
