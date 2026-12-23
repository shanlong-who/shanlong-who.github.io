# Build the public DSIR shortcut pages in a new output directory.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args)==1L,!file.exists(args[1]))
base <- "https://shanlong-who.github.io/dsir-country-profile/field-kit/"
paths <- c(kit="",atlas="atlas.html",teach="#class",ai="assistant/guide.html")
for (route in names(paths)) for (lang in c("en","zh","fr")) {
  folder <- if (lang=="en") "" else paste0(lang,"/")
  url <- paste0(base,folder,paths[[route]])
  dir <- file.path(args[1],route,folder)
  dir.create(dir,recursive=TRUE)
  title <- switch(lang,en="Open DSIR Field Kit",zh="打开 DSIR 实用工具包",fr="Ouvrir le guide pratique DSIR")
  writeLines(c(sprintf('<!doctype html><html lang="%s"><head>',lang),
     '<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">',
     sprintf('<title>%s</title>',title),
     sprintf('<link rel="canonical" href="%s">',url),
     sprintf('<meta http-equiv="refresh" content="0; url=%s">',url),
     sprintf('</head><body><a href="%s">%s</a></body></html>',url,title)),
     file.path(dir,"index.html"),useBytes=TRUE)
}
