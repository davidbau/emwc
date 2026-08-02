SHELL := /bin/bash

BOOK_PDF := build/engineering-machine-written-code.pdf

MANUSCRIPT := \
	text/front-matter/introduction.md \
	$(sort $(wildcard text/chapters/*.md)) \
	text/back-matter/conclusion.md \
	text/back-matter/appendix-starting-a-new-project.md

BOOK_SUPPORT := \
	book/pandoc.yaml \
	book/manuscript.lua \
	book/preamble.tex \
	figures/coding-agent-architecture.tex \
	figures/reproducibility-boundary.tex

.PHONY: all pdf check clean

all: pdf

pdf: $(BOOK_PDF)
	ln -sfn $(BOOK_PDF) book.pdf

$(BOOK_PDF): $(MANUSCRIPT) $(BOOK_SUPPORT)
	mkdir -p build
	pandoc --defaults=book/pandoc.yaml $(MANUSCRIPT) --output=$@

check: pdf
	qpdf --check $(BOOK_PDF)
	pdfinfo $(BOOK_PDF) | grep -E '^(Title|Author|Pages|Page size|File size):'

clean:
	rm -f book.pdf
	rm -rf build
