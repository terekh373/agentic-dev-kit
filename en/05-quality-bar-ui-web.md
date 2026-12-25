# 05. Quality bar for the interface, website and copy

The generalized quality bar of the original project (website + app). In a new project it is copied to
`docs/quality/<part>.md` and adapted to the product. **A quality-bar violation = an unfinished task, even if the
contract is silent.** An "[auto]" item is checked by a script or test; the rest by the UI critic over screenshots and
code.

## 0. How the bar works
- A hole that the bar does not cover is added here and, if possible, to an automated check (the same mistake does not
  get through twice).
- A new item that the main branch already violates — a debt task the same day.
- The model of the main agent or the critic changes only after an eval.
- Audits and their analysis — a separate folder.

## 1. Signs of "made by AI" — forbidden

| Sign | How to read it |
|---|---|
| Harsh gradients, rainbow colors, neon, glowing orbs | A brand gradient (if any) — only on the logo mark, the main button, one signature moment. No glow, no decoration |
| Purple on black, generic pastels | A brand palette with rhythm: at least two clearly different surface tones per page |
| Pure white background, "cream" background | In light materials — a neutral off-white |
| "Pills" (999px) and soft rounding everywhere | A radius scale (for example, 0–6 px); exceptions named one by one |
| Shadows under everything | Depth from surface tone and a line; shadows only on floating layers (menu, toast) |
| Three cards in a row, bento grids, cards inside cards | Sections use different compositions; no more than two neighbors in the same layout |
| A colored stripe on the left of blocks, dot grids, sparkle icons, default Lucide, emoji, animated arrows | Icons — your own or from the product |
| Glassmorphism on the website | Not on a marketing site. In the app, glass is acceptable only as a deliberate design-system material (with a fallback and a performance check) |
| A terminal window as decoration | Code only when the user needs to copy it |
| Inter, Geist, Space Grotesk, Instrument Serif fonts | No [auto: `impeccable detect`] |
| Checkmark lists, the template "three pricing tiers" | Pricing is the owner's decision, not a template |
| Animation on every hover, bouncing cards | Hover feedback only on interactive elements and functional (color, underline) |
| Made-up testimonials, numbers, promises | No |
| "Wandering" edges | Text edges, header and footer lines sit on one vertical grid |
| An arrow on every button (→, ↗) | An arrow only on a link that leaves the site or goes to the next step |
| "Eyebrows" — small tracked caps above a heading; a "New · v1.0" pill | At most one per page and only with meaning |
| Italics for emphasis, one italic word in a heading | Italics only for titles of works and verbatim quotes |
| Numbered sections as decoration ("01 / 02 / 03") | Numbering where order matters |
| A pulsing "live" dot, flicker | No |
| Raster grain, dithering, noise as decoration | No |
| Gradient text, a gradient wordmark | No |
| PRO / New / Beta badges as decoration | Only as a fact |
| Negative tracking on small text; non-tabular figures in versions, sizes, hashes | `font-variant-numeric: tabular-nums` |
| Uniform spacing without grouping; one-off "pixels" outside the scale; an empty band above the fold | Spacing from a scale; related things closer than unrelated ones |
| An icon in a button "drifts" visually (triangle, eye) | Align the optical center by eye |
| Unclear what is clickable | Clickable things look clickable; non-clickable things do not look like buttons; links in text are underlined |

Tools: the `impeccable detect` detector; the `hallmark` skill (build and Audit), the `impeccable` skill
(audit/critique), Emil Kowalski's motion skills (`review-animations`, `improve-animations`, `apple-design`,
`learn-taste`; MIT). Do not add other design skills, so they do not argue with each other.

## 2. Copy

Applies to metadata too: `<title>`, `og:*`, `alt`.
- **EN:** no em dashes in page text — use a period, comma or colon. **RU:** a dash where grammar requires it, at most
  one per sentence; a missing required dash is also an error.
