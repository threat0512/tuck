#import "bar.m"
#include <assert.h>

void tuck_update(bool collapse, double screen) {
    tuck_draw(screen > 0 ? 992 : 0, collapse, "Test");
}

int main(void) {
    @autoreleasepool {
        [NSApplication.sharedApplication setActivationPolicy:NSApplicationActivationPolicyAccessory];
        Tuck *app = [Tuck new];
        [app applicationDidFinishLaunching:[NSNotification notificationWithName:NSApplicationDidFinishLaunchingNotification object:NSApp]];
        [app arrange:nil];
        assert([arrow.button.title containsString:@"chevron"]);
        assert(NSEqualSizes(up.size, NSMakeSize(17, 10)) && NSEqualSizes(up.size, down.size));
        NSImage *prepared = gap.button.image;
        assert(prepared && !gap.visible && !anchor.button.image);
        for (int i = 0; i < 4; i++) {
            bool hide = i % 2 == 0;
            [app toggle:nil];
            assert(arrow.button.image == (hide ? down : up));
            assert(!arrow.button.title.length);
            assert(gap.visible == hide && gap.length == 992 && gap.button.image == prepared);
            assert(anchor.visible && anchor.length == (hide ? 992 : 0));
            assert(anchor.button.image == (hide ? prepared : nil));
        }
    }
}
