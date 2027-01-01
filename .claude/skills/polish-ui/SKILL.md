---
name: polish-ui
description: Polishes a screen so it stays coherent with the design of the rest of the app, with evidence instead of taste. Looks at Dribbble, open source Flutter apps and the official Apple and Google apps, removes the clichés that make a UI look AI-generated, and proposes concrete changes before any code. Use when the user says a screen "looks AI", "parece muy AI", generic or unpolished, asks to polish or "pulir" the UI, or wants design references. Not for a bug in a layout or for a design the user has already approved.
---

# Polish the UI

The user decides the look. This skill brings evidence and a proposal, and stops there.

1. **See the real screen and the app's design.** Take a screenshot of the running app, in light and
   dark, of this screen and the others. Read `lib/app/app_theme.dart` and the widgets the app already
   has. That is the design to follow: its colours, text styles, spacing and way of showing a planet
   stay unless the user says otherwise.
2. **Name the job of the screen** in one sentence, such as "find a near planet that may be habitable".
   Anything on the screen that doesn't help with it is a candidate to remove.
3. **Look at references.** Pick the sources below that fit, and look at the pictures, not only at the
   text. Three to five good references are enough.
4. **Go through the clichés** below and list the ones the screen has, with the widget that shows each.
5. **Propose.** Show a mockup in light and dark, then a plan in the format of `/plan-slice`. Each
   change says whether it comes from the app's design, a reference or a cliché. Say how many
   references you looked at and how. Then wait for approval.

## Sources

| Source | What it is good for | How to look |
|---|---|---|
| Dribbble | Composition, and how others draw this subject | Built-in browser: `https://dribbble.com/search/<words-with-dashes>`. Direct requests (`curl`) are refused. Search the component ("planet list mobile app"), not the mood ("beautiful UI") |
| Open source Flutter apps | What survives real use, and how it is built | The lists [awesome-open-source-flutter-apps](https://github.com/fluttergems/awesome-open-source-flutter-apps) and [open-source-flutter-apps](https://github.com/tortuvshin/open-source-flutter-apps). Screenshots are in each README, fonts in each `pubspec.yaml`. Good finishes: Finamp, Anytime Podcast Player, MeRead, Cashew |
| Apple's apps | Lists, hierarchy, type sizes | `https://itunes.apple.com/lookup?id=<id>` gives `screenshotUrls`. Stocks 1069512882, Weather 1069513131, Books 364709193 |
| Google's apps | Colour for state, Android habits | The same lookup: Calendar 909319292, Home 680819774, Maps 585027354 |
| Apple's guidelines | Rules and sizes to quote | `https://developer.apple.com/tutorials/data/design/human-interface-guidelines/<page>.json`, such as `typography` or `lists-and-tables` |
| Material 3 | Android rules | `https://m3.material.io`, in the browser. Don't quote a size you didn't read there |

- Dribbble shots are often concepts that nobody shipped. When one disagrees with a shipped app or a
  platform guideline, the shipped app wins.
- When a reference disagrees with the app's design, the app's design wins.
- Take the idea, never the work: no copied artwork, icons, text or whole layouts.
- Don't sign in, save or download anything on these sites. If one asks for a login or a check that you
  are human, move to the next source and say so.

## Clichés to remove

A cliché stays only when the user or the brand in `assets/branding/` chose it on purpose.

**Colour**
- Cream paper with a garnet, terracotta or sage accent, or purple and indigo gradients.
- An accent used as decoration. Here it marks one thing: what the user is looking for.
- Glow, glass or blur with no function.

**Type**
- A display serif on a tool, an italic for "elegance", or two families where weight and size would do.
  Use the system font unless the brand has its own.
- Sizes that are almost the same. Keep three or four steps that are easy to tell apart.

**Layout**
- Double rules, ornamental lines, and cards inside cards.
- A card for every row of a long list. Rows with a thin divider are easier to scan.
- Huge empty spaces that push the content off the first screen.

**Content**
- Placeholder art: the same circle, icon or gradient in every row. Show the real thing or leave it out.
- The same word in every row, such as a unit note or "(estimated)", and data that repeats the title.
- Slogans and subtitles that say nothing. Each line of text gives a fact or an action.
- Emoji as icons, and a badge on everything.

## Before you call it polished

- It looks like the same app as the other screens: same theme, and the same thing drawn the same way.
- It works in light, dark, English, Spanish and with large text, seen on a simulator.
- Small text has a contrast of at least 4.5:1 with its background.
- Something was removed. If the proposal only adds, go back to step 2.
