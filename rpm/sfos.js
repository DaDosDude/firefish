// Sailfish OS phone defaults: ~397 dpi panel (1032x2272), scale 1 in the compositor.
// PhoneScale.sys.mjs sets it for the phone that it runs on; 2.4 is for the Jolla Phone.
pref("layout.css.devPixelsPerPx", "2.4");
pref("browser.uidensity", 2);
pref("dom.w3c_touch_events.enabled", 1);
// Sites can ask whether there is a touchscreen, and otherwise show their version for a mouse. As on Android:
// a finger (1) is the only pointer, and it can not hover.
pref("dom.w3c_touch_events.legacy_apis.enabled", true);
pref("ui.primaryPointerCapabilities", 1);
pref("ui.allPointerCapabilities", 1);
pref("apz.allow_zooming", true);
pref("browser.tabs.inTitlebar", 1);
pref("widget.gtk.overlay-scrollbars.enabled", true);
pref("browser.startup.homepage", "about:home");
pref("browser.newtabpage.enabled", true);
pref("browser.window.phone-layout", true);
// Hardware WebRender via libhybris EGL. eglSwapBuffersWithDamage resolves to the raw Android driver entry
// point, which skips libhybris' Wayland posting (no buffer is ever attached: black window), so swap plainly.
pref("gfx.webrender.software", false);
pref("gfx.egl.swap-buffers-with-damage.enabled", false);
pref("media.webspeech.synth.enabled", false);
pref("browser.toolbars.bookmarks.visibility", "never");
pref("dom.meta-viewport.enabled", true);
// general.useragent.override (Android UA for the build's Firefox major version) is appended by deploy.sh.
// window.open() popups (e.g. FxA sign-in/SSO) would otherwise become separate toplevels (new cards under lipstick).
pref("browser.link.open_newwindow", 3);
pref("browser.link.open_newwindow.restriction", 0);
pref("widget.transparent-windows", false);
// The place of the address bar (a switch in Settings, Appearance).
pref("browser.phone-layout.bottom-toolbar", false);
// The one-row toolbar has no room for it: the app menu gets an Extensions entry instead.
pref("extensions.unifiedExtensions.button.always_visible", false);
pref("extensions.unifiedExtensions.button.ignore_attention", true);
// The card in the home screen switcher shows a tab grid and a new tab button (needs lipstick).
pref("browser.window.phone-layout.cover", true);
// Scrolling down hides the address bar (a switch in Settings, Appearance).
pref("browser.window.phone-layout.autohide", "always");
pref("ui.prefersReducedMotion", 1);
pref("toolkit.cosmeticAnimations.enabled", false);
// lipstick ignores xdg_positioner constraint adjustment, so layout must flip popups inside the window.
pref("widget.wayland.constrain-popups-to-window", true);
// Fat-finger hit testing (as on Android). Radii are mm converted via the screen DPI, which Wayland/lipstick may misreport, so pin it.
pref("layout.css.dpi", 397);
pref("ui.touch.radius.enabled", true);
pref("ui.touch.radius.topmm", 3);
pref("ui.touch.radius.rightmm", 3);
pref("ui.touch.radius.bottommm", 3);
pref("ui.touch.radius.leftmm", 3);
pref("ui.mouse.radius.enabled", true);
pref("ui.mouse.radius.topmm", 3);
pref("ui.mouse.radius.rightmm", 3);
pref("ui.mouse.radius.bottommm", 3);
pref("ui.mouse.radius.leftmm", 3);
pref("ui.mouse.radius.reposition", true);
// A long press on a link or image opens the context menu, restyled as a bottom sheet in the phone layout.
pref("apz.longtap_contextmenu.enabled", true);
pref("ui.click_hold_context_menus", false);
// lipstick delivers touches on an open popup to its parent surface, focuses a tapped popup, ignores xdg_toplevel.set_fullscreen.
pref("widget.wayland.redirect-touch-to-popup", true);
pref("widget.wayland.keep-popups-on-focus-transfer", true);
pref("widget.wayland.clipboard.can-store", false);
pref("widget.wayland.emulate-refused-fullscreen", true);
// about:/chrome/moz-extension pages lay out at the window width.
pref("dom.meta-viewport.ignore-in-internal-pages", true);
// Closing the card quits: bring the tabs back on the next start, like Firefox for Android.
pref("browser.startup.page", 3);
// Shows the last page while the app starts (PhonePreviews.sys.mjs).
pref("browser.startup.blankWindow", true);

// Dark by default, for the app and for sites that have a dark version. Both can be changed in Settings.
pref("ui.systemUsesDarkTheme", 1);
pref("layout.css.prefers-color-scheme.content-override", 0);

// Sailfish OS has no default browser setting: don't check for it or ask about it.
pref("browser.shell.checkDefaultBrowser", false);
pref("browser.shell.didSkipDefaultBrowserCheckOnFirstRun", true);
pref("browser.aboutwelcome.enabled", false);

