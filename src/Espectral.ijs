NB. ============================================================
NB. ARA 374 — Teoria espectral de grafos em J
NB. Núcleo matemático: matriz de adjacência e laplaciano,
NB. autovalores pelo método de Jacobi (implementado aqui, sem
NB. biblioteca externa), conectividade algébrica (Fiedler),
NB. componentes, árvores geradoras (Kirchhoff), bipartição pelo
NB. espectro, regularidade, expansão/Cheeger, passeios (A^k)
NB. e energia do grafo.
NB.
NB. Atenção à leitura do J: não há precedência de operadores;
NB. as expressões são avaliadas da direita para a esquerda.
NB. Por isso os parênteses abaixo são explícitos onde importa.
NB. ============================================================

NB. ---------- formatação de números (vírgula decimal) ----------

NB. casas fmt valor  ->  texto com casas decimais, ex.: 6 fmt 3.14159
fmt =: dyad define
  casas =. x
  sinal =. ''
  if. y < 0 do. sinal =. '-' end.
  esc =. <. 0.5 + (|y) * 10 ^ casas
  if. esc = 0 do. sinal =. '' end.
  pot =. 10 ^ casas
  inteiro =. <. esc % pot
  frac =. esc - (inteiro * pot)
  if. casas = 0 do.
    sinal , ": inteiro
  else.
    fr =. (-casas) {. '0000000000' , ": frac
    sinal , (": inteiro) , ',' , fr
  end.
)

fmt6 =: monad define
  6 fmt y
)

fmt4 =: monad define
  4 fmt y
)

fmt2 =: monad define
  2 fmt y
)

NB. inteiro arredondado como texto, com '-' (o ": do J usa '_')
inteiro =: monad define
  v =. <. 0.5 + |y
  if. (y < 0) *. (v > 0) do.
    '-' , ": v
  else.
    ": v
  end.
)

NB. troca vírgula por ponto (para JSON)
ponto =: monad define
  r =. ''
  i =. 0
  while. i < #y do.
    c =. i { y
    if. c = ',' do. c =. '.' end.
    r =. r , c
    i =. i + 1
  end.
  r
)

fmtj =: monad define
  ponto 6 fmt y
)

NB. lista de valores formatados, separados por ', '
lista6 =: monad define
  r =. ''
  i =. 0
  while. i < #y do.
    if. i > 0 do. r =. r , ', ' end.
    r =. r , fmt6 i { y
    i =. i + 1
  end.
  r
)

listaj =: monad define
  r =. ''
  i =. 0
  while. i < #y do.
    if. i > 0 do. r =. r , ',' end.
    r =. r , fmtj i { y
    i =. i + 1
  end.
  r
)

NB. espectro agrupado por multiplicidade: 3,000000^1, 1,000000^5, ...
NB. (espera os autovalores já ordenados; tolerância 1e-6)
agrupado =: monad define
  r =. ''
  i =. 0
  n =. #y
  while. i < n do.
    v =. i { y
    j =. i
    continua =. 1
    while. continua = 1 do.
      if. j >: n do.
        continua =. 0
      elseif. (|v - (j { y)) < 1e_6 do.
        j =. j + 1
      else.
        continua =. 0
      end.
    end.
    if. i > 0 do. r =. r , ', ' end.
    r =. r , (fmt6 v) , '^' , ": j - i
    i =. j
  end.
  r
)

NB. ---------- construção de grafos ----------

NB. n mkadj arestas  ->  matriz de adjacência n x n
NB. arestas é uma matriz m x 2 de vértices 0..n-1
mkadj =: dyad define
  n =. x
  A =. (n , n) $ 0
  i =. 0
  while. i < #y do.
    u =. (<i ; 0) { y
    v =. (<i ; 1) { y
    A =. 1 (<u ; v) } A
    A =. 1 (<v ; u) } A
    i =. i + 1
  end.
  A
)

NB. caminho P_n: 0-1-2-...-(n-1)
arestasCaminho =: monad define
  e =. 0 2 $ 0
  i =. 0
  while. i < y - 1 do.
    e =. e , i , (i + 1)
    i =. i + 1
  end.
  ((y - 1) , 2) $ , e
)

NB. ciclo C_n
arestasCiclo =: monad define
  e =. arestasCaminho y
  e , (y - 1) , 0
)

