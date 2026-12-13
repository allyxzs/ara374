# ARA 374 — Teoria espectral de grafos em J

![logo](assets/logo.svg)

**O grafo, ouvido**

![demo](assets/demo.gif)

Um agente de teoria espectral de grafos escrito em **J** (sem
bibliotecas externas: os autovalores são calculados pelo método de
Jacobi, implementado no próprio núcleo, `src/Espectral.ijs`). Cada
grafo tem um espectro — os autovalores da matriz de adjacência `A` e
do laplaciano `L = D - A` — e, como as frequências de um instrumento,
eles contam quase tudo: quantas componentes há, se o grafo é
bipartido, quantas árvores geradoras existem, quantos passeios há de
cada comprimento e quão bem o grafo expande.

A identidade visual é a da partitura musical: pauta de cinco linhas,
clave de sol, notas cuja altura é o autovalor e barra final. O logo
desenha o grafo de Petersen como notas sobre a pauta; o gráfico
transforma dois espectros em duas pautas.

![print](assets/print.png)

## O que ele calcula

| Pergunta | Resposta do ARA 374 |
|---|---|
| Qual é o som do Petersen? | Espectro de A: 3, 1^5, -2^4; espectro de L: 0, 2^5, 5^4. Fiedler 2, energia 16, Cheeger 1. |
| Quantas árvores geradoras ele tem? | 2000, pelo determinante de um cofator do laplaciano (Kirchhoff). K10 tem 100000000 = 10^8 (Cayley); K3,3 tem 81; o cubo Q3 tem 384. |
| O zero do laplaciano diz o quê? | A multiplicidade do autovalor 0 é o nº de componentes: dois triângulos soltos têm L com espectro 0^2, 3^4 (2 componentes); 6 vértices sem arestas, 0^6 (6 componentes). |
| E a conectividade algébrica? | O segundo menor autovalor de L (valor de Fiedler): P10 tem 0,097887 — quase se parte ao meio —, C10 tem 0,381966 = 2-2cos(2π/10) e K10 tem 10. |
| Bipartido se lê no espectro? | Sim: bipartido se, e somente se, o espectro de A é simétrico em torno de zero. O cubo Q3 (3, 1^3, -1^3, -3) é; o Petersen (3, 1^5, -2^4) não é, mesmo sem triângulo nenhum — ele tem ciclo de tamanho 5. |
| Passeios? | `(A^k)[i][j]` conta os passeios de comprimento k de i até j. No Petersen, A^4 tem 810 passeios, 150 fechados; A^3 fechados são 0 (sem triângulos). No K5, A^3 tem 60 fechados = 6 × 10 triângulos. |
| Expansão? | λ* (maior \|λ\| fora ±d) do Petersen é 2 ≤ 2√2: ele é Ramanujan. A constante de Cheeger por força bruta: Petersen 1, C10 0,4, P10 0,2, K5 3. |
| Energia? | Soma dos \|λ\| de A: Petersen 16 exata, K5 8, K10 18 (= 2(n-1) para K_n), C10 12,944272, grafo vazio 0. |

![gráfico](assets/grafico.svg)

## Como rodar

Pré-requisito: o **J** (jsoftware), versão 9.7. Atenção: o
`jconsole` do J não é o `jconsole` do Java. Baixe o tarball oficial
e extraia localmente, sem instalar nada no sistema:

```sh
mkdir -p ~/j-ara374
curl -L https://www.jsoftware.com/download/j9.7/install/j9.7_linux64.tar.gz | tar xz --no-same-owner -C ~/j-ara374
chmod +x bin/ara374
./bin/ara374 demo
make test                # 90 verificações
make serve               # página-partitura em http://127.0.0.1:3740/
```

O lançador procura o J em `$J_BIN`, em
`~/j-ara374/j9.7/bin/jconsole`, em `~/j9.7/bin/jconsole` e em
`~/j*/bin/jconsole`. Linguagem principal: J.

