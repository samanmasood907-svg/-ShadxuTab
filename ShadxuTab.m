#import <UIKit/UIKit.h>

@interface ShadxuLauncherHook : NSObject
@end

@implementation ShadxuLauncherHook

+ (void)load {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self injectShadxuSidebarButton];
    });
}

+ (void)injectShadxuSidebarButton {
    UIWindow *window = nil;
    for (UIWindowScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (scene.activationState == UISceneActivationStateForegroundActive) {
            window = scene.windows.firstObject;
            break;
        }
    }
    if (!window) return;

    UIView *indicator = [[UIView alloc] initWithFrame:CGRectMake(8, 225, 3, 28)];
    indicator.backgroundColor = [UIColor colorWithRed:0.1 green:0.95 blue:0.3 alpha:1.0];
    indicator.layer.cornerRadius = 1.5;
    indicator.hidden = YES;
    indicator.tag = 9901;
    [window addSubview:indicator];

    UIButton *shadxuBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    shadxuBtn.frame = CGRectMake(18, 220, 38, 38);
    shadxuBtn.layer.cornerRadius = 19;
    shadxuBtn.clipsToBounds = YES;
    shadxuBtn.layer.borderWidth = 1.5;
    shadxuBtn.layer.borderColor = [UIColor colorWithRed:0.1 green:0.95 blue:0.3 alpha:0.8].CGColor;
    
    UIImage *logo = [UIImage imageNamed:@"shadxu-icon.png"];
    if (logo) {
        [shadxuBtn setImage:logo forState:UIControlStateNormal];
    } else {
        [shadxuBtn setTitle:@"S" forState:UIControlStateNormal];
        shadxuBtn.backgroundColor = [UIColor darkGrayColor];
    }
    
    [shadxuBtn addTarget:self action:@selector(openShadxuPage) forControlEvents:UIControlEventTouchUpInside];
    [window addSubview:shadxuBtn];
}

+ (void)openShadxuPage {
    UIWindow *window = nil;
    for (UIWindowScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (scene.activationState == UISceneActivationStateForegroundActive) {
            window = scene.windows.firstObject;
            break;
        }
    }
    UIView *indicator = [window viewWithTag:9901];
    indicator.hidden = NO;

    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"SHADXU ROLEPLAY"
                                                                   message:@"سێرڤەری تایبەت بە SHADXU چالاکە (Host & Guest Scripts: UNLOCKED)"
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"باشە" style:UIAlertActionStyleDefault handler:nil]];
    [window.rootViewController presentViewController:alert animated:YES completion:nil];
}

@end
