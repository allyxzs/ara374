#!/bin/sh
# testes.sh — harness do ARA 374 (sh puro, sem framework).
# Cada verificação roda o núcleo J e confere um trecho exato da
# saída (âncoras numéricas conferidas antes em Python/numpy).
# Sai com 0 se tudo passar, 1 se algo falhar.
set -u
DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$DIR" || exit 1
BIN=./bin/ara374
TOTAL=0
FALHAS=0

# confere <nome> <trecho> <comando...> — espera sucesso e trecho
confere() {
  nome=$1; trecho=$2; shift 2
  TOTAL=$((TOTAL + 1))
  saida=$("$@" 2>/dev/null)
  codigo=$?
  if [ "$codigo" -ne 0 ]; then
    echo "FALHOU: $nome (código $codigo)"
    FALHAS=$((FALHAS + 1))
    return
  fi
  case "$saida" in
    *"$trecho"*) ;;
    *)
      echo "FALHOU: $nome (não achei: $trecho)"
      FALHAS=$((FALHAS + 1))
      ;;
  esac
}

# confere_codigo <nome> <código esperado> <comando...>
confere_codigo() {
  nome=$1; esperado=$2; shift 2
  TOTAL=$((TOTAL + 1))
  "$@" >/dev/null 2>&1
  codigo=$?
  if [ "$codigo" -ne "$esperado" ]; then
    echo "FALHOU: $nome (código $codigo, esperado $esperado)"
    FALHAS=$((FALHAS + 1))
  fi
}

# versão, demo e determinismo
confere "versão" "ARA 374 1.0.0" $BIN --version
TOTAL=$((TOTAL + 1))
if [ "$($BIN demo)" != "$($BIN demo)" ]; then
  echo "FALHOU: demo determinística"
  FALHAS=$((FALHAS + 1))
fi
confere "demo título" "Teoria espectral de grafos em J" $BIN demo
confere "demo slogan" "O grafo, ouvido" $BIN demo
confere "demo petersen A" "espectro de A: 3,000000^1, 1,000000^5, -2,000000^4" $BIN demo
confere "demo petersen L" "espectro de L: 0,000000^1, 2,000000^5, 5,000000^4" $BIN demo
confere "demo fiedler petersen" "Fiedler 2,000000 · componentes 1 · árvores geradoras 2000" $BIN demo
confere "demo energia petersen" "energia 16,000000 · triângulos 0" $BIN demo
confere "demo k5" "K5: A 4,000000^1, -1,000000^4 · árvores 125 = 5^3" $BIN demo
confere "demo c10 fiedler" "C10: Fiedler 0,381966" $BIN demo
confere "demo p10 fiedler" "P10: Fiedler 0,097887" $BIN demo
confere "demo dois triângulos" "dois triângulos: L 0,000000^2, 3,000000^4 → 2 componentes" $BIN demo
confere "demo vazio" "6 vértices sem arestas: L 0,000000^6 → 6 componentes" $BIN demo
confere "demo cubo" "cubo Q3: 3,000000^1, 1,000000^3, -1,000000^3, -3,000000^1 simétrico" $BIN demo
confere "demo passeios petersen" "Petersen A^4: 810 passeios, 150 fechados; A^3 fechados: 0" $BIN demo
confere "demo passeios k5" "K5 A^3: 60 fechados = 6 × 10 triângulos" $BIN demo
confere "demo cheeger petersen" "Petersen h=1,000000 (corte 5 em S={1, 2, 3, 4, 5})" $BIN demo
confere "demo cheeger outros" "C10 h=0,400000 · P10 h=0,200000 · K5 h=3,000000" $BIN demo

