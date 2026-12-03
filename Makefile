XELATEX ?= xelatex
XELATEXFLAGS ?= -interaction=nonstopmode -halt-on-error -file-line-error

.PHONY: all
all: jinse.pdf

jinse.pdf: jinse.tex
	@set -eu; \
	build_dir=$$(mktemp -d .jinse-build.XXXXXX); \
	trap 'rm -rf -- "$$build_dir"' EXIT; \
	$(XELATEX) $(XELATEXFLAGS) -output-directory="$$build_dir" "$<"; \
	$(XELATEX) $(XELATEXFLAGS) -output-directory="$$build_dir" "$<"; \
	mv -- "$$build_dir/$@" "$@"