- No "it's not X, it's Y" / "not X, but Y" constructions; no Unlock, Elevate, Seamless, Next-level, Revolutionary,
  Supercharge, Game-changing, AI-powered; no "quiet/real" as decoration. Meaningful exceptions go into the copy linter's
  allowlist, not silently [auto: copy-lint].
- No exclamation marks in the interface; no chains of 1–2-word sentences ("Fast. Clean.") — at most one per screen;
  no "·" as decoration in headings; no placeholders "[X]", "123,456", Lorem.
- No headings that would fit any product; no comparisons without a baseline ("2× faster" — than what, measured on
  what).
- No emoji or checkmark symbols.
- No "everything in threes" (lists of exactly three in a row) and no "dramatic ending" — a short punchline after every
  paragraph.
- **Typesetting:** 45–75 characters per line; line height ≥ 1.4 for body text, ≥ 1.1 for headings; caps with
  0.04–0.12em tracking; `text-wrap: pretty` for paragraphs, `balance` for headings; kerning on.
- **Orphans:** the last line of a heading is not a punctuation mark or a 1–2 character word; RU — a non-breaking space
  after 1–2 letter prepositions, conjunctions and particles; an EN heading does not end with a/an/the/in/of. Only
  U+00A0 or `nowrap`, no look-alike characters (they break in-page search).
- A hyphenated word up to 20 characters does not break at the hyphen — by a general rule (`nowrap`), not a list of
  terms. Key combinations — `Alt+Tab`.
- A verbatim quote of an app's or system's text is marked and not "corrected" by the linter.
- Every claim about the product can be verified on the product itself; the "short version" of a document does not
  contradict the long one.
- Persuasion techniques — honest ones only (`06`).
- Texts the owner writes in their own name (applications, letters, posts) — in a live voice, without signs of AI.

## 3. Liveliness — what sets the product apart

- **A live demo of the product** instead of a screenshot where possible (for example, a theme sandbox: the visitor
  picks a color and sees the interface in the new theme — the palette logic comes from the product itself).
- **One large signature moment** above the fold that reacts to the user's action (a mark that follows the cursor),
  not an animation on load.
- Nothing animates at rest: 1.5 s after load, `document.getAnimations()` is empty.
- Everything that does not load instantly has a loading state of the same shape (a skeleton or reserved space);
  CLS = 0, including below the fold.
- No parallax, "floating" elements, or cards growing on hover; only `transform` and `opacity` are animated, not layout
  properties; no `transition: all`.

## 4. Motion

(values from Emil Kowalski's `review-animations/STANDARDS.md`; rules in the `learn-taste` format: rule, test, "why"
with a quote)
- Enter and exit — `ease-out`; movement in place — `ease-in-out`; **no `ease-in` in the interface**.
- Interface transitions ≤ 300 ms; exceptions named one by one (a signature animation ≤ 1.2 s).
- Press — `scale(0.95–0.98)` over 100–160 ms, release faster; text links — color only; no lift on hover.
- Frequent things (dozens of times a day: hover, focus, keyboard) — no animation; the focus ring appears instantly.
- Appearing — from `opacity: 0` and `scale ≥ 0.95`, ≤ 250 ms; never `scale(0)`.
- Decorative pointer following — a spring without bounce that settles and stops the frame loop.
- Animations are interruptible (CSS transitions reverse from the current point) and grow from the point of invocation
  (`transform-origin`).
- Stagger — only for lists that actually appear; no section reveals on scroll.
- **Reduced motion** means less and softer, not zero: no movement or scaling; color and opacity ≤ 160 ms.
- In the app (not on the site) — screen transitions and theme changes are smooth and feel instant (< 100 ms response,
  ~60 fps); the theme works through variables, without flashing.

## 5. Design laws (the critic's checklist)

Each item — OK / violation (where) / not applicable:
- **Aesthetic-usability** — tidy feels easier to use, but trust rests on what can be verified (a hash, caveats, exact
  names).
