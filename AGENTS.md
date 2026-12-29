# Tuck

Tuck is a small, Blood-first alternative to Thaw for macOS 27. It lives in the menu bar, not the Dock. Keep it to one chevron: users ⌘-drag icons to its left, click to hide or restore them, and right-click for options. Don't add a visible divider, manage icons automatically, or poll other apps. Tuck must not request Accessibility or Screen Recording access.

## Where changes belong

- `main.blood` owns the entry point, spacer sizing, and toggle policy. Prefer Blood for new logic. Keep the Objective-C bridge in `bar.m` focused on AppKit events, drawing, and status items. Keep FFI signatures and `package.blood` in sync.
- Preserve the two spacers. macOS can discard a single oversized item. On expansion, hide `gap` and leave `anchor` registered at zero width with no image. Removing both can change their order. `Divider` is a saved position, not a line to draw.
- Keep `collapsed` explicit. Reopening Tuck or changing displays must restore icons. macOS controls overflow and animation; check the rendered menu bar, not just handler timings.

## Verify changes

Use Apple Silicon macOS 27, Xcode Command Line Tools, and Blood (tested with 0.0.25). Iterate with `blood test`. Before shipping code, run:

```sh
make test
blood check && blood lint
xcrun clang -Wall -Wextra -Werror -fobjc-arc -fsyntax-only bar.m bar_test.m
make APP=build/staged/Tuck.app
codesign --verify --strict --verbose build/staged/Tuck.app
```

`make test` runs Blood tests and `bar_test.m` in a graphical session. The native test stubs the Blood callback. For changes to hiding or placement, also use a disposable menu bar icon to verify repeated hide/show cycles and recovery on reopen. Never rearrange the user's icons or change Thaw.

During local testing, deploy each verified app build to `build/Tuck.app` and restart that copy without asking. Verify the new build is running. Leave other copies and unrelated apps alone.

## Repository

[threat0512/tuck](https://github.com/threat0512/tuck) is public. Keep commits focused, with regression tests alongside the behavior they cover. In the maintainer's checkout, push verified changes to the tracked GitHub branch without asking again. Verify the remote commit and never force-push. Exclude `build/`, personal paths, and desktop captures. Update `README.md` when setup or usage changes and this file when architecture, constraints, or verification steps change.
