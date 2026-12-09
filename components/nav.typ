// Shared top navigation bar.
// Import (from a site): #import "/shared/components/nav.typ": nav
//
//   nav(links: (
//     (label: [Projects], href: "/projects", match: "/projects"),
//     (label: [Blog ↗], href: blog-url, external: true),
//   ))
//
// Each link is a dict: (label, href, external: false, match: none).
// `(separator: true)` in place of a link draws a thin rule between
// groups of links. `pinned: true` keeps a link (a call to action, say)
// on the top row beside the brand on phones.
//
// On a phone the bar is two rows: the brand, any pinned links and the
// theme toggle on top, and the other links spread across the row under
// them. From `sm` up it is one row.
// `match`: when the current page's route starts with this prefix the link is
// shown as active (text-accent). `external` opens in a new tab.
//
// `brand`: content for the top-left brand slot; defaults to the Voxell
// logo. Pass e.g. `brand: [Home]` for a site that wants text there instead.
//
// `gap`: Tailwind gap class between the right-side items; defaults to
// "gap-6". A site with more/wider items (icon badges, say) can tighten
// it, e.g. `gap: "gap-3"`.
//
// `width`: the Tailwind max-width class of the bar's content, so it
// lines up with the page under it; defaults to "max-w-3xl".
//
// `current`: the current page's route (e.g. "/projects/"), which `match`
// is tested against. Tola 0.8 sites pass it in, since a page's route is
// now the site's own to decide. Left at `auto`, it's read from Tola
// 0.7's `@tola/current`; the import sits inside the branch because that
// package no longer exists in 0.8.

#let nav(
  brand-href: "/",
  brand: none,
  gap: "gap-6",
  width: "max-w-3xl",
  links: (),
  current: auto,
) = {
  let current-permalink = if current == auto {
    import "@tola/current:0.0.0": current-permalink
    current-permalink
  } else {
    current
  }

  let brand-content = if brand != none {
    brand
  } else {
    html.elem("img", attrs: (
      src: "/icons/voxell.svg",
      alt: "Voxell",
      style: "height: 1.5rem; display: inline-block;",
    ))
  }

  let pinned-any = links.any(l => l.at("pinned", default: false))
  // Gaps of half a row: the line break below sits on a row of its own.
  html.nav(class: "border-b border-text/10")[
    #html.div(
      class: width + " mx-auto px-4 py-3 flex flex-wrap items-center justify-between gap-y-1.5 sm:gap-y-2 " + gap,
    )[
      #html.a(
        class: "opacity-75 hover:opacity-100 transition-opacity",
        href: brand-href,
      )[
        #brand-content
      ]
      // `contents` on a phone, so the items take their places in the
      // bar's own rows (by `order`); a group of its own from `sm` up.
      #html.div(
        class: "contents sm:flex sm:flex-wrap sm:items-center sm:gap-y-2 sm:ml-auto " + gap,
        // In code, not markup: whitespace between markup lines becomes
        // text, and each would take a place among the items.
        {
          let first-pin = true
          for link in links {
            if link.at("separator", default: false) {
              html.span(class: "nav-sep order-3 sm:order-none", aria-hidden: true)[]
              continue
            }
            let match = link.at("match", default: none)
            let active = (
              match != none
                and current-permalink != none
                and current-permalink.starts-with(match)
            )
            let link-class = if active {
              "text-accent transition-colors"
            } else {
              "text-muted hover:text-accent transition-colors"
            }
            let external = link.at("external", default: false)
            let pinned = link.at("pinned", default: false)
            let place = if pinned and first-pin {
              "order-1 ml-auto sm:order-none sm:ml-0"
            } else if pinned { "order-1 sm:order-none" } else {
              "order-3 sm:order-none"
            }
            if pinned { first-pin = false }
            html.div(class: place, html.a(
              class: link-class,
              href: link.href,
              ..if external {
                (target: "_blank", rel: ("noopener", "noreferrer"))
              },
              link.label,
            ))
          }
          // On a phone, ends the top row.
          html.span(class: "order-2 basis-full h-0 sm:hidden", aria-hidden: true)[]
          html.elem(
            "button",
            attrs: (
              id: "theme-toggle",
              type: "button",
              aria-label: "Toggle light/dark theme",
              class: "order-1 sm:order-none "
                + (if pinned-any { "" } else { "ml-auto sm:ml-0 " })
                + "text-muted hover:text-accent transition-colors cursor-pointer bg-transparent border-0 p-0 leading-none",
            ),
            {
              html.span(class: "icon-sun", html.elem("img", attrs: (
                src: "/icons/sun.svg",
                alt: "",
                style: "height: 1.25rem; display: inline-block;",
              )))
              html.span(class: "icon-moon", html.elem("img", attrs: (
                src: "/icons/moon.svg",
                alt: "",
                style: "height: 1.25rem; display: inline-block;",
              )))
            },
          )
        },
      )
    ]
  ]
}
