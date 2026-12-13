# Changelog

## 1.0.0 — 2026-12-13

- Lançamento do ARA 374: teoria espectral de grafos em J
  (sem bibliotecas externas; autovalores pelo método de Jacobi
  implementado no próprio núcleo, `src/Espectral.ijs`).
- Espectros da adjacência e do laplaciano de 15 grafos clássicos
  (Petersen, completos, ciclos, caminhos, bipartidos completos,
  estrela, cubo Q3, roda, grade 3x3, dois triângulos, vazio).
- Conectividade algébrica (Fiedler), componentes pela
  multiplicidade do zero do laplaciano, árvores geradoras pelo
  teorema de Kirchhoff, bipartição pela simetria do espectro,
  regularidade, expansão (buraco espectral, critério de
  Ramanujan e constante de Cheeger por força bruta), passeios
  contados por A^k e energia do grafo.
- CLI com comandos, demo determinística, gráfico e logo em SVG
  gerados pelo núcleo (identidade de partitura musical), página
  HTML e API JSON; servidor despachante em Python só em
  127.0.0.1:3740.