// Ad blocking lists make /etc/hosts huge, and the C library reads it for every host.
pref("network.dns.index-large-hosts-file", true);

// No spell checking in text fields, as on Android: the keyboard does that.
pref("layout.spellcheckDefault", 0);

// The keyboard keeps the word being typed as a composition: suggest while it is typed too,
// not only after a space or period.
pref("browser.urlbar.keepPanelOpenDuringImeComposition", true);
// No popular searches of other people in the address bar.
pref("browser.urlbar.suggest.trending", false);
// Buttons for the Tab key.
pref("browser.urlbar.suggest.quickactions", false);

// Selecting text by touch: a long press in an empty field offers to paste, and the handles stay when a page
// changes the selection.
pref("layout.accessiblecaret.caret_shown_when_long_tapping_on_empty_content", true);
pref("layout.accessiblecaret.script_change_update_mode", 1);

// The font of the app. This one comes with Sailfish OS and is as wide as the one of Android; the default, DejaVu Sans,
// is much wider.
pref("ui.font.caption", "Liberation Sans");
pref("ui.font.caption.size", "15");
pref("ui.font.icon", "Liberation Sans");
pref("ui.font.icon.size", "15");
pref("ui.font.menu", "Liberation Sans");
pref("ui.font.menu.size", "15");
pref("ui.font.message-box", "Liberation Sans");
pref("ui.font.message-box.size", "15");
pref("ui.font.small-caption", "Liberation Sans");
pref("ui.font.small-caption.size", "15");
pref("ui.font.status-bar", "Liberation Sans");
pref("ui.font.status-bar.size", "15");
pref("ui.font.-moz-pull-down-menu", "Liberation Sans");
pref("ui.font.-moz-pull-down-menu.size", "15");
pref("ui.font.-moz-button", "Liberation Sans");
pref("ui.font.-moz-button.size", "15");
pref("ui.font.-moz-list", "Liberation Sans");
pref("ui.font.-moz-list.size", "15");
pref("ui.font.-moz-field", "Liberation Sans");
pref("ui.font.-moz-field.size", "15");

// The home page: the bookmarks are the first tile, and the address bar is the search box.
pref("browser.newtabpage.activity-stream.phoneBookmarks", true);
pref("browser.newtabpage.activity-stream.showSearch", false);
pref("browser.window.phone-layout.newtab-bookmarks", false);

// Sync leaves the home page and new tabs alone: they are different on a computer.
pref("services.sync.prefs.sync.browser.newtabpage.activity-stream.asrouter.userprefs.cfr.addons", false);
pref("services.sync.prefs.sync.browser.newtabpage.activity-stream.asrouter.userprefs.cfr.features", false);
pref("services.sync.prefs.sync.browser.newtabpage.activity-stream.showSearch", false);
pref("services.sync.prefs.sync.browser.newtabpage.activity-stream.showSponsored", false);
pref("services.sync.prefs.sync.browser.newtabpage.activity-stream.showSponsoredTopSites", false);
pref("services.sync.prefs.sync.browser.newtabpage.activity-stream.feeds.topsites", false);
pref("services.sync.prefs.sync.browser.newtabpage.activity-stream.topSitesRows", false);
pref("services.sync.prefs.sync.browser.newtabpage.activity-stream.feeds.section.topstories", false);
pref("services.sync.prefs.sync.browser.newtabpage.activity-stream.section.topstories.rows", false);
pref("services.sync.prefs.sync.browser.newtabpage.activity-stream.feeds.section.highlights", false);
pref("services.sync.prefs.sync.browser.newtabpage.activity-stream.section.highlights.includeVisited", false);
pref("services.sync.prefs.sync.browser.newtabpage.activity-stream.section.highlights.includeBookmarks", false);
pref("services.sync.prefs.sync.browser.newtabpage.activity-stream.section.highlights.includeDownloads", false);
pref("services.sync.prefs.sync.browser.newtabpage.activity-stream.section.highlights.rows", false);
pref("services.sync.prefs.sync.browser.newtabpage.enabled", false);
pref("services.sync.prefs.sync.browser.newtabpage.pinned", false);
pref("services.sync.prefs.sync.browser.startup.homepage", false);
pref("services.sync.prefs.sync.browser.startup.page", false);

// Larger text on sites without a version for phones, like Firefox for Android.
pref("font.size.inflation.minTwips", 120);

// Short clips without sound, as on news sites, do not play on in tabs that you do not see.
pref("media.suspend-hidden-silent-video.enabled", true);

// Behind another app, on a card of the home screen or with the screen off, nothing is drawn and pages slow down,
// as in a tab that is not selected. Sound goes on.
pref("widget.sailfish.pause-hidden-windows", true);
// When the phone runs out of memory, tabs that were not used for a while are unloaded. They load again when opened.
pref("browser.tabs.unloadOnLowMemory", true);
