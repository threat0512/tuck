# Tuck

A single chevron for hiding and showing menu bar icons on macOS 27. You choose which icons to tuck away by dragging them. Tuck doesn't manage other apps or require Accessibility or Screen Recording permission.

## Build and run

You'll need an Apple Silicon Mac running macOS 27, Xcode Command Line Tools, and [Blood](https://github.com/anomalyco/blood) (tested with 0.0.25).

```sh
git clone https://github.com/threat0512/tuck.git
cd tuck
make
open build/Tuck.app
```

## Arrange icons

1. Hold **⌘** and drag the icons you want to hide to the **left of Tuck's chevron**.
2. Click the up chevron to hide them. Click the down chevron to bring them back.
3. Right-click the chevron to show the setup hint again or quit Tuck.

If you lose sight of the chevron, open Tuck again to expand the bar.

## How it works

Blood calculates the spacer widths. An Objective-C bridge uses AppKit status items to make icons on the left overflow without changing other apps' settings.

Tuck sizes the spacers for the main display. Results can vary on other displays and with the space available in the menu bar. macOS controls the slide and fade, and may show its own double-chevron overflow button.

Run `make test` to check the sizing logic and repeated AppKit toggles. The AppKit check briefly creates menu bar items and requires a graphical session.
