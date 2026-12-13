# Makefile do ARA 374 — Teoria espectral de grafos em J.
# O lançador bin/ara374 acha o jconsole do J em $J_BIN,
# ~/j-ara374/j9.7/bin/jconsole ou ~/j9.7/bin/jconsole.

.PHONY: build test demo grafico logo serve clean

build:
	./bin/ara374 --version

test:
	sh tests/testes.sh

demo:
	./bin/ara374 demo

grafico:
	./bin/ara374 grafico > assets/grafico.svg

logo:
	./bin/ara374 logo > assets/logo.svg

serve:
	python3 src/servidor.py 3740

clean:
	rm -rf __pycache__ src/__pycache__
