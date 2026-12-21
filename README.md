# Shanlong Ding · 丁善龙

A bilingual personal website about public health, data science, and open-source tools.

- English: https://shanlong-who.github.io/
- Chinese: https://shanlong-who.github.io/zh/
- Contact: dings@who.int

## Edit and build

Open `shanlong-site.Rproj` in RStudio. Edit the relevant English and Chinese `.qmd` files, then run:

```r
library(quarto)
quarto_render()
source("scripts/validate_site.R")
```

Or use the Quarto terminal command:

```sh
quarto render
Rscript scripts/validate_site.R
```

Commit the source and generated `docs/` directory together. GitHub Pages publishes `main:/docs`. A local preview is available with `Rscript scripts/preview.R`.

## Structure

- `index.qmd`, `projects/`, `notes/`, and `about/`: English content.
- `zh/`: corresponding Chinese pages.
- `templates/site.html`: shared accessible page layout and language navigation.
- `assets/site.css`: responsive styling; no external font dependency.
- `assets/`: supplied portrait and project artwork.
- `scripts/validate_site.R`: checks rendered pages, language pairs, assets, and internal links.
- `docs/`: generated publication files; edit source files rather than these files.

Each page declares matching English and Chinese URLs in its YAML metadata. Keep these fields aligned when adding a page. Tutorial cards link to public project documentation and label its language. Both homepages retain a direct tool link and a separate example for each of the six projects. The publication list links to DOI and PubMed records.

## Content and attribution

Profile details and contact information were supplied by Shanlong Ding. Project descriptions are based on the public project documentation.

DSIR, exmort, cataScience, ggforma, and MOMO artwork is reproduced from the corresponding project repositories. Those projects retain their own licences, authorship, and copyright notices. The files in `assets/work/` reproduce original project figures and local example screenshots from the DSIR, exmort, ggforma, cataScience, dsir-health-data-skills and spar-insights repositories. The 2026 examples use public or bundled teaching data. The portrait is supplied for this personal website; no permission to reuse it is granted by this repository.

The MCV2 figure in `assets/work/mcv2-wuenic.png` is the [DSIR illustration](https://github.com/shanlong-who/DSIR/blob/main/pkgdown/mcv2-preview.png). It adapts WHO/UNICEF estimates of national immunization coverage (WUENIC, 2025 revision), series `IM_MCV2`, retrieved from the [UNICEF Data Warehouse](https://data.unicef.org/resources/dataset/immunization/) on 19 December 2026 under [CC BY 3.0 IGO](https://creativecommons.org/licenses/by/3.0/igo/). The live DSIR example queries WHO GHO via xMart and may return different values.

This site uses no analytics, cookie banner, login, or browser storage.