- **Proximity** — spacing inside a group is smaller than between groups.
- **Similarity** — looks the same = works the same.
- **Common region** — a group is defined by tone or a line, not a shadow.
- **Connectedness** — steps and "label: value" pairs are connected by a line or a text baseline.
- **Simplicity of form (Prägnanz)** — the page is grasped as a whole at first glance.
- **Isolation (Von Restorff)** — one accent per screen.
- **Serial position** — the important things at the start and the end (the main button above the fold and at the end).
- **Choice (Hick, Occam, cognitive load)** — one main button per screen, no extra options.
- **Recognition over recall** — verbatim button names, visible navigation.
- **Defaults** — the best option is already selected.

## 6. Numbers: accessibility and performance

- Lighthouse mobile on key pages: Accessibility, Best Practices, SEO = 100; Performance ≥ 98 — the median of 3 runs on
  a stand with production compression.
- AA contrast for all text/background pairs — from the computed colors of the real page at 375 and 1440, not from a
  token list.
- Keyboard: everything interactive is reachable and visibly focused; sticky layers do not cover the focused element
  (WCAG 2.4.11) and are opaque.
- State (current page, selected item) is distinguished not only by color (WCAG 1.4.1).
- The first screen is checked at 375/768/1440 **and** in laptop windows 1280×590 and 1536×730 (1080p at 150% and
  125%), on phones 320×568, 360×640 and landscape 844×390, 667×375, 740×360: the heading and the main button are fully
  visible.
- Large elements are sized from the window (width and height) with bounds, not a fixed px range.
- First-load weight of the home page ≤ 300 KB (≤ 150 KB without fonts). Checks cover every page of the build.
- Phones: `viewport-fit=cover`, a sticky bar above the gesture area (`env(safe-area-inset-*)`); zoom is not disabled
  (`user-scalable=no` is not allowed).
- Fonts: `font-display: optional` + preload of the page language's subset — no swap and no shift.
- **Desktop app:** Windows scaling at 125/150% (screenshots with simulated scaling), the longest strings (usually
  German) are not truncated, every new control has theming and localization, reduced motion.

## 7. Security

- CSP without `unsafe-inline` for scripts, HSTS and the other headers [auto: header test].
- Endpoints only from contracts: validation, size limit, rate limit, no secrets in client code; a security audit
  before deploying server code.
- Repository internals (paths, branches, internal notes) are not shown on public pages.
- Third-party material (skills, fonts, code): a compatible license, its text next to the copy, the source pinned by full
  SHA in `SOURCES.md`; skill files are pinned by hash and checked by a test (a skill is instructions for an agent).
- Accounts — a separate ADR before the first line of code (`08`).

## 8. Legal

- **Privacy:** who the operator is; what is collected and why; recipients and processors (hosting, storage, the
  notification messenger — everything the code sends data to), every network call the app makes; cross-border
  transfers; the legal basis; the user's rights. Unknowns — `{{FACT:…}}` and a question for a lawyer.
- **Terms:** before publishing; the final text after a lawyer; the strict build does not pass without the date of the
  legal review.
- Versions of the terms are numbered; any edit to the published version is a new version that takes effect after 14
  days (immediately for legal or security reasons), the user accepts again; the previous version stays available.
- No terms that are void for consumers (a full exclusion of liability, unilateral changes without notice, restricting
  the choice of court, waiving the right to go to court).
- **One point of consent.** If the terms are accepted in the app, the website has no "by downloading you accept"; every
  download button has a line "will ask you to accept the terms on first launch", clearly visible (right next to it, not
  smaller than the caption, the link differs in color and underline).
- A cookie banner — only if non-essential cookies appear.
- **Analytics server-side only:** no third-party script, pixel, cookie or identifier, no IP, User-Agent or Referer;
  every field is listed in the Privacy policy; the report calls requests requests, not visitors.
