PANDOC ?= pandoc
PDF_ENGINE ?= xelatex
DIST ?= dist

SOURCES := README.md EXECUTIVE-SUMMARY.md DECLARATION.md EXECUTIVE-SUMMARY.ar.md DECLARATION.ar.md
NAMES := manifesto executive-summary declaration executive-summary-ar declaration-ar
HTML := $(addprefix $(DIST)/,$(addsuffix .html,$(NAMES)))
PDF := $(addprefix $(DIST)/,$(addsuffix .pdf,$(NAMES)))
COMMON := --from=gfm --standalone --lua-filter=build/document.lua --metadata lang=en --metadata author='Farid Zehetbauer' --toc --toc-depth=3
HTML_FLAGS := --to=html5 --embed-resources --css=build/manifesto.css
PDF_FLAGS := --pdf-engine=$(PDF_ENGINE) -V papersize=a4 -V geometry:margin=26mm -V fontsize=11pt -V mainfont='DejaVu Serif' -V sansfont='DejaVu Sans' -V monofont='DejaVu Sans Mono' -V colorlinks=true -V linkcolor=blue -V urlcolor=blue -V documentclass=article

.PHONY: all html pdf arabic clean
all: html pdf
html: $(HTML)
pdf: $(PDF)
arabic: $(DIST)/executive-summary-ar.html $(DIST)/executive-summary-ar.pdf $(DIST)/declaration-ar.html $(DIST)/declaration-ar.pdf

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

# Arabic editions use right-to-left layout and a font with Arabic shaping support.
AR_COMMON := --from=gfm --standalone --lua-filter=build/document.lua --metadata lang=ar --metadata dir=rtl --metadata author='فريد زيتباور (Farid Zehetbauer)' --toc --toc-depth=3
SOFFICE ?= soffice
# Arabic PDF versions are printed from the RTL HTML by LibreOffice.
# The traditional XeLaTeX build remains used for English.

define arabic_document
$(DIST)/$(1).html: $(2) Makefile build/document.lua build/manifesto.css | $(DIST)
	$$(PANDOC) $$(AR_COMMON) $$(HTML_FLAGS) -o $$@ $$<
$(DIST)/$(1).pdf: $(DIST)/$(1).html | $(DIST)
	$$(SOFFICE) --headless --convert-to pdf --outdir "$$(abspath $$(DIST))" "$$(abspath $$<)"
endef

$(eval $(call arabic_document,executive-summary-ar,EXECUTIVE-SUMMARY.ar.md))
$(eval $(call arabic_document,declaration-ar,DECLARATION.ar.md))

clean:
	rm -f $(HTML) $(PDF)
