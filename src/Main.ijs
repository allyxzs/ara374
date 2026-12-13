NB. ============================================================
NB. ARA 374 — Teoria espectral de grafos em J
NB. CLI, demo, gráfico e logo em SVG, página HTML e API JSON.
NB. Toda a conta vem de src/Espectral.ijs (Jacobi próprio).
NB. Identidade visual: partitura musical — pauta, notas, clave.
NB. ============================================================

NB. carrega o núcleo que mora ao lado deste arquivo
script =. > 1 { ARGV_z_
dir =. (>: {: I. script = '/') {. script
0!:0 < dir , 'Espectral.ijs'

imprime =: monad define
  (y , LF) 1!:2 (4)
  0
)

imprimeErro =: monad define
  (y , LF) 1!:2 (5)
  0
)

NB. junta uma lista encaixotada de linhas com LF
junta =: monad define
  r =. ''
  i =. 0
  while. i < #y do.
    if. i > 0 do. r =. r , LF end.
    r =. r , > i { y
    i =. i + 1
  end.
  r
)

NB. largura pad texto (completa com espaços à direita)
pad =: dyad define
  if. (#y) < x do.
    y , (x - #y) $ ' '
  else.
    y
  end.
)

NB. largura padEsq texto (completa com espaços à esquerda)
padEsq =: dyad define
  if. (#y) < x do.
    ((x - #y) $ ' ') , y
  else.
    y
  end.
)

listaInt =: monad define
  r =. ''
  i =. 0
  while. i < #y do.
    if. i > 0 do. r =. r , ',' end.
    r =. r , inteiro i { y
    i =. i + 1
  end.
  r
)

simNao =: monad define
  if. y = 1 do. 'sim' else. 'não' end.
)

verdadeiroFalso =: monad define
  if. y = 1 do. 'true' else. 'false' end.
)

coord =: monad define
  ponto 1 fmt y
)

NB. ---------- demo ----------

demo =: monad define
  P =. grafo 'petersen'
  K5 =. grafo 'k5'
  C10 =. grafo 'c10'
  P10 =. grafo 'p10'
  DT =. grafo 'doistriangulos'
  VZ =. grafo 'vazio6'
  QB =. grafo 'cubo'
  chP =. cheeger P
  linhas =. ''
  linhas =. linhas , < 'ARA 374 — Teoria espectral de grafos em J'
  linhas =. linhas , < 'O grafo, ouvido'
  linhas =. linhas , < ''
  linhas =. linhas , < '[1] Petersen: 10 vértices, 15 arestas, 3-regular'
  linhas =. linhas , < '    espectro de A: ' , agrupado espAdj P
  linhas =. linhas , < '    espectro de L: ' , agrupado espLap P
  linhas =. linhas , < '    Fiedler ' , (fmt6 fiedler P) , ' · componentes ' , (inteiro componentes P) , ' · árvores geradoras ' , inteiro arvores P
  linhas =. linhas , < '    energia ' , (fmt6 energia P) , ' · triângulos ' , (inteiro triangulos P) , ' · não é bipartido'
    linhas =. linhas , < '[2] Completos e ciclos têm fórmula fechada — e o Jacobi confirma'
  linhas =. linhas , < '    K5: A ' , (agrupado espAdj K5) , ' · árvores ' , (inteiro arvores K5) , ' = 5^3'
  linhas =. linhas , < '    C10: Fiedler ' , (fmt6 fiedler C10) , ' = 2-2cos(2π/10) · árvores ' , inteiro arvores C10
  linhas =. linhas , < '    P10: Fiedler ' , (fmt6 fiedler P10) , ' — o caminho quase se parte ao meio'
    linhas =. linhas , < '[3] O zero do laplaciano conta as componentes'
  linhas =. linhas , < '    dois triângulos: L ' , (agrupado espLap DT) , ' → ' , (inteiro componentes DT) , ' componentes, Fiedler ' , fmt6 fiedler DT
  linhas =. linhas , < '    6 vértices sem arestas: L ' , (agrupado espLap VZ) , ' → ' , (inteiro componentes VZ) , ' componentes'
    linhas =. linhas , < '[4] Bipartido se, e somente se, o espectro é simétrico'
  linhas =. linhas , < '    cubo Q3: ' , (agrupado espAdj QB) , ' simétrico → bipartido'
  linhas =. linhas , < '    Petersen: ' , (agrupado espAdj P) , ' assimétrico → ciclo ímpar'
    linhas =. linhas , < '[5] Passeios são potências da adjacência'
  linhas =. linhas , < '    Petersen A^4: ' , (inteiro 4 passeiosTotal P) , ' passeios, ' , (inteiro 4 passeiosFechados P) , ' fechados; A^3 fechados: ' , inteiro 3 passeiosFechados P
  linhas =. linhas , < '    K5 A^3: ' , (inteiro 3 passeiosFechados K5) , ' fechados = 6 × ' , (inteiro triangulos K5) , ' triângulos'
    linhas =. linhas , < '[6] Expansão: Cheeger e o buraco espectral'
  linhas =. linhas , < '    Petersen h=' , (fmt6 > 0 { chP) , ' (corte ' , (inteiro > 2 { chP) , ' em S=' , ((> 1 { chP) mascaraTexto 10) , '); λ*=' , (fmt6 lambdaEstrela P) , ' ≤ 2√2'
  linhas =. linhas , < '    C10 h=' , (fmt6 > 0 { cheeger C10) , ' · P10 h=' , (fmt6 > 0 { cheeger P10) , ' · K5 h=' , fmt6 > 0 { cheeger K5
    linhas =. linhas , < 'Cada grafo soa nas suas frequências: é só ouvir o espectro.'
  imprime junta linhas
  0
)

NB. ---------- comandos por grafo ----------

cmdEspectro =: monad define
  A =. grafo y
  linhas =. ''
  linhas =. linhas , < 'Espectro de ' , (rotulo y) , ' (' , y , ')'
  linhas =. linhas , < ''
  linhas =. linhas , < '  vértices ' , (inteiro nvertices A) , ' · arestas ' , (inteiro narestas A) , ' · graus ' , listaInt graus A
  if. (regular A) >: 0 do.
    linhas =. linhas , < '  regular de grau ' , inteiro regular A
  else.
    linhas =. linhas , < '  não é regular'
  end.
  linhas =. linhas , < ''
  linhas =. linhas , < '  adjacência A (decrescente):'
  linhas =. linhas , < '    ' , lista6 espAdj A
  linhas =. linhas , < '    agrupado: ' , agrupado espAdj A
  linhas =. linhas , < '  laplaciano L = D - A (crescente):'
  linhas =. linhas , < '    ' , lista6 espLap A
  linhas =. linhas , < '    agrupado: ' , agrupado espLap A
  linhas =. linhas , < ''
  linhas =. linhas , < '  componentes ' , (inteiro componentes A) , ' · Fiedler ' , (fmt6 fiedler A) , ' · árvores geradoras ' , inteiro arvores A
  linhas =. linhas , < '  bipartido: ' , (simNao bipartido A) , ' (desvio de simetria ' , (fmt6 desvioBipartido A) , ')'
  linhas =. linhas , < '  energia ' , (fmt6 energia A) , ' · triângulos ' , inteiro triangulos A
  imprime junta linhas
  0
)

cmdFiedler =: monad define
  linhas =. ''
  linhas =. linhas , < 'Conectividade algébrica (valor de Fiedler μ2 do laplaciano)'
  linhas =. linhas , < ''
  linhas =. linhas , < 'μ2 > 0 se, e somente se, o grafo é conexo; quanto maior,'
  linhas =. linhas , < 'mais difícil é partir o grafo em dois pedaços.'
  linhas =. linhas , < ''
  linhas =. linhas , < '  ' , (16 pad 'grafo') , (10 padEsq 'μ2') , (14 padEsq 'componentes') , (12 padEsq 'Cheeger h')
  i =. 0
  while. i < #nomesGrafos do.
    nome =. > i { nomesGrafos
    A =. grafo nome
    linhas =. linhas , < '  ' , (16 pad nome) , (10 padEsq fmt4 fiedler A) , (14 padEsq inteiro componentes A) , (12 padEsq fmt4 > 0 { cheeger A)
    i =. i + 1
  end.
  linhas =. linhas , < ''
  linhas =. linhas , < 'O caminho P10 tem o menor μ2 positivo (0,097887): ele quase'
  linhas =. linhas , < 'se parte ao meio. O completo K10 tem o maior (10,000000).'
  imprime junta linhas
  0
)

cmdArvores =: monad define
  linhas =. ''
  linhas =. linhas , < 'Árvores geradoras pelo teorema de Kirchhoff'
  linhas =. linhas , < ''
  linhas =. linhas , < 'Apague uma linha e uma coluna do laplaciano L e tome o'
  linhas =. linhas , < 'determinante: o resultado conta as árvores geradoras.'
  linhas =. linhas , < ''
  linhas =. linhas , < '  ' , (16 pad 'grafo') , (14 padEsq 'árvores')
  i =. 0
  while. i < #nomesGrafos do.
    nome =. > i { nomesGrafos
    A =. grafo nome
    linhas =. linhas , < '  ' , (16 pad nome) , (14 padEsq inteiro arvores A)
    i =. i + 1
  end.
  linhas =. linhas , < ''
  linhas =. linhas , < 'Conferências com fórmulas fechadas:'
  linhas =. linhas , < '  K5: 125 = 5^3 e K10: 100000000 = 10^8  (Cayley: n^(n-2))'
  linhas =. linhas , < '  C6: 6 e C10: 10  (o ciclo C_n tem n árvores: tirar 1 aresta)'
  linhas =. linhas , < '  K3,3: 81 = 3^2 × 3^2  ·  caminho e estrela: 1 (já são árvores)'
  linhas =. linhas , < '  desconexo (dois triângulos, vazio): 0, como tinha de ser'
  imprime junta linhas
  0
)

cmdBipartido =: monad define
  linhas =. ''
  linhas =. linhas , < 'Bipartido se, e somente se, o espectro é simétrico'
  linhas =. linhas , < ''
  linhas =. linhas , < 'Se λ é autovalor de A num grafo bipartido, -λ também é, com'
  linhas =. linhas , < 'a mesma multiplicidade. O desvio abaixo mede o quanto o'
  linhas =. linhas , < 'espectro foge da simetria: max |λi + λ(n+1-i)|.'
  linhas =. linhas , < ''
  linhas =. linhas , < '  ' , (16 pad 'grafo') , (12 pad 'bipartido') , (16 padEsq 'desvio') , (12 padEsq 'triângulos')
  i =. 0
  while. i < #nomesGrafos do.
    nome =. > i { nomesGrafos
    A =. grafo nome
    linhas =. linhas , < '  ' , (16 pad nome) , (12 pad simNao bipartido A) , (16 padEsq fmt6 desvioBipartido A) , (12 padEsq inteiro triangulos A)
    i =. i + 1
  end.
  linhas =. linhas , < ''
  linhas =. linhas , < 'Petersen não tem triângulo nenhum, mas tem ciclo de tamanho'
  linhas =. linhas , < '5 — e o espectro denuncia: 3, 1^5, -2^4 não é simétrico.'
  imprime junta linhas
  0
)

cmdExpansao =: monad define
  linhas =. ''
  linhas =. linhas , < 'Expansão: buraco espectral, Ramanujan e Cheeger'
  linhas =. linhas , < ''
  linhas =. linhas , < 'Num grafo d-regular, λ* é o maior |λ| fora os triviais ±d.'
  linhas =. linhas , < 'Quanto menor λ*, melhor o grafo expande. O limite de'
  linhas =. linhas , < 'Alon-Boppana diz que λ* não desce de ~2√(d-1) em grafos'
  linhas =. linhas , < 'grandes; quem atinge λ* ≤ 2√(d-1) é chamado Ramanujan.'
  linhas =. linhas , < ''
  linhas =. linhas , < '  ' , (16 pad 'grafo') , (6 padEsq 'd') , (12 padEsq 'λ*') , (12 padEsq '2√(d-1)') , '  Ramanujan'
  i =. 0
  while. i < #nomesGrafos do.
    nome =. > i { nomesGrafos
    A =. grafo nome
    d =. regular A
    if. d >: 2 do.
      limite =. 2 * %: d - 1
      eh =. (lambdaEstrela A) <: limite + 1e_9
      linhas =. linhas , < '  ' , (16 pad nome) , (6 padEsq inteiro d) , (12 padEsq fmt4 lambdaEstrela A) , (12 padEsq fmt4 limite) , '  ' , simNao eh
    end.
    i =. i + 1
  end.
  linhas =. linhas , < ''
  linhas =. linhas , < '(dois triângulos é desconexo: entra na tabela só pelo λ*;'
  linhas =. linhas , < 'expansão de verdade pressupõe grafo conexo, como o Cheeger mostra)'
  linhas =. linhas , < ''
  linhas =. linhas , < 'Constante de Cheeger h = min corte(S)/|S|, |S| ≤ n/2'
  linhas =. linhas , < '(força bruta sobre todos os subconjuntos):'
  linhas =. linhas , < ''
  linhas =. linhas , < '  ' , (16 pad 'grafo') , (12 padEsq 'h') , '  conjunto S que realiza o mínimo'
  i =. 0
  while. i < #nomesGrafos do.
    nome =. > i { nomesGrafos
    A =. grafo nome
    ch =. cheeger A
    linhas =. linhas , < '  ' , (16 pad nome) , (12 padEsq fmt4 > 0 { ch) , '  ' , ((> 1 { ch) mascaraTexto nvertices A) , ' (corte ' , (inteiro > 2 { ch) , ')'
    i =. i + 1
  end.
  imprime junta linhas
  0
)

cmdPasseios =: monad define
  A =. grafo y
  linhas =. ''
  linhas =. linhas , < 'Passeios em ' , (rotulo y) , ' (' , y , '): entradas de A^k'
  linhas =. linhas , < ''
  linhas =. linhas , < '(A^k)[i][j] conta os passeios de comprimento k de i até j.'
  linhas =. linhas , < 'O traço conta os passeios fechados; traço(A^3)/6 = triângulos.'
  linhas =. linhas , < ''
  linhas =. linhas , < '  ' , (6 padEsq 'k') , (16 padEsq 'passeios') , (16 padEsq 'fechados')
  k =. 1
  while. k <: 6 do.
    linhas =. linhas , < '  ' , (6 padEsq inteiro k) , (16 padEsq inteiro k passeiosTotal A) , (16 padEsq inteiro k passeiosFechados A)
    k =. k + 1
  end.
  linhas =. linhas , < ''
  linhas =. linhas , < '  triângulos: ' , (inteiro triangulos A) , ' · fechados de comprimento 2: ' , (inteiro 2 passeiosFechados A) , ' = 2 × ' , (inteiro narestas A) , ' arestas'
  imprime junta linhas
  0
)

cmdEnergia =: monad define
  linhas =. ''
  linhas =. linhas , < 'Energia do grafo: soma dos módulos dos autovalores de A'
  linhas =. linhas , < ''
  linhas =. linhas , < '  ' , (16 pad 'grafo') , (14 padEsq 'energia') , (10 padEsq 'n') , (10 padEsq 'm')
  i =. 0
  while. i < #nomesGrafos do.
    nome =. > i { nomesGrafos
    A =. grafo nome
    linhas =. linhas , < '  ' , (16 pad nome) , (14 padEsq fmt4 energia A) , (10 padEsq inteiro nvertices A) , (10 padEsq inteiro narestas A)
    i =. i + 1
  end.
  linhas =. linhas , < ''
  linhas =. linhas , < 'Petersen tem energia 16 exata; K_n tem energia 2(n-1):'
  linhas =. linhas , < 'K5 → 8 e K10 → 18. O grafo vazio tem energia 0.'
  imprime junta linhas
  0
)

cmdComparar =: monad define
  linhas =. ''
  linhas =. linhas , < 'Os 15 grafos lado a lado'
  linhas =. linhas , < ''
  linhas =. linhas , < '  ' , (16 pad 'grafo') , (5 padEsq 'n') , (5 padEsq 'm') , (6 padEsq 'reg') , (10 padEsq 'Fiedler') , (6 padEsq 'comp') , (12 padEsq 'árvores') , (10 pad '  bip') , (10 padEsq 'energia') , (10 padEsq 'Cheeger')
  i =. 0
  while. i < #nomesGrafos do.
    nome =. > i { nomesGrafos
    A =. grafo nome
    d =. regular A
    reg =. '-'
    if. d >: 0 do. reg =. inteiro d end.
    linhas =. linhas , < '  ' , (16 pad nome) , (5 padEsq inteiro nvertices A) , (5 padEsq inteiro narestas A) , (6 padEsq reg) , (10 padEsq fmt4 fiedler A) , (6 padEsq inteiro componentes A) , (12 padEsq inteiro arvores A) , '  ' , (8 pad simNao bipartido A) , (10 padEsq fmt4 energia A) , (10 padEsq fmt4 > 0 { cheeger A)
    i =. i + 1
  end.
  imprime junta linhas
  0
)

ajuda =: monad define
  linhas =. ''
  linhas =. linhas , < 'ARA 374 — Teoria espectral de grafos em J'
  linhas =. linhas , < 'O grafo, ouvido'
  linhas =. linhas , < ''
  linhas =. linhas , < 'Uso: ./bin/ara374 <comando> [grafo]'
  linhas =. linhas , < ''
  linhas =. linhas , < 'Comandos:'
  linhas =. linhas , < '  demo              demonstração determinística'
  linhas =. linhas , < '  espectro [grafo]  autovalores de A e de L (padrão: petersen)'
  linhas =. linhas , < '  fiedler           conectividade algébrica de todos os grafos'
  linhas =. linhas , < '  arvores           árvores geradoras (Kirchhoff)'
  linhas =. linhas , < '  bipartido         simetria do espectro de todos os grafos'
  linhas =. linhas , < '  expansao          buraco espectral, Ramanujan e Cheeger'
  linhas =. linhas , < '  passeios [grafo]  passeios contados por A^k (padrão: petersen)'
  linhas =. linhas , < '  energia           energia de todos os grafos'
  linhas =. linhas , < '  comparar          tabela com os 15 grafos'
  linhas =. linhas , < '  grafico           SVG do espectro como partitura (stdout)'
  linhas =. linhas , < '  logo              SVG do logo (stdout)'
  linhas =. linhas , < '  pagina            HTML da página-partitura (stdout)'
  linhas =. linhas , < '  api <nome> [grafo]  JSON: resumo, espectro, fiedler, arvores,'
  linhas =. linhas , < '                      bipartido, expansao, passeios, energia, comparar'
  linhas =. linhas , < '  ajuda             esta ajuda'
  linhas =. linhas , < '  --version         ARA 374 1.0.0'
  linhas =. linhas , < ''
  linhas =. linhas , < 'Grafos: petersen k5 k10 c6 c10 p5 p10 k33 k23 estrela7 cubo'
  linhas =. linhas , < '        roda6 grade doistriangulos vazio6'
  linhas =. linhas , < ''
  linhas =. linhas , < 'Web: make serve  →  http://127.0.0.1:3740/ (só localhost)'
  imprime junta linhas
  0
)

NB. ---------- SVG: gráfico e logo ----------

NB. uma pauta com as notas do espectro de um grafo
NB. y = nome do grafo ; x = y do centro (λ=0) da pauta
pautaSVG =: dyad define
  centro =. x
  lam =. espAdj grafo y
  s =. ''
  NB. linhas da pauta: λ = 2, 1, 0, -1, -2 (escala de 26 px)
  i =. 0
  while. i < 5 do.
    yy =. centro + (26 * i - 2)
    s =. s , '<line x1="96" y1="' , (coord yy) , '" x2="768" y2="' , (coord yy) , '" stroke="#b8a67e" stroke-width="1"/>' , LF
    s =. s , '<text x="88" y="' , (coord yy + 4) , '" font-family="Georgia, serif" font-size="13" fill="#6b5d3f" text-anchor="end">' , (inteiro 2 - i) , '</text>' , LF
    i =. i + 1
  end.
  NB. barra inicial e final da pauta
  s =. s , '<line x1="96" y1="' , (coord centro - 52) , '" x2="96" y2="' , (coord centro + 52) , '" stroke="#6b5d3f" stroke-width="2"/>' , LF
  s =. s , '<line x1="762" y1="' , (coord centro - 52) , '" x2="762" y2="' , (coord centro + 52) , '" stroke="#6b5d3f" stroke-width="1"/>' , LF
  s =. s , '<line x1="768" y1="' , (coord centro - 52) , '" x2="768" y2="' , (coord centro + 52) , '" stroke="#6b5d3f" stroke-width="4"/>' , LF
  NB. as notas: uma por autovalor, altura proporcional a λ
  i =. 0
  while. i < #lam do.
    v =. i { lam
    cx =. 140 + (66 * i)
    cy =. centro - (26 * v)
    if. v > 2 do.
      s =. s , '<line x1="' , (coord cx - 16) , '" y1="' , (coord centro - 78) , '" x2="' , (coord cx + 16) , '" y2="' , (coord centro - 78) , '" stroke="#b8a67e" stroke-width="1"/>' , LF
    end.
    if. v < _2 do.
      s =. s , '<line x1="' , (coord cx - 16) , '" y1="' , (coord centro + 78) , '" x2="' , (coord cx + 16) , '" y2="' , (coord centro + 78) , '" stroke="#b8a67e" stroke-width="1"/>' , LF
    end.
    if. v > 0 do.
      s =. s , '<line x1="' , (coord cx - 10) , '" y1="' , (coord cy) , '" x2="' , (coord cx - 10) , '" y2="' , (coord cy + 40) , '" stroke="#26324a" stroke-width="2"/>' , LF
    else.
      s =. s , '<line x1="' , (coord cx + 10) , '" y1="' , (coord cy) , '" x2="' , (coord cx + 10) , '" y2="' , (coord cy - 40) , '" stroke="#26324a" stroke-width="2"/>' , LF
    end.
    s =. s , '<ellipse cx="' , (coord cx) , '" cy="' , (coord cy) , '" rx="11" ry="8" fill="#26324a" transform="rotate(-20 ' , (coord cx) , ' ' , (coord cy) , ')"/>' , LF
    rotuloY =. cy + 26
    if. v >: 0 do. rotuloY =. cy - 18 end.
    s =. s , '<text x="' , (coord cx) , '" y="' , (coord rotuloY) , '" font-family="Georgia, serif" font-size="13" fill="#26324a" text-anchor="middle">' , (fmt2 v) , '</text>' , LF
    i =. i + 1
  end.
  s
)

grafico =: monad define
  s =. '<svg xmlns="http://www.w3.org/2000/svg" width="820" height="470" viewBox="0 0 820 470">' , LF
  s =. s , '<rect x="0" y="0" width="820" height="470" fill="#f7f1de"/>' , LF
  s =. s , '<text x="410" y="38" font-family="Georgia, serif" font-size="26" fill="#26324a" text-anchor="middle">O espectro como partitura</text>' , LF
  s =. s , '<text x="410" y="62" font-family="Georgia, serif" font-size="15" font-style="italic" fill="#6b5d3f" text-anchor="middle">cada autovalor de A vira uma nota; a altura é λ (linhas em λ = 2, 1, 0, -1, -2)</text>' , LF
  s =. s , '<text x="96" y="92" font-family="Georgia, serif" font-size="17" fill="#26324a">Petersen — 3, 1^5, -2^4 (assimétrico: não é bipartido)</text>' , LF
  s =. s , 170 pautaSVG 'petersen'
  s =. s , '<text x="96" y="272" font-family="Georgia, serif" font-size="17" fill="#26324a">C10 — espectro simétrico em torno de zero (bipartido)</text>' , LF
  s =. s , 350 pautaSVG 'c10'
  s =. s , '<text x="410" y="448" font-family="Georgia, serif" font-size="14" fill="#6b5d3f" text-anchor="middle">ARA 374 · autovalores calculados pelo método de Jacobi em J</text>' , LF
  s =. s , '</svg>'
  imprime s
  0
)

logo =: monad define
  s =. '<svg xmlns="http://www.w3.org/2000/svg" width="820" height="240" viewBox="0 0 820 240">' , LF
  s =. s , '<rect x="0" y="0" width="820" height="240" fill="#f7f1de"/>' , LF
  NB. pauta de cinco linhas atravessando o logo
  i =. 0
  while. i < 5 do.
    yy =. 72 + (24 * i)
    s =. s , '<line x1="28" y1="' , (coord yy) , '" x2="792" y2="' , (coord yy) , '" stroke="#c9b98d" stroke-width="1"/>' , LF
    i =. i + 1
  end.
  s =. s , '<line x1="28" y1="72" x2="28" y2="168" stroke="#6b5d3f" stroke-width="2"/>' , LF
  s =. s , '<line x1="786" y1="72" x2="786" y2="168" stroke="#6b5d3f" stroke-width="1"/>' , LF
  s =. s , '<line x1="792" y1="72" x2="792" y2="168" stroke="#6b5d3f" stroke-width="4"/>' , LF
  NB. clave de sol estilizada, desenhada à mão em caminho
  s =. s , '<path d="M74 196 C52 168 58 150 74 138 C94 123 96 104 82 92 C66 78 52 92 60 108 C66 120 82 118 84 104 L84 52 C84 40 96 38 96 50" fill="none" stroke="#26324a" stroke-width="3" stroke-linecap="round"/>' , LF
  s =. s , '<line x1="84" y1="44" x2="84" y2="200" stroke="#26324a" stroke-width="2"/>' , LF
  NB. o grafo de Petersen desenhado como notas sobre a pauta:
  NB. pentágono externo (vértices 0-4) e estrela interna (5-9)
  xs =. 0 $ 0
  ys =. 0 $ 0
  i =. 0
  while. i < 5 do.
    ang =. ((_90 + (72 * i)) * o. 1) % 180
    xs =. xs , 205 + (78 * 2 o. ang)
    ys =. ys , 120 + (78 * 1 o. ang)
    i =. i + 1
  end.
  i =. 0
  while. i < 5 do.
    ang =. ((_54 + (72 * i)) * o. 1) % 180
    xs =. xs , 205 + (34 * 2 o. ang)
    ys =. ys , 120 + (34 * 1 o. ang)
    i =. i + 1
  end.
  arestas =. 15 2 $ 0 1 1 2 2 3 3 4 4 0 0 5 1 6 2 7 3 8 4 9 5 7 7 9 9 6 6 8 8 5
  i =. 0
  while. i < #arestas do.
    u =. (<i ; 0) { arestas
    v =. (<i ; 1) { arestas
    s =. s , '<line x1="' , (coord u { xs) , '" y1="' , (coord u { ys) , '" x2="' , (coord v { xs) , '" y2="' , (coord v { ys) , '" stroke="#8a7a52" stroke-width="1.5"/>' , LF
    i =. i + 1
  end.
  i =. 0
  while. i < 10 do.
    cx =. i { xs
    cy =. i { ys
    s =. s , '<line x1="' , (coord cx + 10) , '" y1="' , (coord cy) , '" x2="' , (coord cx + 10) , '" y2="' , (coord cy - 34) , '" stroke="#26324a" stroke-width="2"/>' , LF
    s =. s , '<ellipse cx="' , (coord cx) , '" cy="' , (coord cy) , '" rx="11" ry="8" fill="#26324a" transform="rotate(-20 ' , (coord cx) , ' ' , (coord cy) , ')"/>' , LF
    i =. i + 1
  end.
  s =. s , '<text x="330" y="108" font-family="Georgia, serif" font-size="46" fill="#26324a">ARA 374</text>' , LF
  s =. s , '<text x="332" y="140" font-family="Georgia, serif" font-size="21" fill="#26324a">Teoria espectral de grafos em J</text>' , LF
  s =. s , '<text x="332" y="170" font-family="Georgia, serif" font-size="19" font-style="italic" fill="#6b5d3f">O grafo, ouvido</text>' , LF
  s =. s , '</svg>'
  imprime s
  0
)

NB. ---------- página HTML ----------

pagina =: monad define
  s =. '<!DOCTYPE html>' , LF
  s =. s , '<html lang="pt-BR"><head><meta charset="utf-8">' , LF
  s =. s , '<title>ARA 374 — Teoria espectral de grafos em J</title>' , LF
  s =. s , '<style>' , LF
  s =. s , 'body{margin:0;font-family:Georgia,"Times New Roman",serif;color:#26324a;background-color:#f7f1de;background-image:repeating-linear-gradient(to bottom,transparent 0,transparent 27px,#e6d9b8 27px,#e6d9b8 28px);}' , LF
  s =. s , 'main{max-width:880px;margin:32px auto;padding:28px 36px;background:rgba(255,252,240,0.94);border:1px solid #c9b98d;box-shadow:0 2px 10px rgba(107,93,63,0.18);}' , LF
  s =. s , 'h1{margin:0 0 4px 0;font-size:34px;font-weight:normal;}' , LF
  s =. s , '.slogan{font-style:italic;color:#6b5d3f;font-size:19px;margin:0 0 18px 0;}' , LF
  s =. s , 'h2{font-size:21px;font-weight:normal;border-bottom:1px solid #c9b98d;padding-bottom:4px;margin-top:28px;}' , LF
  s =. s , 'table{border-collapse:collapse;width:100%;font-size:15px;}' , LF
  s =. s , 'th,td{border-bottom:1px solid #e0d2ab;padding:5px 8px;text-align:right;}' , LF
  s =. s , 'th:first-child,td:first-child{text-align:left;}' , LF
  s =. s , 'code{font-family:"DejaVu Sans Mono",monospace;font-size:14px;background:#f1e8cd;padding:1px 5px;}' , LF
  s =. s , '.nota{font-size:20px;color:#6b5d3f;}' , LF
  s =. s , 'footer{margin-top:30px;color:#6b5d3f;font-size:14px;border-top:1px solid #c9b98d;padding-top:10px;}' , LF
  s =. s , '</style></head><body><main>' , LF
  s =. s , '<h1><span class="nota">♪</span> ARA 374 — Teoria espectral de grafos em J</h1>' , LF
  s =. s , '<p class="slogan">O grafo, ouvido</p>' , LF
  s =. s , '<p>Cada grafo tem um espectro: os autovalores da matriz de adjacência A e do laplaciano L = D - A. Como as frequências de um instrumento, eles contam quase tudo — quantas componentes há, se o grafo é bipartido, quantas árvores geradoras existem e quão bem ele expande. Os autovalores são calculados em J pelo método de Jacobi, implementado no próprio núcleo.</p>' , LF
  P =. grafo 'petersen'
  s =. s , '<h2>O Petersen, nota a nota</h2>' , LF
  s =. s , '<p>Espectro de A: <strong>' , (agrupado espAdj P) , '</strong>. Espectro de L: <strong>' , (agrupado espLap P) , '</strong>. Conectividade algébrica (Fiedler) ' , (fmt6 fiedler P) , ', ' , (inteiro arvores P) , ' árvores geradoras, energia ' , (fmt6 energia P) , ', constante de Cheeger ' , (fmt6 > 0 { cheeger P) , '. O espectro de A não é simétrico em torno de zero: o Petersen não é bipartido, mesmo sem nenhum triângulo.</p>' , LF
  s =. s , '<h2>Os 15 grafos</h2>' , LF
  s =. s , '<table><tr><th>grafo</th><th>n</th><th>m</th><th>Fiedler</th><th>componentes</th><th>árvores</th><th>bipartido</th><th>energia</th><th>Cheeger</th></tr>' , LF
  i =. 0
  while. i < #nomesGrafos do.
    nome =. > i { nomesGrafos
    A =. grafo nome
    s =. s , '<tr><td>' , nome , '</td><td>' , (inteiro nvertices A) , '</td><td>' , (inteiro narestas A) , '</td><td>' , (fmt4 fiedler A) , '</td><td>' , (inteiro componentes A) , '</td><td>' , (inteiro arvores A) , '</td><td>' , (simNao bipartido A) , '</td><td>' , (fmt4 energia A) , '</td><td>' , (fmt4 > 0 { cheeger A) , '</td></tr>' , LF
    i =. i + 1
  end.
  s =. s , '</table>' , LF
  s =. s , '<h2>API JSON</h2>' , LF
  s =. s , '<p><code>GET /api/resumo</code> · <code>GET /api/espectro?grafo=petersen</code> · <code>GET /api/fiedler</code> · <code>GET /api/arvores</code> · <code>GET /api/bipartido</code> · <code>GET /api/expansao</code> · <code>GET /api/passeios?grafo=c10</code> · <code>GET /api/energia</code> · <code>GET /api/comparar</code></p>' , LF
  s =. s , '<p>Grafos aceitos: petersen, k5, k10, c6, c10, p5, p10, k33, k23, estrela7, cubo, roda6, grade, doistriangulos, vazio6.</p>' , LF
  s =. s , '<footer>ARA 374 · projeto de allyxzs · licença MIT · servidor de demonstração só em 127.0.0.1:3740</footer>' , LF
  s =. s , '</main></body></html>'
  imprime s
  0
)

NB. ---------- API JSON ----------

jsonGrafo =: monad define
  A =. grafo y
  ch =. cheeger A
  r =. '{"grafo":"' , y , '","rotulo":"' , (rotulo y) , '"'
  r =. r , ',"vertices":' , inteiro nvertices A
  r =. r , ',"arestas":' , inteiro narestas A
  r =. r , ',"graus":[' , (listaInt graus A) , ']'
  r =. r , ',"espectro_adjacencia":[' , (listaj espAdj A) , ']'
  r =. r , ',"espectro_laplaciano":[' , (listaj espLap A) , ']'
  r =. r , ',"fiedler":' , fmtj fiedler A
  r =. r , ',"componentes":' , inteiro componentes A
  r =. r , ',"arvores_geradoras":' , inteiro arvores A
  r =. r , ',"bipartido":' , verdadeiroFalso bipartido A
  d =. regular A
  if. d >: 0 do.
    r =. r , ',"regular":' , inteiro d
  else.
    r =. r , ',"regular":null'
  end.
  r =. r , ',"energia":' , fmtj energia A
  r =. r , ',"triangulos":' , inteiro triangulos A
  r =. r , ',"cheeger":' , fmtj > 0 { ch
  r , '}'
)

NB. api nome grafo -> código de saída (0 ok, 2 parâmetro, 3 rota)
api =: dyad define
  nome =. x
  grafoNome =. y
  if. nome -: 'resumo' do.
    imprime '{"projeto":"ARA 374","tema":"teoria espectral de grafos","linguagem":"J","slogan":"O grafo, ouvido","porta":3740,"versao":"1.0.0"}'
    0
  elseif. (nome -: 'espectro') +. (nome -: 'passeios') do.
    A =. grafo grafoNome
    if. (#A) = 0 do.
      imprime '{"erro":"grafo desconhecido"}'
      2
    elseif. nome -: 'espectro' do.
      imprime jsonGrafo grafoNome
      0
    else.
      r =. '{"grafo":"' , grafoNome , '","passeios":['
      k =. 1
      while. k <: 6 do.
        if. k > 1 do. r =. r , ',' end.
        r =. r , '{"k":' , (inteiro k) , ',"total":' , (inteiro k passeiosTotal A) , ',"fechados":' , (inteiro k passeiosFechados A) , '}'
        k =. k + 1
      end.
      r =. r , '],"triangulos":' , (inteiro triangulos A) , '}'
      imprime r
      0
    end.
  elseif. (nome -: 'fiedler') +. (nome -: 'arvores') +. (nome -: 'bipartido') +. (nome -: 'energia') +. (nome -: 'expansao') +. (nome -: 'comparar') do.
    r =. '{"grafos":['
    i =. 0
    while. i < #nomesGrafos do.
      g =. > i { nomesGrafos
      A =. grafo g
      if. i > 0 do. r =. r , ',' end.
      r =. r , '{"grafo":"' , g , '"'
      if. nome -: 'fiedler' do.
        r =. r , ',"fiedler":' , (fmtj fiedler A) , ',"componentes":' , inteiro componentes A
      elseif. nome -: 'arvores' do.
        r =. r , ',"arvores_geradoras":' , inteiro arvores A
      elseif. nome -: 'bipartido' do.
        r =. r , ',"bipartido":' , (verdadeiroFalso bipartido A) , ',"desvio_simetria":' , fmtj desvioBipartido A
      elseif. nome -: 'energia' do.
        r =. r , ',"energia":' , fmtj energia A
      elseif. nome -: 'expansao' do.
        d =. regular A
        r =. r , ',"cheeger":' , fmtj > 0 { cheeger A
        if. d >: 2 do.
          limite =. 2 * %: d - 1
          r =. r , ',"regular":' , (inteiro d) , ',"lambda_estrela":' , (fmtj lambdaEstrela A) , ',"limite_ramanujan":' , (fmtj limite) , ',"ramanujan":' , verdadeiroFalso (lambdaEstrela A) <: limite + 1e_9
        else.
          r =. r , ',"regular":null,"lambda_estrela":null,"limite_ramanujan":null,"ramanujan":null'
        end.
      else.
        r =. r , ',"vertices":' , (inteiro nvertices A) , ',"arestas":' , (inteiro narestas A) , ',"fiedler":' , (fmtj fiedler A) , ',"componentes":' , (inteiro componentes A) , ',"arvores_geradoras":' , (inteiro arvores A) , ',"bipartido":' , (verdadeiroFalso bipartido A) , ',"energia":' , (fmtj energia A) , ',"cheeger":' , fmtj > 0 { cheeger A
      end.
      r =. r , '}'
      i =. i + 1
    end.
    r =. r , ']}'
    imprime r
    0
  else.
    imprime '{"erro":"rota desconhecida"}'
    3
  end.
)

NB. ---------- despacho principal ----------

principal =: monad define
  args =. 2 }. ARGV_z_
  if. (#args) = 0 do.
    ajuda 0
    0
  else.
    cmd =. > {. args
    arg2 =. 'petersen'
    if. (#args) > 1 do. arg2 =. > 1 { args end.
    if. (cmd -: '--version') +. (cmd -: 'versao') do.
      imprime 'ARA 374 1.0.0'
      0
    elseif. cmd -: 'demo' do.
      demo 0
    elseif. cmd -: 'ajuda' do.
      ajuda 0
    elseif. cmd -: 'espectro' do.
      if. (#grafo arg2) = 0 do.
        imprimeErro 'Erro: grafo desconhecido: ' , arg2
        2
      else.
        cmdEspectro arg2
      end.
    elseif. cmd -: 'passeios' do.
      if. (#grafo arg2) = 0 do.
        imprimeErro 'Erro: grafo desconhecido: ' , arg2
        2
      else.
        cmdPasseios arg2
      end.
    elseif. (cmd -: 'fiedler') +. (cmd -: 'conectividade') do.
      cmdFiedler 0
    elseif. (cmd -: 'arvores') +. (cmd -: 'kirchhoff') do.
      cmdArvores 0
    elseif. cmd -: 'bipartido' do.
      cmdBipartido 0
    elseif. cmd -: 'expansao' do.
      cmdExpansao 0
    elseif. cmd -: 'energia' do.
      cmdEnergia 0
    elseif. cmd -: 'comparar' do.
      cmdComparar 0
    elseif. cmd -: 'grafico' do.
      grafico 0
    elseif. cmd -: 'logo' do.
      logo 0
    elseif. cmd -: 'pagina' do.
      pagina 0
    elseif. cmd -: 'api' do.
      if. (#args) < 2 do.
        imprime '{"erro":"falta o nome da rota"}'
        2
      else.
        grafoNome =. 'petersen'
        if. (#args) > 2 do. grafoNome =. > 2 { args end.
        (> 1 { args) api grafoNome
      end.
    else.
      imprimeErro 'Erro: comando desconhecido: ' , cmd
      imprimeErro 'Use ./bin/ara374 ajuda'
      2
    end.
  end.
)

NB. roda protegido: qualquer erro inesperado vira código 2,
NB. sem cair no prompt interativo do jconsole
executa =: monad define
  try.
    principal 0
  catch.
    imprimeErro 'Erro interno do núcleo J.'
    2
  end.
)

2!:55 executa 0
