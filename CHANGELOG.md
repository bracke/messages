# Changelog

Notable changes to messages. Format follows [Keep a Changelog](https://keepachangelog.com/1.1.0/);
versioning follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

`alire.toml` says `0.1.0` and no tag exists. Adash pins this crate **by path**,
so the commit is the version until that changes, and a consumer's release
records which commit it was verified against.

This file starts where it was written rather than reconstructing fifty-six
commits; each of those says in its own message what changed and why.

## [Unreleased]

### Added

- `Messages.Consistency.Check_Text` and `Check_File` take `Only`, the kinds
  of finding to record (`All_Kinds` by default); the rest take no room in
  the report. `catalog_check` gains `--base=<catalog>`, which checks a locale
  kept in a file of its own against the catalog holding the default locale,
  and `--arguments-only`, which records only dropped and invented
  `{arguments}`.

### Changed

- A runtime keeps a message that is text alone as that text, without a
  parse tree, and no longer keeps each message's locale, key and source a
  second time. Rendering and every public answer are unchanged.
- Date-time skeletons render as ICU joins a date and a time ("2/29/2024,
  21:30:07", Arabic "٢٩‏/٢‏/٢٠٢٤، ٢١:٣٠:٠٧") through i18n; the expectations and
  the ICU conformance fixture that pinned the old field-by-field form
  ("2024 2 29 21:30:00 UTC") follow ICU 78.
- Rendering keeps 16 nested plural/selectordinal number texts (was 128) and
  no longer clears them first: Render_Into's frame drops from 538 KB to
  80 KB -- half of Windows' 1 MiB main stack before -- and each render
  skips a 512 KiB zero fill. Deeper nesting is refused when the message is
  compiled, not when it renders: `Messages.Compiled.Max_Number_Depth` (16)
  is the one limit, `Messages.Compiler.Number_Depth` measures a message
  against it, and the cache answers the new `Errors.Nesting_Too_Deep` (a
  Validation_Error diagnostic) instead of compiling a message whose every
  render failed with Parse_Error. Select blocks between plurals do not count.
- A language-region tag without a script falls back to the same region in
  its likely script before the bare script: zh-HK reaches a zh-Hant-HK entry
  (and zh-MO one through zh-Hant-MO), then zh-Hant, as CLDR has it.
- A message found along the requested locale's fallback chain formats in the
  requested locale (an ar entry renders ar-MA's Latin digits, a de entry
  de-AT's grouping and currency separators, a pt entry pt-PT's plural rules),
  as ICU does; one reached only as the default locale keeps its own.

- An entry lookup falls back along CLDR's locale tree: CLDR's parent where it
  names one (es-MX -> es-419, pt-AO -> pt-PT), a region's likely script
  (zh-TW, zh-HK -> zh-Hant), then the tag less its last subtag as before.

- **`{offset, relative, unit}` uses CLDR's names for the offsets it has
  them for**: `yesterday` / `gestern` / `í gær` for -1 day, `übermorgen` for
  +2, `last week`, rather than `1 day ago` and `in 2 days` (ICU's and
  ECMAScript's `numeric: auto`). A locale's runtime relative patterns still
  win over the names.
- `{offset, relative, mon}` .. `{offset, relative, sun}` give CLDR's weekday
  names for -1, 0 and +1 ("last Monday", "letzten Montag", "先週の月曜日");
  other offsets are invalid, as CLDR has no pattern counting weekdays.
- **Catalog entries under `und` are locale-neutral**: found last, after the
  default locale, they render in the requested locale rather than in the
  one they were found under. One `und` entry written in CLDR-backed
  arguments serves every locale.

### Added

- `Messages.Program_Catalog`, a generic over a catalogue path and the host's
  native locale: the one-runtime, render-a-key-or-hand-it-back wrapper that
  launcher and search each carried as a byte-identical copy.
- `Messages.Program_Locale`: the language that wrapper renders in. LC_ALL,
  LC_MESSAGES and LANG still decide when one is set; when none is -- a
  desktop program on Windows or macOS -- the host's own locale, passed in by
  the caller (Hostkit.Host.Native_Locale), does, where both programs had
  always come up in English. "en-GB" and "en_GB" are both read as "en".
- A unit with a range value "low/high" writes the unit once, in the
  locale's range ("1–2 Stunden", "2–5 часов", Arabic "١–٢ ساعة"): the unit
  in the range's plural category by CLDR's plural ranges.
- A unit option may name a grammatical case after `@`:
  `{n, unit, week/unit-width-long@accusative}` renders CLDR's pattern for
  that case ("1 неделю"), and the nominative where the locale has none.

- `{items, list, unit-narrow}`: CLDR's narrow unit list, as a compact
  duration joins its parts ("1 h, 30 min und 5 s"; Japanese with nothing).

- A catalogue check a project can run **without writing Ada**, so a consumer
  keeps its catalogue honest without building a tool of its own first.
- A translation is checked against the message it translates, including the
  case that reads as finished and is not: the original's words left inside a
  translation.
- A caller may say which keys belong to a locale.

### Fixed

- An apostrophe before `#` quotes it only where `#` stands for the number
  (plural and selectordinal branches, and select branches nested in them),
  as ICU's DOUBLE_OPTIONAL mode does. Elsewhere `#` is plain text, so
  "Press '#' key" keeps its apostrophes instead of rendering "Press # key".
- A catalog another task has open loads all the same: GNAT's default open
  form refuses a file the program already has open (`Use_Error: reopening
  shared file`), so `Load_File` -- and the consistency check's reads --
  failed while another task of the program read the same catalog. Both opens
  now say `shared=no`.
- A failing suite now exits non-zero: the test driver set its exit status
  among the statements of its exception handler, where it ran only when
  something raised, so `alr test` passed over failed tests.

- A catalog with `unit` entries loads when i18n's data directory is missing:
  the unit identifier's shape decides validity there, instead of every unit
  counting as unknown and the whole catalog being rejected. Rendering such a
  unit, or a list of several items, then fails instead of printing a bare
  number or items run together, so a caller can fall back.

- Currency, grouping and Thai-digit expectations follow i18n's CLDR
  formatting, each checked against ICU or the CLDR 48 data: no-break
  spaces at the symbol, per-locale symbols, bidi marks, half-even rounding
  of extra fraction digits, "1234" where minimum grouping is 2.

- Ordinal words follow CLDR's rules (33 expectations, verified with ICU):
  Greek "εικοστός πρώτος", Hungarian "huszonegyedik", Portuguese "dois
  milésimo...", and soft hyphens in German, Dutch and Finnish compounds.

- A plural's `#` shows the count as the locale writes numbers, as ICU
  does: Arabic "٢١", French "1,5", grouping included. A negative number
  spelled out reads "minus forty-two" (CLDR's rule), not "- forty-two".

- A rate CLDR has no name for (megabit per second) puts the numerator into
  the denominator's own `perUnitPattern`, as ICU does: "1.5 Mb/s", not
  "1.5 Mb/sec"; Japanese "Mb/秒". Spell-out goes through CLDR's RBNF rules
  (48 expectations follow ICU).

- Byte-exact conformance and example data are written with LF on every host,
  and worked-example output is compared with CRLF normalised — two halves of
  the same Windows failure.
- Bytes are printed as they were read.
- A failing test fails the build.

## Releasing

No procedure yet. The open question is the same one the sibling crates have:
what a version means while every consumer resolves this one by path.