- Required disclaimers (independence from the brands mentioned, the product's limitations) — on the home page and in
  the terms, with the same meaning.
- The printable version of a document contains the address and the version number.

## 9. Publishing gate

- The strict build fails on any stub: a fact not filled in, no release, an empty screenshot frame, "coming later", no
  dates for the terms version.
- Before the announcement — one run of an autonomous pentest (for example, shannon or strix) against your own domain;
  a HIGH is a task before launch.

### Website checklist before publishing

Can be checked by a script (the "[auto]" mark appears once the check actually works, §0):
- Your own 404 page with a way back, and the server really returns status 404.
- Every page has its own `<title>` and `description`; the social image and text (`og:*`), favicon and `lang` are set.
- `sitemap.xml` and `robots.txt` are in place. A page that must stay out of search is closed with `noindex` or a
  password: `robots.txt` is not meant for that
  ([Google](https://developers.google.com/search/docs/crawling-indexing/robots/intro)).
- Meaningful images have `alt`, decorative ones have it empty; no broken internal links.
- Forms can be completed from the keyboard, every field has a label, errors are written as text next to the field.

By eye:
- Who is responsible for the site and how to reach them. If there are payments — refund terms before the "Pay" button.
- A form asks only for what is needed. Newsletter consent is a separate checkbox, off by default.
- Every third-party embed (video, map, widget, font) is needed and named in the Privacy policy; otherwise remove it.
- Rights to all images, fonts and icons are confirmed.
- After a form or a payment it is clear what happened and what comes next. Promise a response time only if you keep it.
- No unsupported claims and no borrowed or made-up testimonials.

For a local business only: a map and directions, opening hours, LocalBusiness markup, a team photo. An online product
does not need these.

## 10. Instructions and help

- A section starts with the **symptom**: in the user's words or the exact window text — people search for their error.
  Window texts only from facts or screenshots, not from memory.
- Do not advise disabling system protection features or adding the program to exclusions; do not claim "the file is
  safe". Instead — a hash check with a self-verifying command.
- **Do not draw copies of system windows** (neither in HTML nor as an image): on a site that distributes software it
  looks like phishing.
- A command for the user verifies the result itself (`True`/`False`) instead of asking to compare 64 characters by eye;
  straight quotes and normal spaces; a command block scrolls instead of wrapping.
- **What can be copied is exactly what is visible** (protection against ClickFix and clipboard swapping); next to it —
  what the command does; the "file not found" case is explained before "what to do with the result".
- The anchors the app links to are a contract and are not renamed.
- External links — only to the manufacturer's official pages.
- Content is not hidden in accordions where people search with Ctrl+F; FAQPage/HowTo markup is not needed.
- Instructions for the owner — as Windows PowerShell commands (`$env:NAME="value"; command`, `curl.exe`), if the owner
  is on Windows.

## 11. Brand and palette — how to set them up in a new project

- `DESIGN.md` (the style brief) is filled in by the owner: the product in one line, audience and tone, 2–3 references
  with what exactly you like in them, anti-references, color and fonts, the mark, imagery and motion, the interface's
  voice, principles. The agent does not make up empty sections — it escalates.
- The website palette comes from the app's default theme — the product looks like one thing.
- Colors with AA contrast; one that fails is replaced by the nearest passing one, and this is noted in the PR.
- Figures for versions, sizes, dates and hashes — tabular figures.
- The main visual — real screenshots of the product, no foreign material.
- **The logo comes in four versions:** primary (mark + name), secondary (another layout, for example stacked), name
  only, mark only. Each in SVG, in a single color, and on dark and light backgrounds; the mark reads at 16 px.
- **The name is checked before the design:** the domain and handles are free, trademark registers and search show
  nothing similar in the same field, it has no bad meaning in the product's languages. Do not trust an AI's story about
  a word's origin or "no such company exists" without checking.
- **One brand for several products:** "<Brand> for <task>", a shared site with sections. A separate name only for a
  cheaper line (`09`). Someone else's trademark in the name is a question for a lawyer.
- Tone: confident, short, no pathos; we speak in facts.