# espectro por grafo
confere "espectro petersen graus" "vértices 10 · arestas 15 · graus 3,3,3,3,3,3,3,3,3,3" $BIN espectro
confere "espectro petersen regular" "regular de grau 3" $BIN espectro petersen
confere "espectro petersen não bipartido" "bipartido: não (desvio de simetria 2,000000)" $BIN espectro petersen
confere "espectro c10 A" "2,000000, 1,618034, 1,618034, 0,618034, 0,618034, -0,618034" $BIN espectro c10
confere "espectro c10 L" "0,000000, 0,381966, 0,381966, 1,381966, 1,381966, 2,618034" $BIN espectro c10
confere "espectro c10 energia" "energia 12,944272 · triângulos 0" $BIN espectro c10
confere "espectro p5 A" "agrupado: 1,732051^1, 1,000000^1, 0,000000^1, -1,000000^1, -1,732051^1" $BIN espectro p5
confere "espectro p5 não regular" "não é regular" $BIN espectro p5
confere "espectro k33 A" "agrupado: 3,000000^1, 0,000000^4, -3,000000^1" $BIN espectro k33
confere "espectro k23 A" "agrupado: 2,449490^1, 0,000000^3, -2,449490^1" $BIN espectro k23
confere "espectro estrela L" "agrupado: 0,000000^1, 1,000000^5, 7,000000^1" $BIN espectro estrela7
confere "espectro roda A" "agrupado: 3,449490^1, 0,618034^2, -1,449490^1, -1,618034^2" $BIN espectro roda6
confere "espectro grade A" "agrupado: 2,828427^1, 1,414214^2, 0,000000^3, -1,414214^2, -2,828427^1" $BIN espectro grade
confere "espectro grade árvores" "árvores geradoras 192" $BIN espectro grade
confere "espectro vazio componentes" "componentes 6 · Fiedler 0,000000 · árvores geradoras 0" $BIN espectro vazio6

# fiedler / conectividade
confere "fiedler p10" "p10                 0,0979" $BIN fiedler
confere "fiedler k10" "k10                10,0000" $BIN fiedler
confere "fiedler doistriangulos" "doistriangulos      0,0000             2" $BIN fiedler
confere "fiedler roda" "roda6               2,3820" $BIN fiedler

# árvores de Kirchhoff
confere "árvores petersen" "petersen                  2000" $BIN arvores
confere "árvores k10" "k10                  100000000" $BIN arvores
confere "árvores k33" "k33                         81" $BIN arvores
confere "árvores cubo" "cubo                       384" $BIN arvores
confere "árvores roda" "roda6                      121" $BIN arvores
confere "árvores cayley" "K5: 125 = 5^3 e K10: 100000000 = 10^8" $BIN arvores

# bipartido
confere "bipartido petersen" "petersen        não                2,000000           0" $BIN bipartido
confere "bipartido k5" "k5              não                3,000000          10" $BIN bipartido
confere "bipartido cubo" "cubo            sim                 0,000000           0" $BIN bipartido
confere "bipartido roda desvio" "roda6           não                1,831456           5" $BIN bipartido
confere "bipartido grade" "grade           sim" $BIN bipartido

# expansão
confere "expansão petersen ramanujan" "petersen             3      2,0000      2,8284  sim" $BIN expansao
confere "expansão c10 lambda" "c10                  2      1,6180      2,0000  sim" $BIN expansao
confere "expansão k33 lambda" "k33                  3      0,0000      2,8284  sim" $BIN expansao
confere "cheeger c6" "c6                    0,6667  {1, 2, 3} (corte 2)" $BIN expansao
confere "cheeger k23" "k23                   1,5000  {1, 3} (corte 3)" $BIN expansao
confere "cheeger estrela" "estrela7              1,0000  {2} (corte 1)" $BIN expansao
confere "cheeger grade" "grade                 1,0000  {1, 2, 3} (corte 3)" $BIN expansao

# passeios
confere "passeios petersen k4" "4             810             150" $BIN passeios petersen
confere "passeios petersen k6" "6            7290             990" $BIN passeios petersen
confere "passeios c10 k4" "4             160              60" $BIN passeios c10
confere "passeios k5 triângulos" "triângulos: 10 · fechados de comprimento 2: 20 = 2 × 10 arestas" $BIN passeios k5

