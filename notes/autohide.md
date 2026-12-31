# Toolbox auto-hide

Pref `browser.window.phone-layout.autohide` (`never`, `landscape`, or `always` as in `rpm/sfos.js`), only with
`browser.window.phone-layout`. Works with the toolbox at the top and at the bottom
(`browser.phone-layout.bottom-toolbar`). Both are switches in Settings, Appearance. Changes apply live.

Android's dynamic toolbar (`apz.dynamic_toolbar`) needs the embedder's compositor UI, so it is not used.

* `PhoneAutohide.sys.mjs` keeps one state per window in the `phone-autohide` root attribute: none = toolbox in the
  layout, `hidden` = `position: fixed` and moved out of the window, so the content area grows into its place. With
  the toolbox at the top, `#browser` slides along from its old place.
* It is never shown over the content: there it covers the sticky headers and footers of pages.
* `PhoneScroll` actor: the child watches `scroll` and reports `down`/`up` after 24 CSS px in one direction and `top` at
  scrollY 0. Pages that scroll less than 100px never report `down`. Scrolling within 400ms after a `resize` is ignored
  (the page clamping to its new size must not look like a swipe). A swipe down that scrolls nothing reports `up`, so
  that the toolbox comes back on pages that lock scrolling.
* Down hides; up, top, urlbar focus, page load start (`busy`), tab switch and an opening popup show it.
* While the urlbar is focused a toolbox at the bottom goes to the top, for the keyboard and the list.