NB. completo K_n
arestasCompleto =: monad define
  e =. 0 $ 0
  i =. 0
  while. i < y do.
    j =. i + 1
    while. j < y do.
      e =. e , i , j
      j =. j + 1
    end.
    i =. i + 1
  end.
  (((#e) % 2) , 2) $ e
)

NB. bipartido completo K_{a,b}: parte A = 0..a-1, parte B = a..a+b-1
arestasBipartido =: dyad define
  e =. 0 $ 0
  i =. 0
  while. i < x do.
    j =. 0
    while. j < y do.
      e =. e , i , (x + j)
      j =. j + 1
    end.
    i =. i + 1
  end.
  ((x * y) , 2) $ e
)

NB. estrela com n vértices: centro 0 ligado a todos os outros
arestasEstrela =: monad define
  e =. 0 $ 0
  i =. 1
  while. i < y do.
    e =. e , 0 , i
    i =. i + 1
  end.
  ((y - 1) , 2) $ e
)

NB. roda W_n: centro 0 e ciclo 1..n-1
arestasRoda =: monad define
  e =. arestasEstrela y
  i =. 1
  while. i < y do.
    prox =. 1 + (y - 1) | i
    e =. e , i , prox
    i =. i + 1
  end.
  e
)

NB. grade 3x3 (vértices em linhas: 0 1 2 / 3 4 5 / 6 7 8)
arestasGrade =: monad define
  e =. 0 $ 0
  lin =. 0
  while. lin < 3 do.
    col =. 0
    while. col < 3 do.
      v =. (3 * lin) + col
      if. col < 2 do. e =. e , v , (v + 1) end.
      if. lin < 2 do. e =. e , v , (v + 3) end.
      col =. col + 1
    end.
    lin =. lin + 1
  end.
  (((#e) % 2) , 2) $ e
)

NB. nomes aceitos (ordem da tabela comparativa)
nomesGrafos =: <;._1 ';petersen;k5;k10;c6;c10;p5;p10;k33;k23;estrela7;cubo;roda6;grade;doistriangulos;vazio6'

rotulo =: monad define
  if. y -: 'petersen' do. 'Petersen'
  elseif. y -: 'k5' do. 'K5 (completo)'
  elseif. y -: 'k10' do. 'K10 (completo)'
  elseif. y -: 'c6' do. 'C6 (ciclo)'
  elseif. y -: 'c10' do. 'C10 (ciclo)'
  elseif. y -: 'p5' do. 'P5 (caminho)'
  elseif. y -: 'p10' do. 'P10 (caminho)'
  elseif. y -: 'k33' do. 'K3,3 (bipartido completo)'
  elseif. y -: 'k23' do. 'K2,3 (bipartido completo)'
  elseif. y -: 'estrela7' do. 'estrela com 7 vértices'
  elseif. y -: 'cubo' do. 'cubo Q3'
  elseif. y -: 'roda6' do. 'roda W6'
  elseif. y -: 'grade' do. 'grade 3x3'
  elseif. y -: 'doistriangulos' do. 'dois triângulos soltos'
  elseif. y -: 'vazio6' do. '6 vértices sem arestas'
  else. y
  end.
)

NB. grafo nome  ->  matriz de adjacência (0x0 se nome desconhecido)
grafo =: monad define
  if. y -: 'petersen' do.
    NB. ciclo externo 0-1-2-3-4, estrela interna 5-7-9-6-8-5,
    NB. raios i -- i+5
    10 mkadj 15 2 $ 0 1 1 2 2 3 3 4 4 0 0 5 1 6 2 7 3 8 4 9 5 7 7 9 9 6 6 8 8 5
  elseif. y -: 'k5' do. 5 mkadj arestasCompleto 5
  elseif. y -: 'k10' do. 10 mkadj arestasCompleto 10
  elseif. y -: 'c6' do. 6 mkadj arestasCiclo 6
  elseif. y -: 'c10' do. 10 mkadj arestasCiclo 10
  elseif. y -: 'p5' do. 5 mkadj arestasCaminho 5
  elseif. y -: 'p10' do. 10 mkadj arestasCaminho 10
  elseif. y -: 'k33' do. 6 mkadj 3 arestasBipartido 3
  elseif. y -: 'k23' do. 5 mkadj 2 arestasBipartido 3
  elseif. y -: 'estrela7' do. 7 mkadj arestasEstrela 7
  elseif. y -: 'cubo' do.
    NB. Q3: vértices binários de 3 bits, aresta se diferem em 1 bit
    8 mkadj 12 2 $ 0 1 0 2 0 4 1 3 1 5 2 3 2 6 3 7 4 5 4 6 5 7 6 7
  elseif. y -: 'roda6' do. 6 mkadj arestasRoda 6
  elseif. y -: 'grade' do. 9 mkadj arestasGrade 0
  elseif. y -: 'doistriangulos' do.
    6 mkadj 6 2 $ 0 1 1 2 2 0 3 4 4 5 5 3
  elseif. y -: 'vazio6' do. (6 , 6) $ 0
  else. 0 0 $ 0
  end.
)

