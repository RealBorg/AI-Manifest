# Building the published documents

The Markdown sources are authoritative. Published, standalone HTML and PDF copies live in [`dist/`](dist/).

## Requirements

- GNU Make
- Pandoc (3.x recommended)
- XeLaTeX with the LaTeX packages used by Pandoc's default template
- DejaVu Serif, Sans and Sans Mono fonts

On Debian/Ubuntu, for example:

```sh
sudo apt install make pandoc texlive-xetex texlive-latex-extra texlive-fonts-recommended fonts-dejavu
```

## Build

```sh
make          # Generate every HTML and PDF edition
make html     # HTML editions only
make pdf      # PDF editions only
make clean    # Remove generated editions
```

To regenerate after editing any Markdown source, run `make` and commit the regenerated files with the source changes. The HTML files are self-contained and include a linked table of contents; PDFs use A4 paper and include a table of contents.

| Markdown source | HTML | PDF |
| --- | --- | --- |
| [Manifesto](README.md) | [HTML](dist/manifesto.html) | [PDF](dist/manifesto.pdf) |
| [Executive summary](EXECUTIVE-SUMMARY.md) | [HTML](dist/executive-summary.html) | [PDF](dist/executive-summary.pdf) |
| [Declaration](DECLARATION.md) | [HTML](dist/declaration.html) | [PDF](dist/declaration.pdf) |

`PANDOC`, `PDF_ENGINE` and `DIST` can be overridden on the Make command line. The default PDF engine is XeLaTeX.