# energia e comparar
confere "energia petersen" "petersen               16,0000" $BIN energia
confere "energia c10" "c10                    12,9443" $BIN energia
confere "energia roda" "roda6                   9,3711" $BIN energia
confere "comparar petersen" "petersen           10   15     3    2,0000     1        2000" $BIN comparar
confere "comparar vazio" "vazio6              6    0     0    0,0000     6           0  sim" $BIN comparar

# gráfico e logo byte a byte
TOTAL=$((TOTAL + 1))
if ! $BIN grafico | cmp -s - assets/grafico.svg; then
  echo "FALHOU: grafico.svg difere do gerado pelo núcleo"
  FALHAS=$((FALHAS + 1))
fi
TOTAL=$((TOTAL + 1))
if ! $BIN logo | cmp -s - assets/logo.svg; then
  echo "FALHOU: logo.svg difere do gerado pelo núcleo"
  FALHAS=$((FALHAS + 1))
fi
confere "grafico título" "O espectro como partitura" $BIN grafico
confere "logo slogan" "O grafo, ouvido" $BIN logo
confere "pagina título" "ARA 374 — Teoria espectral de grafos em J" $BIN pagina
confere "pagina tabela petersen" "<td>petersen</td><td>10</td><td>15</td><td>2,0000</td>" $BIN pagina
confere "ajuda comandos" "espectro [grafo]" $BIN ajuda

# API JSON
confere "api resumo" '"projeto":"ARA 374","tema":"teoria espectral de grafos","linguagem":"J"' $BIN api resumo
confere "api resumo porta" '"porta":3740,"versao":"1.0.0"' $BIN api resumo
confere "api espectro petersen" '"espectro_adjacencia":[3.000000,1.000000,1.000000,1.000000,1.000000,1.000000,-2.000000' $BIN api espectro petersen
confere "api espectro laplaciano" '"espectro_laplaciano":[0.000000,2.000000' $BIN api espectro petersen
confere "api espectro valores" '"fiedler":2.000000,"componentes":1,"arvores_geradoras":2000,"bipartido":false,"regular":3,"energia":16.000000' $BIN api espectro petersen
confere "api espectro c10 bipartido" '"bipartido":true,"regular":2' $BIN api espectro c10
confere "api passeios c10" '{"k":4,"total":160,"fechados":60}' $BIN api passeios c10
confere "api fiedler p10" '{"grafo":"p10","fiedler":0.097887,"componentes":1}' $BIN api fiedler
confere "api arvores k10" '{"grafo":"k10","arvores_geradoras":100000000}' $BIN api arvores
confere "api bipartido petersen" '{"grafo":"petersen","bipartido":false,"desvio_simetria":2.000000}' $BIN api bipartido
confere "api energia grade" '{"grafo":"grade","energia":11.313708}' $BIN api energia
confere "api expansao petersen" '"cheeger":1.000000,"regular":3,"lambda_estrela":2.000000,"limite_ramanujan":2.828427,"ramanujan":true' $BIN api expansao
confere "api comparar vazio" '{"grafo":"vazio6","vertices":6,"arestas":0,"fiedler":0.000000,"componentes":6,"arvores_geradoras":0' $BIN api comparar

# códigos de erro
confere_codigo "grafo desconhecido espectro" 2 $BIN espectro xyz
confere_codigo "grafo desconhecido passeios" 2 $BIN passeios xyz
confere_codigo "comando desconhecido" 2 $BIN foo
confere_codigo "api grafo desconhecido" 2 $BIN api espectro xyz
confere_codigo "api sem nome" 2 $BIN api
confere_codigo "api rota desconhecida" 3 $BIN api nada

echo "$((TOTAL - FALHAS))/$TOTAL testes passaram"
if [ "$FALHAS" -ne 0 ]; then
  exit 1
fi
