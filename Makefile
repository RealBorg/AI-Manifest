PANDOC ?= pandoc
PDF_ENGINE ?= xelatex
DIST ?= dist

SOURCES := README.md EXECUTIVE-SUMMARY.md DECLARATION.md
NAMES := manifesto executive-summary declaration
HTML := $(addprefix $(DIST)/,$(addsuffix .html,$(NAMES)))
PDF := $(addprefix $(DIST)/,$(addsuffix .pdf,$(NAMES)))
COMMON := --from=gfm --standalone --lua-filter=build/document.lua --metadata lang=en --metadata author='Farid Zehetbauer' --toc --toc-depth=3
HTML_FLAGS := --to=html5 --embed-resources --css=build/manifesto.css
PDF_FLAGS := --pdf-engine=$(PDF_ENGINE) -V papersize=a4 -V geometry:margin=26mm -V fontsize=11pt -V mainfont='DejaVu Serif' -V sansfont='DejaVu Sans' -V monofont='DejaVu Sans Mono' -V colorlinks=true -V linkcolor=blue -V urlcolor=blue -V documentclass=article

.PHONY: all html pdf clean
all: html pdf
html: $(HTML)
pdf: $(PDF)

$(DIST):
	mkdir -p $@

# Keep the published names independent of the Markdown source filenames.
define document
$(DIST)/$(1).html: $(2) Makefile build/document.lua build/manifesto.css | $(DIST)
	$$(PANDOC) $$(COMMON) $$(HTML_FLAGS) -o $$@ $$<
$(DIST)/$(1).pdf: $(2) Makefile build/document.lua | $(DIST)
	$$(PANDOC) $$(COMMON) $$(PDF_FLAGS) -o $$@ $$<
endef

$(eval $(call document,manifesto,README.md))
$(eval $(call document,executive-summary,EXECUTIVE-SUMMARY.md))
$(eval $(call document,declaration,DECLARATION.md))

clean:
	rm -f $(HTML) $(PDF)
