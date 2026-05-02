# Simple Makefile for mkcutlet

.PHONY: build clean

build:
	docker build -t mkcutlet .
	docker run --rm --name mkcutlet \
	-e HOST_UID="$(id -u)" -e HOST_GID="$(id -g)" \
	-v "$PWD/dist:/workspace/dist" mkcutlet

clean:
	rm -rf dist/*
