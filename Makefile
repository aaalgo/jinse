XELATEX ?= xelatex
XELATEXFLAGS ?= -interaction=nonstopmode -halt-on-error -file-line-error
PANDOC ?= pandoc
PYTHON ?= python3

.PHONY: all html
all: html jinse-mobile.pdf jinse.pdf
html: docs/index.html

docs/index.html: jinse.tex html-source.py Makefile
	@mkdir -p "$(@D)"
	@set -eu; \
	build_dir=$$(mktemp -d "$(@D)/.build.XXXXXX"); \
	trap 'rm -rf -- "$$build_dir"' EXIT; \
	$(PYTHON) html-source.py "$<" > "$$build_dir/jinse.tex"; \
	$(PANDOC) --from=latex --to=html5 --standalone --number-sections \
		--metadata=lang:zh-Hans --output="$$build_dir/index.html" "$$build_dir/jinse.tex"; \
	mv -- "$$build_dir/index.html" "$@"

jinse-mobile.pdf: TEX_PREFIX = \def\JinseMobile{}
jinse.pdf jinse-mobile.pdf: jinse.tex
	@set -eu; \
	build_dir=$$(mktemp -d .jinse-build.XXXXXX); \
	trap 'rm -rf -- "$$build_dir"' EXIT; \
	$(XELATEX) $(XELATEXFLAGS) -jobname="$(@:.pdf=)" -output-directory="$$build_dir" "$(TEX_PREFIX)\input{$<}"; \
	$(XELATEX) $(XELATEXFLAGS) -jobname="$(@:.pdf=)" -output-directory="$$build_dir" "$(TEX_PREFIX)\input{$<}"; \
	mv -- "$$build_dir/$@" "$@"
