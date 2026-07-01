Econometria I - Trabalho 2026.1 (Grupo 5)

Repositório do trabalho de Econometria I (IE-UFRJ, Prof. Vitor Pereira). O projeto reúne três exercícios empíricos em R com: um de corte transversal, um de séries de tempo e um de dados em painel, sendo todos reproduzíveis a partir do code/_master.R.

Grupo:

Gabriel Perez Franco - DRE 123176457

Guilherme Coelho Barbosa - DRE 122130327

João Pedro Braúna Torres de Melo - DRE 115154221

Pedro Henrique Rosa Morais - DRE 123593895

O que foi realizado:

Questão 1 - Legados históricos e desenvolvimento municipal (corte transversal)

Pergunta: características do Brasil Império ainda explicam diferenças de renda entre os municípios hoje? A variável dependente é o log do PIB per capita municipal em 2010; as variáveis de interesse são a proporção de escravizados em 1872 e a distância à linha de Tordesilhas. Estimamos por MQO com termo quadrático, dummies regionais e interações, e reportamos três testes F.

Bases: Base dos Dados (PIB municipal, IBGE) e Censo de 1872 (escravizados, via UFMG/Base dos Dados). A distância a Tordesilhas foi calculada em R (geobr + sf).

Questão 2 - Curva de Phillips brasileira (séries de tempo)

Pergunta: como se comporta a relação inflação-desemprego no Brasil entre 2012 e 2026? Partimos do modelo estático (frágil, com forte autocorrelação) e evoluímos para a Curva de Phillips dinâmica, com inércia e expectativas, corrigindo a inferência com erros-padrão HAC (Newey-West).
Bases: SGS/API do Banco Central - IPCA (inflação), taxa de desemprego (PNAD Contínua) e expectativas de inflação (Focus).

Questão 3 - Dados em painel: crime e dissuasão

Pergunta: maior probabilidade de prisão e mais policiamento reduzem o crime? Usamos o painel de Cornwell & Trumbull (1994) - 90 condados da Carolina do Norte, 1981-1987. Estimamos MQO agrupado, diagnosticamos heterocedasticidade (Breusch-Pagan e White), avançamos para efeitos fixos de condado e de dois sentidos, e reportamos erros-padrão clusterizados.
Base: data("Crime", package = "plm") - sem download externo.

Estrutura do repositório:

code/ - códigos em R, organizados em uma pasta por questão (code/Q1/, code/Q2/, code/Q3/) mais o _master.R, que define os caminhos, carrega os pacotes e executa os scripts na ordem.
input/ - bases originais.
tmp/ - arquivos intermediários.
output/ - resultados finais: tabelas, gráficos e PDFs. As interpretações estão em output/interpretacoes/ (dois PDFs).
misc/ - evidências dos encontros presenciais em misc/encontros/.

Onde estão as interpretações:

output/interpretacoes/relatorio_q1_q2.pdf - Questões 1 e 2 (persistência histórica + Curva de Phillips).
output/interpretacoes/relatorio_q3.pdf - Questão 3 (dados em painel).

Como rodar

Abra o RProject na raiz do projeto.
Abra code/_master.R e ajuste o caminho ROOT para a pasta do projeto na sua máquina.
Rode o _master.R do início ao fim: ele carrega os pacotes (via pacman), define INPDIR/OUTDIR/TMPDIR/CODDIR e chama os scripts de cada questão na ordem correta.