nvertices =: monad define
  #y
)

narestas =: monad define
  (+/ , y) % 2
)

graus =: monad define
  +/"1 y
)

NB. laplaciano L = D - A
laplaciano =: monad define
  n =. #y
  g =. graus y
  L =. (n , n) $ 0
  i =. 0
  while. i < n do.
    j =. 0
    while. j < n do.
      v =. - (<i ; j) { y
      if. i = j do. v =. i { g end.
      L =. v (<i ; j) } L
      j =. j + 1
    end.
    i =. i + 1
  end.
  L
)

NB. ---------- autovalores: método de Jacobi ----------

NB. Rotações de Givens sucessivas anulam os elementos fora da
NB. diagonal de uma matriz simétrica; no fim, a diagonal guarda
NB. os autovalores. Varreduras até a soma dos quadrados fora da
NB. diagonal cair abaixo de 1e-24 (no máximo 100 varreduras).
jacobi =: monad define
  A =. y
  n =. #A
  varredura =. 0
  while. varredura < 100 do.
    fora =. 0
    p =. 0
    while. p < n do.
      q =. p + 1
      while. q < n do.
        fora =. fora + ((<p ; q) { A) ^ 2
        q =. q + 1
      end.
      p =. p + 1
    end.
    if. fora < 1e_24 do. break. end.
    p =. 0
    while. p < n do.
      q =. p + 1
      while. q < n do.
        apq =. (<p ; q) { A
        if. (|apq) > 1e_14 do.
          app =. (<p ; p) { A
          aqq =. (<q ; q) { A
          tau =. (aqq - app) % (2 * apq)
          t =. ((tau >: 0) { _1 1) % ((|tau) + %: 1 + tau ^ 2)
          c =. 1 % %: 1 + t ^ 2
          s =. t * c
          NB. A := A J  (colunas p e q)
          k =. 0
          while. k < n do.
            akp =. (<k ; p) { A
            akq =. (<k ; q) { A
            v =. (c * akp) - (s * akq)
            A =. v (<k ; p) } A
            v =. (s * akp) + (c * akq)
            A =. v (<k ; q) } A
            k =. k + 1
          end.
          NB. A := J^T A  (linhas p e q)
          k =. 0
          while. k < n do.
            apk =. (<p ; k) { A
            aqk =. (<q ; k) { A
            v =. (c * apk) - (s * aqk)
            A =. v (<p ; k) } A
            v =. (s * apk) + (c * aqk)
            A =. v (<q ; k) } A
            k =. k + 1
          end.
        end.
        q =. q + 1
      end.
      p =. p + 1
    end.
    varredura =. varredura + 1
  end.
  d =. 0 $ 0
  i =. 0
  while. i < n do.
    d =. d , (<i ; i) { A
    i =. i + 1
  end.
  d
)

NB. espectro da adjacência, decrescente: λ1 >= λ2 >= ... >= λn
espAdj =: monad define
  \:~ jacobi y
)

NB. espectro do laplaciano, crescente: 0 = μ1 <= μ2 <= ... <= μn
espLap =: monad define
  /:~ jacobi laplaciano y
)

NB. nº de componentes conexas = multiplicidade do autovalor 0 do L
componentes =: monad define
  mu =. espLap y
  +/ (|mu) < 1e_7
)

NB. conectividade algébrica (valor de Fiedler): o segundo menor μ
fiedler =: monad define
  mu =. espLap y
  if. (#mu) > 1 do. 1 { mu else. 0 end.
)

NB. árvores geradoras pelo teorema de Kirchhoff: qualquer cofator
NB. do laplaciano; aqui, o determinante apagando linha/coluna 0.
NB. O determinante é o produto interno generalizado -/ . * do J.
arvores =: monad define
  n =. #y
  if. n < 2 do.
    1
  else.
    L =. laplaciano y
    idx =. 1 }. i. n
    menor =. idx { idx {"1 L
    <. 0.5 + -/ . * menor
  end.
)

NB. desvio de simetria do espectro: max |λi + λ(n+1-i)|.
NB. Zero (a menos de tolerância) sse o grafo é bipartido.
desvioBipartido =: monad define
  lam =. espAdj y
  n =. #lam
  d =. 0
  i =. 0
  while. i < n do.
    v =. |(i { lam) + (((n - 1) - i) { lam)
    if. v > d do. d =. v end.
    i =. i + 1
  end.
  d
)

bipartido =: monad define
  (desvioBipartido y) < 1e_6
)

NB. grau comum se o grafo é regular; _1 caso contrário
regular =: monad define
  g =. graus y
  if. */ g = {. g do. {. g else. _1 end.
)

NB. energia do grafo: soma dos módulos dos autovalores de A
energia =: monad define
  +/ |espAdj y
)

NB. k potencia A  ->  A^k (produto de matrizes +/ . *)
potencia =: dyad define
  n =. #y
  R =. (i. n) =/ i. n
  i =. 0
  while. i < x do.
    R =. R +/ . * y
    i =. i + 1
  end.
  R
)

NB. total de passeios de comprimento k (soma de todas as entradas)
passeiosTotal =: dyad define
  +/ , x potencia y
)