## Comandos

```text
$ ./bin/ara374 --version
ARA 374 1.0.0
```

```text
$ ./bin/ara374 demo
ARA 374 — Teoria espectral de grafos em J
O grafo, ouvido

[1] Petersen: 10 vértices, 15 arestas, 3-regular
    espectro de A: 3,000000^1, 1,000000^5, -2,000000^4
    espectro de L: 0,000000^1, 2,000000^5, 5,000000^4
    Fiedler 2,000000 · componentes 1 · árvores geradoras 2000
    energia 16,000000 · triângulos 0 · não é bipartido
[2] Completos e ciclos têm fórmula fechada — e o Jacobi confirma
    K5: A 4,000000^1, -1,000000^4 · árvores 125 = 5^3
    C10: Fiedler 0,381966 = 2-2cos(2π/10) · árvores 10
    P10: Fiedler 0,097887 — o caminho quase se parte ao meio
[3] O zero do laplaciano conta as componentes
    dois triângulos: L 0,000000^2, 3,000000^4 → 2 componentes, Fiedler 0,000000
    6 vértices sem arestas: L 0,000000^6 → 6 componentes
[4] Bipartido se, e somente se, o espectro é simétrico
    cubo Q3: 3,000000^1, 1,000000^3, -1,000000^3, -3,000000^1 simétrico → bipartido
    Petersen: 3,000000^1, 1,000000^5, -2,000000^4 assimétrico → ciclo ímpar
[5] Passeios são potências da adjacência
    Petersen A^4: 810 passeios, 150 fechados; A^3 fechados: 0
    K5 A^3: 60 fechados = 6 × 10 triângulos
[6] Expansão: Cheeger e o buraco espectral
    Petersen h=1,000000 (corte 5 em S={1, 2, 3, 4, 5}); λ*=2,000000 ≤ 2√2
    C10 h=0,400000 · P10 h=0,200000 · K5 h=3,000000
Cada grafo soa nas suas frequências: é só ouvir o espectro.
```

Outros comandos: `espectro [grafo]`, `fiedler` (ou
`conectividade`), `arvores` (ou `kirchhoff`), `bipartido`,
`expansao`, `passeios [grafo]`, `energia`, `comparar`, `grafico`
(SVG no stdout), `logo` (SVG no stdout), `pagina` (HTML no stdout),
`api <nome> [grafo]` (JSON) e `ajuda`.

Grafos aceitos: `petersen`, `k5`, `k10`, `c6`, `c10`, `p5`, `p10`,
`k33`, `k23`, `estrela7`, `cubo`, `roda6`, `grade`,
`doistriangulos` e `vazio6`.

```text
$ ./bin/ara374 espectro c10
Espectro de C10 (ciclo) (c10)

  vértices 10 · arestas 10 · graus 2,2,2,2,2,2,2,2,2,2
  regular de grau 2

  adjacência A (decrescente):
    2,000000, 1,618034, 1,618034, 0,618034, 0,618034, -0,618034, -0,618034, -1,618034, -1,618034, -2,000000
    agrupado: 2,000000^1, 1,618034^2, 0,618034^2, -0,618034^2, -1,618034^2, -2,000000^1
  laplaciano L = D - A (crescente):
    0,000000, 0,381966, 0,381966, 1,381966, 1,381966, 2,618034, 2,618034, 3,618034, 3,618034, 4,000000
    agrupado: 0,000000^1, 0,381966^2, 1,381966^2, 2,618034^2, 3,618034^2, 4,000000^1

  componentes 1 · Fiedler 0,381966 · árvores geradoras 10
  bipartido: sim (desvio de simetria 0,000000)
  energia 12,944272 · triângulos 0
```

