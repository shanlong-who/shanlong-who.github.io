library(xml2)

site_root <- normalizePath("docs", winslash = "/", mustWork = TRUE)
html_files <- list.files(site_root, pattern = "\\.html$", recursive = TRUE, full.names = TRUE)
# Validate the static DSIR redirects separately from the bilingual personal pages.
routes <- c(kit = "", atlas = "atlas.html", teach = "#class", ai = "assistant/guide.html")
redirects <- character()
for (route in names(routes)) for (lang in c("en","zh","fr")) {
  prefix <- if (lang=="en") "" else paste0(lang,"/")
  path <- paste0(route, "/", prefix, "index.html")
  source <- file.path(path)
  deployed <- file.path(site_root, path)
  target <- paste0("https://shanlong-who.github.io/dsir-country-profile/field-kit/", prefix, routes[[route]])
  stopifnot(file.exists(source), file.exists(deployed),
            identical(readLines(source, encoding="UTF-8"), readLines(deployed, encoding="UTF-8")))
  d <- read_html(deployed, encoding="UTF-8")
  stopifnot(identical(xml_attr(xml_find_all(d, "//meta[@http-equiv='refresh']"),"content"),paste0("0; url=",target)),
            identical(xml_attr(xml_find_all(d, "//a"), "href"),target))
  redirects <- c(redirects,deployed)
}
html_files <- setdiff(html_files, redirects)
stopifnot(length(html_files) == 21L)
errors <- character()
check <- function(condition, message) {
  if (!isTRUE(condition)) errors <<- c(errors, message)
}
resolve_local <- function(url, source_file) {
  url <- sub("[?#].*$", "", URLdecode(url))
  if (!nzchar(url)) return(source_file)
  candidate <- if (startsWith(url, "/")) file.path(site_root, sub("^/", "", url)) else file.path(dirname(source_file), url)
  if (dir.exists(candidate)) candidate <- file.path(candidate, "index.html")
  normalizePath(candidate, winslash = "/", mustWork = FALSE)
}
titles <- character()
for (html_file in html_files) {
  relative_file <- substring(html_file, nchar(site_root) + 2L)
  document <- read_html(html_file, encoding = "UTF-8")
  language <- xml_attr(xml_find_first(document, "//html"), "lang")
  expected_language <- if (startsWith(relative_file, "zh/")) "zh-CN" else "en"
  check(identical(language, expected_language), paste(relative_file, "has incorrect document language"))
  h1_nodes <- xml_find_all(document, "//main//h1")
  check(length(h1_nodes) == 1L, paste(relative_file, "must have one main heading"))
  title <- xml_text(xml_find_first(document, "//title"))
  titles <- c(titles, title)
  check(nchar(title) > 12L, paste(relative_file, "has an empty title"))
  check(length(xml_find_all(document, "//meta[@name='description'][string-length(@content)>20]")) == 1L,
        paste(relative_file, "has no useful description"))
  check(length(xml_find_all(document, "//a[@href='mailto:dings@who.int']")) > 0L,
        paste(relative_file, "has no contact link"))
  check(length(xml_find_all(document, "//nav//a[@aria-current='page']")) == 1L,
        paste(relative_file, "has ambiguous current navigation"))
  canonical <- xml_attr(xml_find_first(document, "//link[@rel='canonical']"), "href")
  check(startsWith(canonical, "https://shanlong-who.github.io/"), paste(relative_file, "has an invalid canonical URL"))
  if (relative_file != "404.html") {
    alternate <- xml_find_all(document, "//link[@rel='alternate'][@hreflang='en' or @hreflang='zh-CN']")
    check(length(alternate) == 2L, paste(relative_file, "has incomplete language alternatives"))
    for (alternate_url in xml_attr(alternate, "href")) {
      target <- resolve_local(sub("^https://shanlong-who.github.io", "", alternate_url), html_file)
      check(file.exists(target), paste(relative_file, "has a missing language counterpart:", alternate_url))
    }
  }
  page <- sub("^zh/", "", relative_file)
  if (page %in% c("index.html", "projects/index.html", "projects/ggforma.html", "about/index.html")) {
    links <- xml_attr(xml_find_all(document, "//main//a[@href]"), "href")
    check("https://CRAN.R-project.org/package=ggforma" %in% links,
          paste(relative_file, "is missing the ggforma CRAN link"))
    if (page == "projects/ggforma.html") {
      examples <- xml_text(xml_find_all(document, "//pre/code"))
      check('install.packages("ggforma")' %in% examples &&
              any(grepl("shanlong-who/ggforma@v0.3.0", examples, fixed = TRUE)) &&
              "https://github.com/shanlong-who/ggforma/releases/tag/v0.3.0" %in% links,
            paste(relative_file, "must distinguish CRAN and GitHub installation"))
    }
  }
  if (relative_file %in% c("projects/dsir.html", "zh/projects/dsir.html")) {
    prefix <- if (expected_language == "zh-CN") "zh/" else ""
    base <- "https://shanlong-who.github.io/"
    links <- xml_attr(xml_find_all(document, "//main//a[@href]"), "href")
    targets <- c(paste0(base, "DSIR/", prefix, "index.html#chart-example"),
                 paste0(base, "dsir-country-profile/", prefix),
                 "https://CRAN.R-project.org/package=DSIR",
                 "https://creativecommons.org/licenses/by/3.0/igo/")
    check(all(targets %in% links), paste(relative_file, "is missing a DSIR resource or credit"))
    check(!any(grepl("#reproduce-the-chart-with-who-data", links, fixed = TRUE)),
          paste(relative_file, "uses the retired DSIR anchor"))
  }
  if (relative_file %in% c("index.html", "zh/index.html")) {
    resource.base <- paste0("https://shanlong-who.github.io/", names(routes), "/")
    suffix <- if (language == "zh-CN") "zh/" else ""
    resources <- xml_find_all(document, "//*[@id='dsir-resources']")
    main.links <- xml_find_all(resources, ".//div[@class='dsir-links']/a")
    fr.links <- xml_find_all(resources, ".//details[@lang='fr']//a")
    check(length(resources) == 1L &&
            length(xml_find_all(document, "//a[@href='#dsir-resources']")) == 1L &&
            identical(xml_attr(main.links, "href"), paste0(resource.base, suffix)) &&
            identical(xml_attr(fr.links, "href"), paste0(resource.base, "fr/")),
          paste(relative_file, "has missing or incorrect DSIR shortcuts"))
    actions <- xml_find_all(document, "//div[@class='project-card-actions']")
    check(length(actions) == 6L, paste(relative_file, "must show six projects"))
    for (action in actions) {
      hrefs <- xml_attr(xml_find_all(action, "./a"), "href")
      check(length(hrefs) == 2L && startsWith(hrefs[1], "https://") &&
              grepl("projects/.+\\.html$", hrefs[2]),
            paste(relative_file, "has invalid project actions"))
    }
  }
  if (relative_file %in% c("about/index.html", "zh/about/index.html")) {
    papers <- xml_find_all(document, "//*[@id='publications']//article")
    check(length(papers) == 4L && all(xml_length(papers) > 0L),
          paste(relative_file, "has incomplete publication records"))
  }
  image_nodes <- xml_find_all(document, "//img")
  image_alt <- xml_attr(image_nodes, "alt")
  check(all(!is.na(image_alt) & nzchar(image_alt)), paste(relative_file, "has an image without alternative text"))
  link_nodes <- xml_find_all(document, "//*[@href or @src]")
  links <- unique(c(xml_attr(link_nodes, "href"), xml_attr(link_nodes, "src")))
  links <- links[!is.na(links) & nzchar(links)]
  local_links <- links[!grepl("^(https?:|mailto:|tel:|data:|//)", links)]
  for (local_link in local_links) {
    target <- resolve_local(local_link, html_file)
    check(file.exists(target), paste(relative_file, "has a broken local link:", local_link))
    if (grepl("#", local_link, fixed = TRUE) && file.exists(target) && grepl("\\.html$", target)) {
      fragment <- sub("^.*#", "", local_link)
      if (nzchar(fragment)) {
        target_doc <- if (identical(target, html_file)) document else read_html(target)
        check(fragment %in% xml_attr(xml_find_all(target_doc, "//*[@id]"), "id"),
              paste(relative_file, "has a missing anchor:", local_link))
      }
    }
  }
  text <- paste(readLines(html_file, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  check(!grepl("\\$(if|endif|body|title|translation-path)\\b", text),
        paste(relative_file, "contains an unresolved template variable"))
}
check(length(unique(titles)) == length(titles), "Page titles are not unique across languages")
check(file.exists(file.path(site_root, ".nojekyll")), "Missing .nojekyll")
check(file.exists(file.path(site_root, "sitemap.xml")), "Missing sitemap")
robots_file <- file.path(site_root, "robots.txt")
check(file.exists(robots_file), "Missing robots.txt")
if (file.exists(robots_file)) {
  robots <- trimws(readLines(robots_file, encoding = "UTF-8"))
  entries <- grep("^sitemap:", robots, ignore.case = TRUE, value = TRUE)
  sitemaps <- trimws(sub("^[^:]+:", "", entries))
  expected <- paste0("https://shanlong-who.github.io/",
                     c("", "DSIR/", "dsir-country-profile/", "ggforma/"), "sitemap.xml")
  check(length(sitemaps) == length(expected) && setequal(sitemaps, expected),
        "robots.txt must list each of the four site maps exactly once")
}
check(identical(unname(tools::md5sum("assets/shanlong-ding.jpg")),
                unname(tools::md5sum(file.path(site_root, "assets/shanlong-ding.jpg")))),
      "Published portrait differs from the supplied site asset")
if (length(errors)) stop(paste(unique(errors), collapse = "\n"), call. = FALSE)
cat(sprintf("PASS: %d rendered pages; language pairs, titles, navigation, contact links, assets, internal links and four sitemap entries verified.\n", length(html_files)))
