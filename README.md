# Moodboard ✿

Little widgets for a softer Mac desktop. A demo collection of macOS desktop widgets
designed around a Pinterest / moodboard aesthetic: cream paper, washi tape, pressed
flowers, polaroids, serif type and handwritten notes.

## Widgets

| Widget | Sizes | What it does |
| --- | --- | --- |
| **Daily note** | S, M | A gentle line for the day on cream paper, held up with washi tape |
| **Memories** | S, M, L | Your photos as taped-up polaroids, a new one on top every hour |
| **Soft calendar** | S, M | Handwritten month, today circled |
| **Cloud diary** | S, M | Live weather (Open-Meteo, no key) told softly, with a cozy suggestion |
| **Little rituals** | S, M | Tap to log water glasses, tea, journaling, walks (interactive) |
| **Today's little things** | M, L | A to-do list you tick off right on the desktop (interactive) |
| **Color story** | S, M | A curated five-colour palette, new each day |
| **Looking forward to** | S | Counts the sleeps until something lovely |

Four moods: **Oat Latte**, **Sage Garden**, **Dried Rose** and **Lavender Dusk**.
Pick one for the whole app, or a different one per widget via *Edit Widget…*.

## Stack

Swift / SwiftUI, WidgetKit + App Intents (interactive widgets), XcodeGen, macOS 14+.
Same conventions as [Notchify](https://github.com/Khobman/Notchify).

```
Sources/
  App/      gallery window, "make it yours" inspector, preview renderer
  Shared/   themes, decor (paper, tape, sprigs, polaroids), cards, store, intents
  Widget/   WidgetKit bundle, timeline provider, per-widget mood picker
```

## Build

```sh
brew install xcodegen
xcodegen generate
open Moodboard.xcodeproj
```

Set your team under *Signing & Capabilities* for both targets (the app group
`group.com.khobman.moodboard` needs signing to share data with the widgets).

## Previews

CI builds the app on a macOS runner and renders every widget with SwiftUI's
`ImageRenderer` (`Moodboard --render-previews <dir>`), then publishes the PNGs to the
[`previews`](../../tree/previews) branch, so they always match the code.

![Oat Latte](../previews/board-latte.png)
![Lavender Dusk](../previews/board-dusk.png)