```text
$ ./bin/ara374 comparar
Os 15 grafos lado a lado

  grafo               n    m   reg   Fiedler  comp    árvores  bip        energia   Cheeger
  petersen           10   15     3    2,0000     1        2000  não       16,0000    1,0000
  k5                  5   10     4    5,0000     1         125  não        8,0000    3,0000
  k10                10   45     9   10,0000     1   100000000  não       18,0000    5,0000
  c6                  6    6     2    1,0000     1           6  sim         8,0000    0,6667
  c10                10   10     2    0,3820     1          10  sim        12,9443    0,4000
  p5                  5    4     -    0,3820     1           1  sim         5,4641    0,5000
  p10                10    9     -    0,0979     1           1  sim        12,0533    0,2000
  k33                 6    9     3    3,0000     1          81  sim         6,0000    1,6667
  k23                 5    6     -    2,0000     1          12  sim         4,8990    1,5000
  estrela7            7    6     -    1,0000     1           1  sim         4,8990    1,0000
  cubo                8   12     3    2,0000     1         384  sim        12,0000    1,0000
  roda6               6   10     -    2,3820     1         121  não        9,3711    1,6667
  grade               9   12     -    1,0000     1         192  sim        11,3137    1,0000
  doistriangulos      6    6     2    0,0000     2           0  não        8,0000    0,0000
  vazio6              6    0     0    0,0000     6           0  sim         0,0000    0,0000
```

## Como o núcleo funciona

`src/Espectral.ijs` constrói cada grafo a partir da lista de
arestas, monta `A` e `L = D - A` e calcula os autovalores pelo
**método de Jacobi**: rotações de Givens sucessivas anulam os
elementos fora da diagonal da matriz simétrica até a soma dos
quadrados fora da diagonal cair abaixo de 1e-24; a diagonal final
guarda os autovalores. Nada de LAPACK nem de addon: é Jacobi
clássico, escrito em J explícito, determinístico.

Sobre os espectros, o núcleo deriva:

- **componentes** = multiplicidade do 0 no espectro de L;
- **Fiedler** = segundo menor autovalor de L;
- **árvores geradoras** = determinante de um cofator de L
  (Kirchhoff), com o determinante escrito como o produto interno
  generalizado `-/ . *` do J;
- **bipartido** = desvio de simetria do espectro de A abaixo de
  1e-6, onde o desvio é `max |λi + λ(n+1-i)|`;
- **regularidade** pelos graus; **energia** = soma dos `|λ|` de A;
- **passeios** pelas potências `A^k` (produto `+/ . *`), com
  triângulos = traço(A^3)/6;
- **expansão**: λ* e o critério de Ramanujan `λ* ≤ 2√(d-1)` para
  grafos regulares, e a constante de Cheeger
  `h = min corte(S)/|S|` sobre `0 < |S| ≤ n/2`, por força bruta
  sobre todos os subconjuntos (n ≤ 10, no máximo 1022 máscaras).

Um aviso de leitura para quem for mexer no código: o J não tem
precedência de operadores — as expressões são avaliadas da direita
para a esquerda. Os parênteses no núcleo são explícitos onde isso
importa (por exemplo, `(c * akp) - (s * akq)` na rotação de Jacobi).

## Web e API

`make serve` sobe um despachante mínimo em Python (só stdlib,
`src/servidor.py`) escutando **só em 127.0.0.1:3740**. Toda a conta,
a página HTML e o JSON são gerados pelo núcleo J; o Python só recebe
a requisição e chama `bin/ara374 pagina|api ...`.

| Rota | Resposta |
|---|---|
| `GET /` | página-partitura (HTML gerado pelo núcleo) |
| `GET /api/resumo` | projeto, tema, linguagem, slogan, porta |
| `GET /api/espectro?grafo=petersen` | graus, espectros de A e L, Fiedler, componentes, árvores, bipartido, energia, Cheeger |
| `GET /api/passeios?grafo=c10` | passeios totais e fechados para k = 1..6, triângulos |
| `GET /api/fiedler` | Fiedler e componentes dos 15 grafos |
| `GET /api/arvores` | árvores geradoras dos 15 grafos |
| `GET /api/bipartido` | bipartido e desvio de simetria dos 15 grafos |
| `GET /api/expansao` | Cheeger, λ*, limite de Ramanujan dos 15 grafos |
| `GET /api/energia` | energia dos 15 grafos |
| `GET /api/comparar` | tabela completa dos 15 grafos |

