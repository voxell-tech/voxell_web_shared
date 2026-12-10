// Everything in <head> that search engines and link previews read:
// title, description, canonical URL, Open Graph, and Twitter card tags,
// plus schema.org data on the home page. Called for every page by
// layout.typ's `emit`.
//
// Page metadata it reads (declared in schema.typ):
// - `title`: shown as "Title | <site title>" (just the site title if
//   none).
// - `summary`: the meta description; falls back to the site's.
// - `noindex`: keep the page out of search results (the 404 page).
// - `date`, `updated`, `author`, `tags`: a page with a `date` is an
//   article, and says so to link previews.
//
// And from the project (project.typ):
// - `og-image`: the link preview's picture, 1200x630 unless
//   `og-image-size` says otherwise; `og-image-alt` describes it.
// - `theme-color`: the colour a browser's bar, and the side of a Discord
//   embed, takes; the accent unless set.

#import "@tola/address:0.0.0": url-of
#import "@tola/site:0.0.0": site
#import "utils.typ": og-tags

// Who runs the site, for search engines (schema.org): what a site
// without a `repo`, such as voxell.dev itself, describes.
#let organization-ld(project) = html.elem(
  "script",
  attrs: (type: "application/ld+json"),
)[#json.encode(pretty: false, (
  "@context": "https://schema.org",
  "@type": "Organization",
  name: site.title,
  description: site.description,
  url: site.origin,
  logo: site.origin + "/icons/voxell.svg",
  sameAs: project.at("same-as", default: ()),
))]

// What the project is, where its source lives, and its license, for
// search engines (schema.org).
#let software-ld(project) = html.elem(
  "script",
  attrs: (type: "application/ld+json"),
)[#json.encode(pretty: false, (
  "@context": "https://schema.org",
  "@type": "SoftwareSourceCode",
  name: site.title,
  description: site.description,
  url: site.origin,
  codeRepository: project.repo,
  programmingLanguage: "Rust",
  license: "https://spdx.org/licenses/" + project.license + ".html",
  author: (
    "@type": "Organization",
    name: "Voxell",
    url: "https://voxell.dev",
  ),
))]

#let seo-head(project, page) = {
  let m = page.source.meta
  let full-title = if m.title != none {
    m.title + " | " + site.title
  } else { site.title }
  let description = if m.summary != none { m.summary } else {
    site.description
  }
  let url = url-of(page.output, origin: site.origin)

  html.elem("meta", attrs: (
    name: "viewport",
    content: "width=device-width, initial-scale=1",
  ))
  html.title(full-title)
  html.meta(name: "description", content: description)
  html.link(rel: "canonical", href: url)
  html.meta(
    name: "theme-color",
    content: project.at("theme-color", default: "#78dce8"),
  )
  if m.noindex {
    html.meta(name: "robots", content: "noindex")
  }
  og-tags(
    title: full-title,
    description: description,
    url: url,
    image: site.origin + project.og-image,
    image-size: project.at("og-image-size", default: (1200, 630)),
    image-alt: project.at("og-image-alt", default: site.title + ": " + site.description),
    type: if m.date != none { "article" } else { "website" },
    published: m.date,
    modified: m.updated,
    author: m.author,
    tags: m.tags,
    site-name: site.title,
    locale: "en_US",
  )
  if page.route == "/" {
    if "repo" in project { software-ld(project) } else {
      organization-ld(project)
    }
  }
}