NB. passeios fechados de comprimento k (traço de A^k)
passeiosFechados =: dyad define
  Ak =. x potencia y
  n =. #y
  soma =. 0
  i =. 0
  while. i < n do.
    soma =. soma + (<i ; i) { Ak
    i =. i + 1
  end.
  soma
)

NB. triângulos = traço(A^3) / 6
triangulos =: monad define
  (3 passeiosFechados y) % 6
)

NB. ---------- expansão: constante de Cheeger (força bruta) ----------

NB. h(G) = min  arestas(S, complemento) / |S|   sobre 0 < |S| <= n/2.
NB. Enumera todos os subconjuntos (n <= 10 aqui, 1022 máscaras).
NB. Devolve caixa: h ; máscara ; corte ; |S|
cheeger =: monad define
  n =. #y
  melhor =. 1e9
  melhorMascara =. 1
  melhorCorte =. 0
  melhorTam =. 1
  mascara =. 1
  total =. 2 ^ n
  while. mascara < total - 1 do.
    NB. bits da máscara e tamanho do conjunto
    bits =. 0 $ 0
    tam =. 0
    i =. 0
    while. i < n do.
      b =. 2 | <. mascara % 2 ^ i
      bits =. bits , b
      tam =. tam + b
      i =. i + 1
    end.
    if. (tam > 0) *. ((2 * tam) <: n) do.
      corte =. 0
      i =. 0
      while. i < n do.
        j =. 0
        while. j < n do.
          if. ((i { bits) = 1) *. ((j { bits) = 0) do.
            corte =. corte + (<i ; j) { y
          end.
          j =. j + 1
        end.
        i =. i + 1
      end.
      h =. corte % tam
      if. h < melhor do.
        melhor =. h
        melhorMascara =. mascara
        melhorCorte =. corte
        melhorTam =. tam
      end.
    end.
    mascara =. mascara + 1
  end.
  melhor ; melhorMascara ; melhorCorte ; melhorTam
)

NB. máscara n  ->  "{1, 2, 3}" com vértices numerados de 1 a n
mascaraTexto =: dyad define
  r =. '{'
  primeiro =. 1
  i =. 0
  while. i < y do.
    b =. 2 | <. x % 2 ^ i
    if. b = 1 do.
      if. primeiro = 0 do. r =. r , ', ' end.
      primeiro =. 0
      r =. r , ": i + 1
    end.
    i =. i + 1
  end.
  r , '}'
)

NB. maior |λ| fora os triviais ±d de um grafo d-regular
NB. (o λ* da expansão / critério de Ramanujan)
lambdaEstrela =: monad define
  lam =. espAdj y
  d =. regular y
  melhor =. 0
  i =. 0
  while. i < #lam do.
    v =. |i { lam
    if. (v < d - 1e_6) *. (v > melhor) do. melhor =. v end.
    i =. i + 1
  end.
  melhor
)
