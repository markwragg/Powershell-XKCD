# Change Log

## [1.12.10] - 2026-12-18

* `Start-XKCD` now redraws to fit when the terminal window is resized, re-centering the banner, controls, image, and alt text for the new width (once the window stops changing size, so dragging an edge redraws just once when you let go). The secret admin console does the same, replaying the session so far around a re-centered banner without losing anything you'd half-typed at the prompt -- and its prompt now supports Up/Down to recall earlier commands and Escape to clear the line.
* Kitty/iTerm2 renders in the shared session image cache are now keyed by the column width they were rendered at, so a comic revisited after a resize is re-rendered at the right size instead of reusing one sized for the old width.

## [1.12.9] - 2026-11-12

* `Start-XKCD` easter egg improvements.

## [1.12.8] - 2026-10-31

* `Show-XKCD` and `Show-XKCDExplanation` now cache each comic's rendered terminal image for the rest of the session, so redisplaying one -- e.g. paging back to it with `-Previous`, or viewing its explanation right after -- skips re-rendering it, which for Sixel in particular can take a while. This cache is shared with `Start-XKCD`'s own (previously separate) session cache, so a comic already rendered by any one of these cmdlets is reused by the others too, in either direction.
* Adds a `-Resume` switch to `Show-XKCD`, to display whichever comic you last read, as recorded in the state file (the same record used by `-Next`/`-Previous`, `Test-XKCD`, and `Start-XKCD`'s own `-Resume`) -- falls back to the latest comic if the state file has no record yet.
* Adds an `-AsPlainText` switch to `Get-XKCDExplanation`, to strip the Markdown-style bold/italic, inline code, and link/url formatting it normally includes from the returned `Explanation`, `Transcript`, and `Discussion` properties, down to fully plain text. Defaults to the value saved with `Set-XKCDDefault -AsPlainText`, if any.

## [1.12.7] - 2026-10-28

* `Start-XKCD`'s random seasonal banner emoji is now picked once per session instead of re-randomizing on every redraw, so it stays the same one as you page through comics (`P`/`N`/etc.) instead of changing each time.

## [1.12.6] - 2026-10-28

* `Start-XKCD`'s seasonal banner emoji is now randomly picked from a small set each time, instead of always being the same one: 🎃/👻/🦇/💀 in October, 🎄/🎅/🎁/🔔 in December.
* Adds a `-Resume` switch to `Start-XKCD`, to open the viewer on whichever comic you last read, as recorded in the state file (the same record used by `Get-XKCD`/`Show-XKCD`'s `-Next`/`-Previous` and by `Test-XKCD`) -- falls back to the latest comic if the state file has no record yet.
* `Start-XKCD` no longer blocks behind a slow Sixel render when paging quickly through comics -- a waiting keypress now abandons an in-progress conversion straight away instead of finishing it first, so `P`/`N`/etc. feel immediate even before a comic has finished rendering.
* `Start-XKCD`'s left/right arrow keys now support Shift+Left/Shift+Right to jump 10 comics at a time instead of 1, clamped to the first/latest comic.

## [1.12.5] - 2026-10-28

* `Start-XKCD`'s ASCII art banner is striped with the colours of the original 8-colour pride flag in June (Pride Month), instead of its usual solid yellow.


## [1.12.4] - 2026-10-27

* `Start-XKCD` now has a secret.

## [1.12.3] - 2026-10-27

* `Start-XKCD`'s ASCII art banner now gets a seasonal flourish: a 🎃 either side of its "X88K" line in October, and a 🎄 in December.
* `Start-XKCD` now caches each comic's rendered terminal image for the rest of the session, so revisiting one (e.g. via `P`/`N`/`F`/`L`/`G`) redisplays it instantly instead of re-rendering it -- which for Sixel in particular can take a while.

## [1.12.2] - 2026-10-27

* Adds a `-Random` switch to `Start-XKCD`, to open the viewer on a random comic instead of the latest one, optionally bounded by `-Minimum`/`-Maximum` (aliased `-Min`/`-Max`), matching `Get-XKCD`'s existing `-Random` parameters.
* `Start-XKCD`'s `-Number` now accepts pipeline input (including by property name, e.g. from `Get-XKCD`), so `Get-XKCD -Random | Start-XKCD` opens the viewer on that comic.

## [1.12.1] - 2026-10-26

* `Start-XKCD`'s `P`/`N` (and the left/right arrow keys), `F`, and `L` controls now show an in-place "You're already viewing the first/latest comic" message instead of redrawing the identical frame when you're already at that end of the archive.
* `Start-XKCD`'s `G` control now validates the comic number you enter: a blank/non-numeric/out-of-range entry, or one that's syntactically valid but doesn't correspond to an actual comic (e.g. a gap in the archive), shows an in-place message instead of silently doing nothing or redrawing. Re-prompting after a failed attempt reuses the same input line -- moving up one line first if a message from the previous attempt is still showing, so it stays visible, then clearing it once you start typing again.
* `Start-XKCD` now hides the blinking console cursor for the duration of the viewer, restoring it on exit (including on error or Ctrl+C).
* Fixes several warnings in `Start-XKCD` (image not downloaded yet, high-quality fallback, no inline image protocol detected, image render failure, and Sixel's "large image, may take a while" notice) showing up in an inconsistent spot -- sometimes after the frame had already finished drawing, or interleaved oddly within it -- because they went through PowerShell's separate warning stream rather than being written as part of the frame itself, like everything else in it. All of these now render inline, in a consistent spot; the large-image notice in particular now appears *before* the slow Sixel conversion it's warning about (rather than only after), and gets cleanly replaced by the comic once it's ready instead of lingering above it.
* Fixes a black bar sometimes appearing under a comic's image:
  * For Sixel (`Show-XKCD` and `Start-XKCD` alike): the Sixel escape sequence's background-selection parameter was left at its default, which fills any pixel no colour run ever touches with an opaque background colour (typically black) -- this showed up as a bar under the image whenever its height wasn't an exact multiple of 6 (the size of a Sixel band), which is most of the time. Unset pixels are now explicitly left transparent instead.
  * For Kitty/iTerm2 specifically in `Show-XKCD`: image rendering now requests an explicit column count (as `Start-XKCD` already did), rather than leaving sizing to the client's own default -- avoiding a similar bar caused by a partial trailing cell row of background padding, and making `Show-XKCD`'s image sizing consistent with `Start-XKCD`'s.

## [1.12.0] - 2026-10-26

* Adds `Start-XKCD`, a full-screen terminal interface for browsing the archive without leaving it -- a TUI parody of xkcd.com itself, complete with its own ASCII art banner and tagline:
  * The current comic's title, image (centered -- exactly for Kitty/iTerm2, approximately for Sixel), and alt text are framed by a control bar shown both above and below the image.
  * `G` prompts for a specific comic number to jump to; `F`/`L` jump straight to the first/latest comic; `P`/`N` (or the left/right arrow keys) display the previous/next comic; `R` displays a random comic; `Q`/`Esc` exits back to your normal console.
  * By default it opens on the latest comic; use `Start-XKCD 2000` to open on a specific one instead.
  * Supports `-HighQuality` and `-Offline` (with `-DownloadPath`), working the same way they do on `Show-XKCD`, and updates the same state file used by `-Next`/`-Previous` and `Test-XKCD`.
  * `Set-XKCDDefault -HighQuality/-Offline/-CachePath/-StatePath` also apply to `Start-XKCD`, since it shares these preferences with `Show-XKCD`.
* Adds a `-Columns` parameter to the internal terminal image renderer so Kitty/iTerm2 images can be rendered at an exact column width (used by `Start-XKCD` to center them precisely); `Show-XKCD` and `Export-XKCDTerminalImage` are unaffected.

## [1.11.0] - 2026-10-06

* Adds an `-Offline` switch to `Get-XKCD`, `Show-XKCD`, `Find-XKCD`, `Export-XKCDTerminalImage` and `Test-XKCD`, so each can work entirely from the local cache/previously downloaded images, without contacting the xkcd API:
  * `Get-XKCD -Offline` returns comic data from the local cache (also used to determine the "latest" comic for `-Random`/`-Newest`/`-Next`/`-Previous`) instead of querying the API. Warns and skips any requested comic that isn't in the cache.
  * `Show-XKCD -Offline` does the same, and renders the comic's image from a copy previously saved with `-Download` (looked up via a new `-DownloadPath` parameter) instead of downloading it. If that image hasn't been downloaded yet, it warns suggesting `-Download` and skips displaying that comic, rather than throwing -- so the rest of a multi-comic request still displays.
  * `Find-XKCD -Offline` has the same effect as the existing `-SkipCacheRefresh` switch, searching the cache as it currently exists on disk without refreshing it first.
  * `Export-XKCDTerminalImage -Offline` gets comic data from the cache and renders its image from a copy previously saved with `Get-XKCD -Download` (via the same new `-DownloadPath` parameter), instead of fetching either from the API.
  * `Test-XKCD -Offline` checks the local cache for the latest comic, or (with `-Number`) whether a specific comic exists in it, instead of querying the API.
  * `Get-XKCD`, `Show-XKCD`, `Export-XKCDTerminalImage` and `Test-XKCD` also gain a `-CachePath` parameter (matching `Find-XKCD`'s existing one) to specify where `-Offline` looks for cached comic data.
* Adds an `-Offline` preference to `Set-XKCDDefault`, to configure the above switch by default across all five cmdlets.

## [1.10.6] - 2026-10-06

* Added `-SkipCacheRefresh` to `Find-XKCD` to allow a user to skip the refresh of the Comic cache, in case they want `Find-XKCD` to work entirely offline.
* Updated `Set-XKCDDefault` to allow the configuration of a default preference for the new `-SkipCacheRefresh` switch.

## [1.10.5] - 2026-10-05

* Added `.Link` entries for each cmdlet so that `Get-Help <cmdlet> -Online` opens the GitHub Wiki based help page.

## [1.10.4] - 2026-10-05

* The `-Num` parameter on `Get-XKCD`, `Get-XKCDCache`, `Show-XKCD`, `Export-XKCDTerminalImage`, `Test-XKCD`, `Get-XKCDExplanation` and `Show-XKCDExplanation` is now named `-Number`, with `-Num` kept as an alias -- needed so piping a comic object (e.g. from `Find-XKCD`) still binds its `num` property by name. `Get-XKCD`'s and `Get-XKCDExplanation`'s `-Min`/`-Max` are similarly now named `-Minimum`/`-Maximum`, without an alias, since PowerShell already resolves `-Min`/`-Max` as unambiguous abbreviations of the new names.

## [1.10.3] - 2026-10-01

* Adds `-Year`, `-Month` and `-Day` parameters to `Find-XKCD` and `Get-XKCDCache`, to restrict results to comics published in the given year(s), month(s) (1-12) and/or day(s) of the month -- e.g. `Get-XKCDCache -Year 2010` or `Find-XKCD -Query 'Spider' -Year 2010,2011`. Each can be combined with the cmdlet's existing filters (`-Num` on `Get-XKCDCache`; the text search and `-Or`/`-And`/`-Not` on `Find-XKCD`).

## [1.10.2] - 2026-10-01

* `Get-XKCDCache` now adds the same `date`/`html_img`/`html` properties and `XKCD.Comic` type name as `Get-XKCD`, so its output picks up the same curated list/table formatting instead of PowerShell's default property dump. Adds a `-Raw` switch to return each comic exactly as cached, as before.
* Fixes `Update-XKCDCache` duplicating the newest already-cached comic every time it refreshed the cache with newer comics -- the refresh loop started at the existing last-cached comic number instead of the one after it, so that comic was re-fetched and appended a second time. This had already left 7 duplicate entries in the shipped cache (comics 2126, 2128, 2944, 3290, 3291, 3301, 3304), which have been removed.

## [1.10.1] - 2026-09-30

* Adds `-Number` as an alias for the `-Num` parameter on `Get-XKCD`, `Get-XKCDCache`, `Test-XKCD`, `Get-XKCDExplanation`, `Show-XKCD`, `Show-XKCDExplanation` and `Export-XKCDTerminalImage`.
* `Get-XKCD`'s default list view no longer shows `Html Img`/`Html` (still available as properties, e.g. `(Get-XKCD).html`, just not displayed by default).

## [1.10.0] - 2026-09-30

* Adds a format file (`xkcd.Format.ps1xml`) that improves the default output of `Get-XKCD` and `Find-XKCD`. `Get-XKCD` now defaults to a curated list view (`Num`, `Title`, `Date`, `Alt`, `Img`, `News`/`Transcript` when present, `Html Img`, `Html`), better suited to its usual single-comic result. `Find-XKCD` defaults to a table (`Num`, `Date`, `Title`, `Img`), better suited to scanning a set of search results; the matched `query` property is still there, just not shown by default -- see it via `Format-List`, or `Select-Object`/`Group-Object query` as before. Both also expose the other layout via an explicit `Format-Table`/`Format-List`. Comic objects are now tagged with the `XKCD.Comic` type name (and `XKCD.Comic.Search` for `Find-XKCD` results) to drive this.
* Adds a `date` property (a real `[datetime]`, not just a display column) to comic objects returned by `Get-XKCD` and `Find-XKCD`, computed from `day`/`month`/`year`, so results can actually be sorted/filtered by date -- e.g. `Get-XKCD -Newest 20 | Where-Object date -gt (Get-Date).AddDays(-30)`.
* Adds a `-Raw` switch to `Get-XKCD`, to return the comic object exactly as received from the xkcd API, without the `date`/`html_img`/`html` properties or `XKCD.Comic` type name it normally adds.
* `Find-XKCD`'s `-Query` now accepts an array of search strings, matching a comic if it contains ANY of them in a single call (e.g. `Find-XKCD -Query 'Spider','Robot'`), alongside the existing per-item pipeline behaviour (`'Spider','Robot' | Find-XKCD`). Each result's `query` property reflects exactly which term(s) it actually matched -- the `-Query`/`-Or` term(s), plus any `-And` terms (always part of the match) -- not just whatever was passed in. Also adds `-Or` (further terms to match, alongside `-Query`), `-And` (terms that must ALL also match), and `-Not` (terms that must NONE match), so more complex queries can be built in one call, e.g. `Find-XKCD -Query 'Spider' -Not 'Man'` matches comics with 'Spider' but excludes any that also have 'Man' in the title.
* Adds a `-Raw` switch to `Find-XKCD`, to return each matching comic exactly as cached, without the `date`/`html_img`/`html` properties or `XKCD.Comic`/`XKCD.Comic.Search` type names it normally adds (the `query` property is still added).
* Adds an `-AddToProfile` switch to `Test-XKCD`, to add `if (Test-XKCD -Quiet) { Test-XKCD }` to your PowerShell profile (creating the profile file, and its containing directory, if either doesn't already exist), so new comics are reported automatically on every new session. Does nothing if that line is already present, and supports `-WhatIf`. A new `-RemoveFromProfile` switch undoes this -- removing the line (and, if present, the comment `-AddToProfile` adds above it) from the profile, or doing nothing if it's not there.

## [1.9.0] - 2026-09-30

* Fixes `Get-XKCD` not updating the state file's `LastRead`/`LastViewed` markers unless `-Show` was also specified. Previously only `Show-XKCD`/`Get-XKCD -Show` tracked this, so e.g. `Get-XKCD -Previous` on its own always returned the same comic, and `Get-XKCD -Next` returned a comic two ahead of whatever `-Previous` had just returned, since neither call ever recorded having moved. Now, any `Get-XKCD` call that returns a comic -- the default latest comic, `-Num`, `-Random`, `-Newest`, `-Next`, or `-Previous` -- updates the state the same way `Show-XKCD` already does, so `-Next`/`-Previous` page one comic further each time they're called, and a plain `Get-XKCD` sets the marker to the latest comic (or, for a multi-comic request like `-Newest`, the last one returned).
* Adds a `-NoStateUpdate` switch to `Get-XKCD`, to look up a comic without moving the `-Next`/`-Previous` marker -- useful for checking a specific comic without losing your place. `Show-XKCDExplanation` and `Export-XKCDTerminalImage` now use this internally for the same reason, since fetching a comic to explain or export it was never meant to count as reading it via `Get-XKCD`.

## [1.8.1] - 2026-09-23

* Adds `html_img` and `html` properties to the comic objects returned by `Get-XKCD` and `Find-XKCD`, for embedding a comic in HTML output. `html_img` is just an `<img>` tag; `html` wraps that same tag in a link to the comic's page on xkcd.com. Alt/title text is HTML-encoded.
* Moves the default location of saved preferences (`Set-XKCDDefault`) and view-tracking state (`Show-XKCD`, `Get-XKCD -Show`, `Test-XKCD`) from inside the module's own install folder to a new `.xkcd` folder in the user's home directory, so they survive a module upgrade instead of being silently orphaned in the old version's folder -- PowerShell Gallery installs each version into its own version-numbered directory. Existing preferences/state are migrated automatically the first time they're read after upgrading.

## [1.8.0] - 2026-09-23

* Fixes Sixel image rendering (used by `Show-XKCD`, `Show-XKCDExplanation`, and `Export-XKCDTerminalImage`) failing on Linux and macOS. `ConvertTo-XKCDSixel` decoded images with `System.Drawing`, which has been Windows-only since .NET 6. Windows still uses `System.Drawing` as before, so Windows behaviour and performance are unchanged. Linux/macOS now decode PNG images (everything xkcd has served since roughly comic #150) with a new private `ConvertFrom-XKCDPngImage` function instead, a pure PowerShell/.NET decoder with no platform dependency; other formats -- namely the JPEGs used by xkcd's oldest comics (up to roughly #130) -- still can't be rendered as Sixel there.
* Raises the standard Sixel rendering width from 640px to 740px, matching xkcd.com's own cap on comic image width, so wide comics render at the same size/detail as on the real site. The `-HighQuality` cap rises correspondingly, from 800px to 925px, to keep it a meaningfully sharper step up from standard quality.

## [1.7.3] - 2026-09-01

* Fixes `-HighQuality` on `Show-XKCD`, `Show-XKCDExplanation`, and `Export-XKCDTerminalImage` having no visible effect in terminals using the Sixel graphics protocol -- the higher resolution `_2x` source image was fetched but then downscaled straight back to the same 640px cap used for standard quality, so it always displayed at the same size. Sixel rendering now uses an 800px cap when `-HighQuality` is specified, so the extra resolution is actually visible on screen. Kitty and iTerm2 were unaffected, as neither is downscaled to a fixed width.

## [1.7.2] - 2026-08-30

* Fixes the published module missing its comic cache (`XKCD.json`) since moving to publishing a single combined psm1 file.

## [1.7.1] - 2026-08-30

* Fixes the deploy pipeline so it actually publishes the combined single-file module built by the `CombineFunctionsAndStage` build task, rather than always silently falling back to the uncombined source. A psake `Properties` variable referenced in `deploy.psdeploy.ps1` was never visible there, since `Invoke-PSDeploy` dot-sources that file from inside PSDeploy's own module function scope, which module boundaries keep separate from psake's -- so every previous release was published from source regardless of whether `CombineFunctionsAndStage` had run.

## [1.7.0] - 2026-08-30

* Adds new `Export-XKCDTerminalImage` and `Import-XKCDTerminalImage` cmdlets. `Export-XKCDTerminalImage` renders a comic using whichever inline graphics protocol your terminal supports (Sixel, Kitty, or iTerm2) and saves it to a file -- alongside every field `Get-XKCD` returns for that comic -- so it can be redisplayed instantly later without needing network access or having to regenerate the image again (which for Sixel in particular can take a while for large images). Throws if the destination file already exists; use `-Force` to overwrite it. `Import-XKCDTerminalImage` writes the saved image from an exported file straight to the console, warning (but still displaying it) if the saved graphics protocol doesn't match the one detected for the current terminal.
* Adds a `-Path` parameter to `Show-XKCD` to display the full comic -- title, image, and alt text -- from a file previously saved with `Export-XKCDTerminalImage`, instead of fetching it from the xkcd API. Accepts pipeline input, including directly from `Export-XKCDTerminalImage -PassThru` or `Get-ChildItem`.

## [1.6.4] - 2026-08-29

* Adds an `-Explain` switch to `Get-XKCD`, to display a comic's explanation via `Show-XKCDExplanation` instead of returning the comic object, without needing to call `Show-XKCDExplanation` separately.

## [1.6.3] - 2026-08-29

* Adds `-Next` and `-Previous` parameters to `Get-XKCD` and `Show-XKCD`, to get/display the comic after or before the one most recently displayed (in either direction) via `Show-XKCD` or `Get-XKCD -Show`, as tracked in a new `LastRead` record in the state file -- kept separate from the `LastViewed` high-water mark `Test-XKCD` uses to report new comics, so paging backward with `-Previous` doesn't affect that count. Returns/displays nothing (rather than throwing) if there's no comic before #1 or after the latest comic.
* Comics rendered via the Sixel graphics protocol (used by `Show-XKCD`, `Get-XKCD -Show`, and `Show-XKCDExplanation`) now show a warning first if the image is large enough that rendering may take a noticeable while, since the per-pixel conversion cost scales with image size.
* Adds a `-Num` parameter to `Test-XKCD` to test whether a specific numbered comic exists, returning `$true` or `$false`, instead of checking for new comics against the local state file.

## [1.6.2] - 2026-08-29

* `Get-XKCDExplanation` now only fetches the "Transcript" and "Discussion" sections (an extra API call each) when `-Transcript`, `-Discussion`, or `-Full` is specified, matching what `-Show` already displays -- the "Explanation" is still always retrieved. Sections that aren't requested are omitted from the returned object entirely, rather than being included empty. Previously all three were always fetched and returned regardless of the switches used.

## [1.6.1] - 2026-08-28

* `Show-XKCDExplanation` now displays the comic's alt text underneath its image, matching `Show-XKCD`.
* Adds an `-Explanation` switch to `Get-XKCDExplanation` and `Show-XKCDExplanation`. `-Explanation`, `-Transcript`, and `-Discussion` now each display exactly the section(s) requested -- e.g. `-Transcript` on its own displays just the transcript, not the explanation -- as text only, without fetching or showing the comic image; the title and a link to the explanation are still shown. Use `-Full` to always display all three sections alongside the comic image.
* The "Explanation" section heading is now always shown, even when it's the only section displayed.
* Adds `-Random` (`-Min`/`-Max`), `-Newest`, and `-Open`/`-Force` parameters to `Get-XKCDExplanation`, matching `Get-XKCD`.
* Adds an `-Explanation` preference to `Set-XKCDDefault`, alongside the existing `-Transcript`, `-Discussion`, and `-Full`.

## [1.6.0] - 2026-08-28

* Adds a new `Get-XKCDExplanation` cmdlet, which retrieves a comic's "Explanation", "Transcript", and reader "Discussion" (from its explain xkcd talk page) via the [explain xkcd](https://www.explainxkcd.com/) wiki's MediaWiki API, with wiki markup stripped for readability. All three are always included on the returned object.
* Adds a new `Show-XKCDExplanation` cmdlet (and a `-Show` switch on `Get-XKCDExplanation`) to display a comic's title, a hyperlink to its explain xkcd page, publish date, a hyperlink to it, image, and explanation in the console, with `-Transcript`, `-Discussion`, and `-Full` switches to also display the transcript and/or discussion, each under its own heading. Discussion messages show reply nesting as indentation and highlight each message's signature. Bold and italic text is rendered as such, code formatting in the explanation (including plain indented code samples) is highlighted, and links -- external, to other explain xkcd pages, and to Wikipedia/what-if.xkcd.com articles referenced via wiki templates -- are rendered as working hyperlinks on the linked words themselves, without printing the url.
* Adds a new `Test-XKCD` cmdlet to check how many new comics have been published since the last one viewed via `Show-XKCD` or `Get-XKCD -Show`, with `-Quiet`, `-Detailed`, and `-WhatIf` support.
* Adds new `Set-XKCDDefault` and `Get-XKCDDefault` cmdlets to save and inspect default preferences (`-HighQuality`, `-Path`, `-FullSearch`, `-CachePath`, `-StatePath`) used automatically by other cmdlets in the module, so common parameters no longer need repeating on every call.
* `Show-XKCD`'s title is now bold, underlined, and coloured for better visibility, and the console output now also includes the comic's publish date and a hyperlink to it on xkcd.com.

## [1.5.3] - 2026-08-27

* Fixes VS Code image detection: `WT_SESSION` (set by Windows Terminal) is now checked after `TERM_PROGRAM -eq 'vscode'` rather than before, since `WT_SESSION` can be inherited into VS Code's integrated terminal (e.g. when VS Code itself is launched from within a Windows Terminal session) and was previously suppressing the one-time "enable terminal.integrated.enableImages" warning.

## [1.5.2] - 2026-08-27

* Adds a new `Get-XKCDCache` cmdlet to query the local comic cache directly (optionally filtered by `-Num`), without hitting the XKCD API for each comic. It warns if the cache is missing or out of date rather than refreshing it automatically -- run `Update-XKCDCache` to do that.
* `Show-XKCD` and `Get-XKCD -Show` can now render images in VS Code's integrated terminal, which supports the Sixel protocol via its `terminal.integrated.enableImages` setting. A one-time warning is shown if that setting doesn't appear to be enabled. Fixes [#10]((https://github.com/markwragg/Powershell-XKCD/issues/10). Thanks [@GJPearl](https://github.com/GJPearl)!

## [1.5.1] - 2026-08-27

* `Find-XKCD` now accepts `-Query` from the pipeline and supports multiple queries in one call.
* Adds a `-FullSearch` switch to `Find-XKCD` to match against the whole comic object instead of just the title.
* `Find-XKCD` now tags each result with a `query` NoteProperty matching the search term, so results can be grouped or filtered by query.
* All XKCD API and web requests now use HTTPS.

## [1.5.0] - 2026-08-27

* Adds a new `Show-XKCD` cmdlet which displays a comic's title, image, and alt text directly in the console. The image is rendered inline if your terminal supports the Sixel, Kitty, or iTerm2 graphics protocol.
* Adds a `-Show` switch to `Get-XKCD` as a shorthand for `Get-XKCD | Show-XKCD`. Note that when `-Show` is used the comic object is not returned.
* `-HighQuality` now also applies when using `-Show` or `Show-XKCD`, displaying the higher resolution (_2x) version of the image where available.

## [1.4.82] - 2026-08-27

* Implements `-HighQuality` switch to download the high quality version of the image where available per Issue [#8](https://github.com/markwragg/Powershell-XKCD/issues/8). Thanks [@nlsdg](https://github.com/nlsdg)!
* Fixes download of image with incorrect extension per Issue [#9](https://github.com/markwragg/Powershell-XKCD/issues/9). Thanks [@nlsdg](https://github.com/nlsdg)!

## [1.4.81] - 2020-02-25

* Test deployment.

## [1.4.78] - 2019-03-26

* Adds a new `Update-XKCDCache` cmdlet to refresh the local comic cache used by `Find-XKCD`, including a `-CachePath` parameter and `-WhatIf`/`-Confirm` support. `Find-XKCD` now delegates its cache handling to it and also gains its own `-CachePath` parameter.

## [1.4.76] - 2019-03-26

* `Get-XKCD -Open` now prompts for confirmation before opening 10 or more comics in your browser; adds a `-Force` switch to bypass the prompt.

## [1.4.73] - 2019-03-25

* Adds an `-Open` switch to `Get-XKCD` to open the returned comic(s) in your default web browser.
* `Find-XKCD` results can now be piped directly into `Get-XKCD -Open`, e.g. `Find-XKCD -Query 'Spider' | Get-XKCD -Open`.

## [1.4.70] - 2019-03-21

* Adds a new `Find-XKCD` cmdlet, which searches comic titles against a local cache of the XKCD API (built automatically on first use, and refreshed if out of date), per Issue [#2](https://github.com/markwragg/Powershell-XKCD/issues/2).

## [1.4.67] - 2018-09-18

* `Get-XKCD`: `-Max` is now only resolved (which requires an extra API call) when actually needed, rather than on every invocation.
* `Get-XKCD`: `-Num` now also accepts values from the pipeline by property name.

## [1.4.66] - 2018-09-17

* Fixes module loading on non-Windows platforms (PowerShell Core) by using cross-platform path separators when importing functions.

## [1.4.52] - 2018-04-10

* Fixes the module manifest to correctly declare `RootModule`, which could otherwise prevent the module from loading correctly.

## [1.4.5] - 2017-01-21

* Initial release. Adds the `Get-XKCD` cmdlet to retrieve comic details from the XKCD API, with `-Random` (`-Min`/`-Max`), `-Newest`, and `-Num` parameter sets, plus a `-Download` switch (with `-Path`) to save the comic image locally.
