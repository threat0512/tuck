#import <AppKit/AppKit.h>

extern void tuck_update(bool collapse, double screen);

static NSStatusItem *arrow, *gap, *anchor;
static NSImage *leftChevron, *rightChevron, *space;
static CGFloat barWidth;
static bool collapsed;
static NSString *const setupHint = @"⌘-drag icons left of the chevron";
static NSString *const menuHint = @"Right-click for options and Quit";
static NSString *const didCollapse = @"DidCollapse";

@interface Tuck : NSObject <NSApplicationDelegate>
@end

static NSImage *chevron(NSString *name) {
    NSImage *symbol = [NSImage imageWithSystemSymbolName:name accessibilityDescription:nil];
    NSImage *image = [NSImage imageWithSize:NSMakeSize(17, 17) flipped:NO drawingHandler:^BOOL(NSRect rect) {
        [symbol drawInRect:NSInsetRect(rect, 3.5, 0)];
        return YES;
    }];
    image.template = YES;
    return image;
}

static NSStatusItem *spacer(NSString *name) {
    NSStatusItem *item = [NSStatusBar.systemStatusBar statusItemWithLength:18];
    item.autosaveName = name;
    item.button.enabled = NO;
    item.button.accessibilityElement = NO;
    return item;
}

void tuck_draw(double width, bool hide, const char *label) {
    if (width > 0 && width != space.size.width) {
        space = [NSImage imageWithSize:NSMakeSize(width, 14) flipped:NO drawingHandler:^BOOL(NSRect rect) {
            NSRectFillUsingOperation(rect, NSCompositingOperationClear);
            return YES;
        }];
        gap.visible = NO;
        gap.length = width;
        gap.button.image = space;
    }
    // Removing both lets MenuBarAgent reinsert them on the wrong side of the
    // chevron. Keep the boundary registered but draw nothing when expanded.
    collapsed = hide;
    anchor.length = hide ? width : 0;
    anchor.button.image = hide ? space : nil;
    gap.visible = hide;

    if (hide && arrow.button.title.length) {
        [NSUserDefaults.standardUserDefaults setBool:YES forKey:didCollapse];
        arrow.button.title = @"";
        arrow.button.imagePosition = NSImageOnly;
    }
    NSString *state = hide ? @"Collapsed" : @"Expanded";
    arrow.button.image = hide ? rightChevron : leftChevron;
    arrow.button.accessibilityLabel = [NSString stringWithFormat:@"Tuck, %@. %@", state, @(label)];
    arrow.button.toolTip = [NSString stringWithFormat:@"Tuck: %@ — %@\n%@", state, @(label), menuHint];
}

@implementation Tuck
- (void)applicationDidFinishLaunching:(NSNotification *)note {
    leftChevron = chevron(@"chevron.left");
    rightChevron = chevron(@"chevron.right");
    arrow = [NSStatusBar.systemStatusBar statusItemWithLength:NSVariableStatusItemLength];
    arrow.autosaveName = @"Chevron";
    arrow.button.target = self;
    arrow.button.action = @selector(press:);
    [arrow.button sendActionOn:NSEventMaskLeftMouseDown | NSEventMaskRightMouseUp];

    gap = spacer(@"Space");
    anchor = spacer(@"Divider"); // Keep the saved position from earlier builds.
    anchor.visible = YES;
    [self applicationDidChangeScreenParameters:note];
    if (![NSUserDefaults.standardUserDefaults boolForKey:didCollapse]) [self arrange:nil];
}

- (void)press:(NSStatusBarButton *)sender {
    NSEvent *event = NSApp.currentEvent;
    // A Command-drag ending on our controls is placement, not a toggle.
    if (event.modifierFlags & NSEventModifierFlagCommand) return;
    if (event.type == NSEventTypeRightMouseUp || (event.modifierFlags & NSEventModifierFlagControl)) {
        NSMenu *menu = [NSMenu new];
        [menu addItem:[NSMenuItem sectionHeaderWithTitle:collapsed ? @"Tuck: Collapsed" : @"Tuck: Expanded"]];
        [menu addItemWithTitle:collapsed ? @"Show Icons" : @"Hide Icons" action:@selector(toggle:) keyEquivalent:@""].target = self;
        [menu addItemWithTitle:@"Arrange Icons…" action:@selector(arrange:) keyEquivalent:@""].target = self;
        [menu addItem:NSMenuItem.separatorItem];
        [menu addItemWithTitle:@"Quit Tuck" action:@selector(terminate:) keyEquivalent:@"q"].target = NSApp;
        [NSMenu popUpContextMenu:menu withEvent:event forView:sender];
        return;
    }
    [self toggle:sender];
}

- (void)arrange:(id)sender {
    tuck_update(false, barWidth);
    arrow.button.title = [setupHint stringByAppendingString:@"  ·  Right-click for menu"];
    arrow.button.imagePosition = NSImageRight;
}

- (void)toggle:(id)sender {
    tuck_update(!collapsed, barWidth);
}

// Opening the app again is an escape hatch if the chevron itself overflows.
- (BOOL)applicationShouldHandleReopen:(NSApplication *)app hasVisibleWindows:(BOOL)visible {
    if (arrow) tuck_update(false, barWidth);
    return NO;
}

- (void)applicationDidChangeScreenParameters:(NSNotification *)note {
    if (!arrow) return;
    // ponytail: one layout for the main display. Reopen rather than move other apps' icons.
    NSScreen *screen = NSScreen.screens.firstObject;
    CGFloat rightOfNotch = NSWidth(screen.auxiliaryTopRightArea);
    barWidth = rightOfNotch > 0 ? rightOfNotch : NSWidth(screen.frame);
    tuck_update(false, barWidth);
}
@end

void tuck_run(void) {
    @autoreleasepool {
        NSApplication *app = NSApplication.sharedApplication;
        [app setActivationPolicy:NSApplicationActivationPolicyAccessory];
        Tuck *delegate __attribute__((objc_precise_lifetime)) = [Tuck new];
        app.delegate = delegate;
        [app run];
    }
}