Parâmetro inválido → **400**; rota desconhecida → **404**; método
diferente de GET → **405**.

```text
$ curl -s 'http://127.0.0.1:3740/api/espectro?grafo=petersen'
{"grafo":"petersen","rotulo":"Petersen","vertices":10,"arestas":15,"graus":[3,3,3,3,3,3,3,3,3,3],"espectro_adjacencia":[3.000000,1.000000,1.000000,1.000000,1.000000,1.000000,-2.000000,-2.000000,-2.000000,-2.000000],"espectro_laplaciano":[0.000000,2.000000,2.000000,2.000000,2.000000,2.000000,5.000000,5.000000,5.000000,5.000000],"fiedler":2.000000,"componentes":1,"arvores_geradoras":2000,"bipartido":false,"regular":3,"energia":16.000000,"triangulos":0,"cheeger":1.000000}
```

## Testes

```sh
make test
# 90/90 testes passaram
```

São 90 verificações em `tests/testes.sh` sobre a saída real do
núcleo: âncoras numéricas de cada comando (espectros agrupados,
Fiedler, Kirchhoff, desvio de bipartição, Cheeger, passeios,
energia), determinismo da demo, `grafico.svg` e `logo.svg` byte a
byte iguais aos gerados pelo núcleo, JSON da API e códigos de saída
de erro. As âncoras foram conferidas em Python (numpy) antes de
serem fixadas nos testes.

## Estrutura

```text
ara374/
├── bin/ara374              lançador (acha o jconsole do J)
├── src/
│   ├── Espectral.ijs       núcleo: grafos, Jacobi, espectros, Cheeger
│   ├── Main.ijs            CLI, demo, gráfico, logo, página e API
│   └── servidor.py         despachante HTTP mínimo (só 127.0.0.1)
├── tests/testes.sh         90 verificações
├── tools/make_gifs.py      demo.gif/print.png a partir da demo real
├── assets/                 logo.svg, grafico.svg, demo.gif, print.png
├── Makefile                build / test / demo / grafico / logo / serve / clean
└── .github/workflows/ci.yml
```

## Ressalvas honestas

- **Tolerâncias numéricas**: os autovalores vêm de ponto flutuante
  (Jacobi até 1e-24 fora da diagonal). Componentes contam
  `|μ| < 1e-7`; bipartido exige desvio de simetria `< 1e-6`;
  multiplicidades agrupam com tolerância `1e-6`. Nos 15 grafos os
  valores conferem com o numpy a 6 casas, mas não é aritmética
  exata.
- **Cheeger por força bruta** é exponencial: funciona porque
  n ≤ 10. Para grafos grandes, h é NP-difícil de calcular e o
  caminho é estimar pelo espectro.
- **Ramanujan pressupõe conexo**: o grafo de dois triângulos é
  2-regular e aparece na tabela de expansão só pelo λ*; quem
  denuncia a desconexão é o Cheeger dele, que é 0.
- **Grafos fixos**: os 15 grafos são clássicos e embutidos no
  núcleo; não há entrada de grafo arbitrário pela CLI (a API aceita
  só esses nomes). É um agente de demonstração da teoria, não uma
  biblioteca geral.
- **J não vem no sistema**: é preciso baixar o tarball oficial
  (acima). E cuidado para não confundir com o `jconsole` do Java,
  que pode estar no PATH — o lançador não usa o PATH justamente por
  isso.
- O servidor é um despachante de demonstração para localhost, sem
  autenticação nem TLS — não exponha a porta.

## Licença

MIT. Projeto de [allyxzs](https://github.com/allyxzs), da família ARA
de agentes matemáticos.
