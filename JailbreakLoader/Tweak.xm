//
//  Tweak.xm
//  SupaLookinLoader
//
//  Created by Weirui Kong on 2026/12/29.
//
// Based on LookinLoader2 by masterKing, under the BSD 3-Clause License in LICENSE.

#import <UIKit/UIKit.h>
#import <dlfcn.h>
#import <rootless.h>

%group ShakeMenu
// The window is the last view in the responder chain, so a shake gets here once, and only if the app didn't handle it.
%hook UIWindow
- (void)motionEnded:(UIEventSubtype)motion withEvent:(UIEvent *)event {
    %orig;
    if (motion != UIEventSubtypeMotionShake) {
        return;
    }
    UIViewController *presenter = self.rootViewController;
    while (presenter.presentedViewController) {
        presenter = presenter.presentedViewController;
    }
    if (!presenter || [presenter isKindOfClass:[UIAlertController class]]) {
        return;
    }
    UIAlertController *menu = [UIAlertController alertControllerWithTitle:@"Supa Lookin" message:nil preferredStyle:UIAlertControllerStyleAlert];
    [menu addAction:[UIAlertAction actionWithTitle:@"Export" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        // The menu has to be gone first, or it would be in the export.
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), dispatch_get_main_queue(), ^{
            [[NSNotificationCenter defaultCenter] postNotificationName:@"SPLK_Export" object:nil];
        });
    }]];
    [menu addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [presenter presentViewController:menu animated:YES completion:nil];
}
%end
%end

%ctor {
    @autoreleasepool {
        NSString *bundleIdentifier = [NSBundle mainBundle].bundleIdentifier;
        NSDictionary *preferences = [NSDictionary dictionaryWithContentsOfFile:ROOT_PATH_NS(@"/var/mobile/Library/Preferences/org.supacode.app.lookin.loader.plist")];
        NSArray *selected = preferences[@"selectedApplications"];
        if (!bundleIdentifier || ![selected isKindOfClass:[NSArray class]] || ![selected containsObject:bundleIdentifier]) {
            return;
        }
        // The app embeds SPLKServer itself; a second copy would clash with it.
        if (NSClassFromString(@"SPLKServerLoader")) {
            NSLog(@"SupaLookinLoader - This app already has SPLKServer.");
            return;
        }
        if (!dlopen(ROOT_PATH("/Library/Frameworks/SPLKServer.framework/SPLKServer"), RTLD_NOW)) {
            NSLog(@"SupaLookinLoader - Failed to load SPLKServer: %s", dlerror());
            return;
        }
        %init(ShakeMenu);
    }
}
