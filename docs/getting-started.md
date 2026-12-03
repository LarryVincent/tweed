# Getting started with Tweed

Tweed is a Quarto HTML format for long-form analytical reports. This guide walks through building one from an empty folder to a rendered page, from starting the project to writing the front matter and adding a figure and a table using the house components.

## Before you start

You need:

- Quarto 1.6 or later.
- R with ggplot2, tinytable, yaml, here, dplyr, and stringr. The example also uses the tidyverse and scales. hrbrthemes is recommended; without it, plots fall back to `theme_minimal()`. You may also want to check out [maison](https://github.com/LarryVincent/maison), which is the author's custom theme-set for ggplot and tinytable.
- Aktiv Grotesk installed, if you want the house plot font. It's an Adobe font, so it must be on the machine that renders the report. If it isn't, see [Fonts](#fonts).

Newsreader and IBM Plex Mono, the page's serif and table faces, load from Google Fonts on their own.

## Start a report

```bash
mkdir product-pulse && cd product-pulse
quarto use template LarryVincent/tweed
```

Quarto copies the format and a starter report into the folder. The starter is renamed after the folder, so here it becomes `product-pulse.qmd`. Render it before changing anything, to confirm the setup works:

```bash
quarto render product-pulse.qmd
```

The output is `index.html`. The starter sets `output-file: index.html`, so the folder can be served as a site without renaming anything. The author does this so that deploying with Netlify creates a tidy, stand-alone html with minimal backend processing.

The starter doubles as a style guide. Each section shows one component. Keep the sections you need and delete the rest.

## What's in the folder

| File | Edit it? | What it's for |
|---|---|---|
| `product-pulse.qmd` | Yes | The report |
| `_brand.yml` | Per project | Palette and fonts, read by both the page and the R plots |
| `R/tweed.R` | Rarely | Plot theme, table function, and formatting helpers |
| `report.scss` | Yes | Styles for this report only |
| `cover-hero.html` | Yes | Cover image and its alt text |
| `footer.html` | Yes | Copyright line and links |
| `images/cover.jpg` | Replace it | Placeholder cover |
| `references.bib` | Yes | Citations |
| `_extensions/tweed/` | No | The format itself. Updated with `quarto update` |

Anything under `_extensions/` belongs to Tweed and gets overwritten on update. Everything else belongs to the report and you can customize freely.

## The front matter

```yaml
---
title: "Product Pulse"
subtitle: "Reporting is the weakest feature, and Pro users feel it least"
author: Laurence Vincent
date: today
date-format: long
bibliography: references.bib
format:
  tweed-html:
    theme: [flatly, brand, _extensions/tweed/tweed.scss, report.scss]
    output-file: index.html
    include-in-header:
      - text: '<meta name="robots" content="noindex, noai, noimageai">'
    include-before-body:
      - cover-hero.html
    include-after-body:
      - footer.html
---
```


**`theme` replaces the whole list.** The format applies `flatly`, `brand`, and `tweed.scss` on its own. Setting `theme` in front matter replaces that list rather than adding to it, which is why the starter restates all four layers. If you don't need `report.scss`, drop it from the end and keep the other three.

**The cover image is optional.** Sometimes we use them in client reports and sometimes we don't. If you'd rather not, delete the `include-before-body` entry and the title block moves to the top of the page.

Everything else (table of contents, numbered sections, margin notes and citations, captions above floats, APA style, hidden code) comes from the format. You can override any of it in the front matter, for example `toc-depth: 2` or `number-sections: false`.

## The setup chunk

```{r setup}
library(tidyverse)
library(here)
library(scales)

source(here("R/tweed.R"))
```

Sourcing `R/tweed.R` does three things. It reads `_brand.yml` so R knows the palette, it sets `theme_tweed()` as the default ggplot theme, and it sets tinytable options so tables sit flush left. After this chunk, `brand_color()`, `theme_tweed()`, `tweed_table()`, `apa_p()`, and `fmt_date()` are available.

Code is hidden by default (`echo: false`), and warnings and messages are suppressed.

## Open the report

Sometimes, we use this template to share analyses with clients while the work is ongoing. In those situations, we like to let the client know what and/or when data has changed. We use the data-currency line for this, and usually place it right after the setup chunk, so it sits under the title:

```markdown
::: {.data-current}
**Data current through** `r fmt_date(as.Date("2026-11-15"))`
:::
```

```markdown
## Introduction

### Why This Report Exists---Rationale {.unnumbered .unlisted}

Product teams ask the same question every quarter: which feature is
holding satisfaction back? This report answers it for the current
customer base.^[Ratings use a five-point scale, where 5 is "very satisfied."]
```

footnotes appear in the margin beside the paragraph, not at the bottom of the page. Citations such as `[@tufte2001]` do the same.

## Simulate some data

The rest of this guide uses a synthetic survey: 400 customers rating four features on a five-point scale, split across two plan tiers.

```{r data}
set.seed(2026)

features <- c("Onboarding", "Search", "Reporting", "Support")

survey <- expand_grid(id = 1:400, feature = features) |>
  mutate(
    tier = if_else(id <= 240, "Basic", "Pro"),
    mu = 3.5 +
      0.3 * (feature == "Support") -
      0.6 * (feature == "Reporting") +
      0.3 * (tier == "Pro"),
    rating = round(rnorm(n(), mu, 1)) |> pmin(5) |> pmax(1)
  ) |>
  select(-mu)
```


## Add a figure

Figures borrow from Quarto's built-in functionality and appear as captioned floats. The label starts with `fig-`, and the caption carries the explanation, so the chart itself needs no subtitle.

````markdown
```{r fig-top2}
#| label: fig-top2
#| fig-cap: "Reporting trails the other features. Share of customers rating each feature 4 or 5."

survey |>
  summarise(top2 = mean(rating >= 4), .by = feature) |>
  mutate(
    feature = fct_reorder(feature, top2),
    focus = feature == "Reporting"
  ) |>
  ggplot(aes(top2, feature, fill = focus)) +
  geom_col(width = 0.6) +
  annotate(
    "text", x = 0.02, y = 1, label = "LOWEST", hjust = 0,
    fontface = "bold", size = 3, color = "white"
  ) +
  scale_fill_manual(
    values = c(`TRUE` = brand_color("pink"), `FALSE` = brand_color("gray")),
    guide = "none"
  ) +
  scale_x_continuous(
    labels = label_percent(),
    expand = expansion(mult = c(0, 0.05))
  ) +
  labs(x = "Rated 4 or 5", y = NULL)
```
````

The house conventions show up here:

- **One highlight color.** The feature the text is about gets `brand_color("pink")`. Everything else is gray.
- **Colors by name.** `brand_color()` reads from `_brand.yml` and stops on a name it doesn't know, so a typo fails loudly instead of drawing black.
- **Annotations in bold capitals.**
- **No pie charts.**

The caption appears above the figure. Its first sentence becomes the entry in the List of Figures and Tables. Refer to the figure in the text with `@fig-top2`, which renders as a numbered link ("Figure 1").

## Add a table

Tables work the same way, with a `tbl-` label. `tweed_table()` applies the house look: monospace numbers, hairline rules, bold headers, and flush-left placement.

````markdown
```{r tbl-tier}
#| label: tbl-tier
#| tbl-cap: "Pro customers rate every feature higher. Mean rating by plan tier."

survey |>
  summarise(
    Basic = mean(rating[tier == "Basic"]),
    Pro = mean(rating[tier == "Pro"]),
    p = t.test(rating ~ tier)$p.value,
    .by = feature
  ) |>
  mutate(
    across(c(Basic, Pro), \(x) sprintf("%.2f", x)),
    p = apa_p(p.adjust(p, method = "holm"))
  ) |>
  rename(Feature = feature) |>
  tweed_table(
    width = 0.6,
    notes = "Synthetic data. Welch t-tests, Holm-adjusted."
  )
```
````

A few details:

- Put the caption in `#| tbl-cap` and leave `tweed_table()`'s own `caption` argument empty. Otherwise the table gets two captions.
- `width` is a share of the text column. `0.6` suits a short table.
- The first column is left-aligned and the rest right-aligned. Pass `align = "llrr"` (one letter per column) to change it.
- `apa_p()` formats p-values in APA style: `< .001`, `.042`, and an em dash for missing values.

For a table that's mostly text, such as a study plan or a list of definitions, add the `compact-design-tbl` class. The columns then keep a fixed width and long text wraps inside them:

````markdown
```{r tbl-plan}
#| label: tbl-plan
#| tbl-cap: "Study plan."
plan |> tweed_table(width = 1, align = "lll", class = "compact-design-tbl")
```
````

## Use the components

Each component is a Quarto div with a class. Use them sparingly. Most of a report should be plain prose, figures, and tables.

| When you want to... | Use |
|---|---|
| Say when the data was pulled | `::: {.data-current}` |
| Set a small image beside the text | `![](img.png){.tweed-float-right}` or `.tweed-float-left` |
| Add a collapsible personal aside | Journal callout (below) |
| Set apart a case study, worked example, or live experiment | `::: {.tweed-panel}` |
| Mark text that changed since an earlier version | `::: {.revision}` around a block quote |
| List hypotheses or requirements with a hanging indent | `::: {.hypotheses}` |
| Box a summary of terms or disclaimers | `::: {.legal-summary}` |
| Wrap long text in table columns | `tweed_table(..., class = "compact-design-tbl")` |
| Group alternate views of the same result | `::: {.panel-tabset}` |
| List every figure and table | An empty `::: {#list-of-floats}` div |

**Journal callout.** A collapsed note set in the monospace face, for the analyst's own voice:

```markdown
::: {.callout-note .journal-callout appearance="simple" collapse="true" icon=false}
## Why I Dropped the Speeders

::: {.journal-text}
Forty respondents finished in under two minutes. Their ratings were
flat 5s, so I excluded them before any analysis.
:::
:::
```

**Panel.** A bordered box that keeps a self-contained section together, figures and tables included. The footer is optional:

```markdown
::: {.tweed-panel}
### Reporting Redesign Pilot {.unnumbered .unlisted}

Twenty Basic customers are testing the new reporting screen.

::: {.tweed-panel-footer}
Status: three of eight weekly check-ins complete.
:::
:::
```

**Revision note.** A pink-ruled band that flags changed text:

```markdown
::: {.revision}
> **Revised December 2, 2026.** The tier comparison now uses
> Holm-adjusted p-values.
:::
```

**Hypotheses.**

```markdown
::: {.hypotheses}
1. **H1.** Pro customers rate Reporting higher than Basic customers.
2. **H2.** The gap is larger for Reporting than for any other feature.
:::
```

## Close the report

The starter ends with four sections. Keep them in this order:

1. **Technical Notes**: measurement definitions, eligibility rules, and model specifications. The detail that would slow down the findings.
2. **List of Figures and Tables**: an empty `::: {#list-of-floats}` div. Tweed fills it in from the captions when the page loads.
3. **Terms of Use**.
4. **AI Use Disclosure**.

The links in `footer.html` point to `#terms-of-use` and `#ai-use-disclosure`. If you rename or remove those sections, update the footer to match.

## Customize one report

**Colors and fonts.** Edit `_brand.yml`. The page (through Quarto's `brand` layer) and the plots (through `brand_color()`) both read it, so one change reaches both.

**House variables.** `report.scss` loads after the house theme, so its `scss:defaults` section can override Tweed's variables for this report only:

```scss
/*-- scss:defaults --*/
$tweed-hero-height: 420px;
$tweed-hero-height-sm: 220px;
```

Other variables include `$tweed-journal-bg`, `$tweed-journal-accent`, and `$tweed-breakpoint-sm`. They're all listed in section 1 of `_extensions/tweed/tweed.scss`.

**Report-only rules.** Put CSS under `scss:rules` in `report.scss`. For example, to tighten the header row of one table:

```scss
/*-- scss:rules --*/
#tbl-tier thead th { line-height: 1.1; }
```

**Cover image.** Replace `images/cover.jpg`, and update the `aria-label` in `cover-hero.html` to describe the new image.

## Add Tweed to an existing project

```bash
quarto add LarryVincent/tweed
```

This installs only the format, in `_extensions/tweed/`. Set `format: tweed-html` in the front matter. For the palette, fonts, and R helpers, also copy `_brand.yml` and `R/tweed.R` from the repo into the project.

## Update

```bash
quarto update extension LarryVincent/tweed
```

This replaces `_extensions/tweed/` and leaves your own files alone. `_brand.yml` and `R/tweed.R` are not updated, because they live outside the extension. Compare them against the repo by hand when you update.

## Troubleshooting

### Fonts

If Aktiv Grotesk isn't installed, plots fall back to a default font, with warnings. To use the system sans instead, add this after `source(here("R/tweed.R"))`:

```r
theme_set(theme_tweed(base_family = "sans"))
```

### My `theme` change removed the house style

`theme` in front matter replaces the format's list. Restate all the layers: `[flatly, brand, _extensions/tweed/tweed.scss, report.scss]`.

### My table has two captions

Remove `caption =` from `tweed_table()` and keep `#| tbl-cap`.

### A table isn't in the List of Figures and Tables

It needs a `tbl-` label and a caption. Unlabelled tables aren't floats.

### `brand_color()` stops with "Unknown brand color"

The name isn't in `_brand.yml`. The available names are `ink`, `blue-dark`, `blue`, `blue-light`, `pink`, `burgundy`, `orange`, `red-orange`, `green`, `gray`, `rule`, `soft-gray`, and `white`.

## What's next

`R/tweed.R` is temporary. It will become a thin wrapper over maison, so plot and table styling can be installed once and updated everywhere instead of being copied into each report. The front matter, components, and `_brand.yml` workflow in this guide stay the same.

## Acknowledgments

I have long been a fan of Garamond and the classic romanesque serifs. The designers in the studios used to joke, "Larry's using the writer's font again." They're not wrong. One source of inspiration for me for many, many years was McSweeney's and the publication's monolithic use of Garamond. It should be no surprise that I was also very drawn to Edward Tufte's tightly designed approach to reporting on information, with its strict use of Bembo and grid system that cleverly relies upon the right margin. Tweed owes a debt to both. The template defaults to Newsreader, which is a beautiful typeface designed for Google by Production Type. The grid system nods to Tufte, and the heading hierarchy has notes of McSweeney's. Because imitation is a form of flattery.
