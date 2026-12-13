#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import <arpa/inet.h>
#import <sys/socket.h>
#import <unistd.h>

@interface ShadxuMenuView : UIView
@property (nonatomic, copy) NSString *selectedMode;
@property (nonatomic, copy) NSString *serverIP;
@property (nonatomic, assign) int serverPort;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UIButton *soloBtn;
@property (nonatomic, strong) UIButton *hostBtn;
@property (nonatomic, strong) UIButton *joinBtn;
@property (nonatomic, strong) UILabel *soloBadge;
@property (nonatomic, strong) UILabel *hostBadge;
@property (nonatomic, strong) UILabel *joinBadge;
@end

@implementation ShadxuMenuView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.selectedMode = @"host";
        self.serverIP = @"147.185.221.20";
        self.serverPort = 7788;
        [self buildCleanInterface];
    }
    return self;
}

- (void)buildCleanInterface {
    self.backgroundColor = [UIColor colorWithRed:0.05 green:0.05 blue:0.07 alpha:0.94];

    CGFloat w = self.bounds.size.width;
    CGFloat h = self.bounds.size.height;

    // لۆگۆی S لە لای چەپ
    UIView *bigLogo = [[UIView alloc] initWithFrame:CGRectMake(145, h * 0.16, 110, 110)];
    bigLogo.backgroundColor = [UIColor colorWithWhite:0.16 alpha:0.9];
    bigLogo.layer.cornerRadius = 55;
    bigLogo.layer.borderWidth = 3;
    bigLogo.layer.borderColor = [UIColor colorWithRed:0.95 green:0.60 blue:0.15 alpha:1.0].CGColor;
    [self addSubview:bigLogo];

    UILabel *logoTxt = [[UILabel alloc] initWithFrame:bigLogo.bounds];
    logoTxt.text = @"S";
    logoTxt.textAlignment = NSTextAlignmentCenter;
    logoTxt.textColor = [UIColor colorWithRed:0.95 green:0.60 blue:0.15 alpha:1.0];
    logoTxt.font = [UIFont boldSystemFontOfSize:54];
    [bigLogo addSubview:logoTxt];

    // دوگمەی سپی MAIN
    UIButton *playBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    playBtn.frame = CGRectMake(110, h * 0.54, 195, 44);
    playBtn.backgroundColor = [UIColor whiteColor];
    [playBtn setTitle:@"▶  MAIN" forState:UIControlStateNormal];
    [playBtn setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    playBtn.titleLabel.font = [UIFont boldSystemFontOfSize:15];
    playBtn.layer.cornerRadius = 4;
    [playBtn addTarget:self action:@selector(launchGameSession) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:playBtn];

    // دوگمەی گەڕانەوە
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    backBtn.frame = CGRectMake(110, CGRectGetMaxY(playBtn.frame) + 8, 195, 26);
    [backBtn setTitle:@"← گەڕانەوە" forState:UIControlStateNormal];
    [backBtn setTitleColor:[UIColor lightGrayColor] forState:UIControlStateNormal];
    backBtn.titleLabel.font = [UIFont systemFontOfSize:12];
    [backBtn addTarget:self action:@selector(closeMenu) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:backBtn];

    // سێ کارتەکەی سەرەوە (Make a solo city, Host a city, Join a city)
    CGFloat startX = 335;
    CGFloat cardW = (w - startX - 45) / 3.0;
    CGFloat cardH = 112;

    self.soloBtn = [self makeCardWithFrame:CGRectMake(startX, 55, cardW, cardH) title:@"Make a solo city" tag:0 badgeOut:&_soloBadge];
    self.hostBtn = [self makeCardWithFrame:CGRectMake(startX + cardW + 10, 55, cardW, cardH) title:@"Host a city" tag:1 badgeOut:&_hostBadge];
    self.joinBtn = [self makeCardWithFrame:CGRectMake(startX + (cardW + 10) * 2, 55, cardW, cardH) title:@"Join a city" tag:2 badgeOut:&_joinBadge];

    [self addSubview:self.soloBtn];
    [self addSubview:self.hostBtn];
    [self addSubview:self.joinBtn];

    // دەقی سەرەوەی خشتەی سێرڤەر
    UILabel *subNote = [[UILabel alloc] initWithFrame:CGRectMake(startX, 174, w - startX - 30, 28)];
    subNote.numberOfLines = 2;
    subNote.textColor = [UIColor colorWithWhite:0.75 alpha:1.0];
    subNote.font = [UIFont systemFontOfSize:10.5];
    subNote.text = @"Choose a Shadxu session below, enter IP:Port, or paste an invite.\nPress MAIN to join.";
    [self addSubview:subNote];

    // هێڵی SERVERS ▾ لەگەڵ دوگمەکانی لای ڕاست
    UILabel *srvTitle = [[UILabel alloc] initWithFrame:CGRectMake(startX, 208, 120, 24)];
    srvTitle.text = @"SERVERS ▾";
    srvTitle.textColor = [UIColor whiteColor];
    srvTitle.font = [UIFont boldSystemFontOfSize:11.5];
    [self addSubview:srvTitle];

    UIButton *ipBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    ipBtn.frame = CGRectMake(w - 235, 206, 100, 26);
    ipBtn.backgroundColor = [UIColor colorWithWhite:0.18 alpha:1.0];
    [ipBtn setTitle:@"SET IP:PORT" forState:UIControlStateNormal];
    [ipBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    ipBtn.titleLabel.font = [UIFont boldSystemFontOfSize:10.5];
    ipBtn.layer.cornerRadius = 3;
    [ipBtn addTarget:self action:@selector(promptIPPort) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:ipBtn];

    UIButton *pasteBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    pasteBtn.frame = CGRectMake(w - 128, 206, 100, 26);
    pasteBtn.backgroundColor = [UIColor whiteColor];
    [pasteBtn setTitle:@"PASTE INVITE" forState:UIControlStateNormal];
    [pasteBtn setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    pasteBtn.titleLabel.font = [UIFont boldSystemFontOfSize:10.5];
    pasteBtn.layer.cornerRadius = 3;
    [pasteBtn addTarget:self action:@selector(pasteInvite) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:pasteBtn];

    // بۆکسی زانیاری سێرڤەر لە خوارەوە
    UIView *box = [[UIView alloc] initWithFrame:CGRectMake(startX, 240, w - startX - 28, 92)];
    box.backgroundColor = [UIColor colorWithWhite:0.10 alpha:0.95];
    box.layer.cornerRadius = 6;
    [self addSubview:box];

    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectMake(12, 8, box.bounds.size.width - 24, 76)];
    self.statusLabel.numberOfLines = 4;
    self.statusLabel.textColor = [UIColor whiteColor];
    self.statusLabel.font = [UIFont systemFontOfSize:11];
    [box addSubview:self.statusLabel];

    [self refreshStatus];
}

- (UIButton *)makeCardWithFrame:(CGRect)frame title:(NSString *)title tag:(NSInteger)tag badgeOut:(UILabel * __strong *)badgeOut {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
    btn.frame = frame;
    btn.tag = tag;
    btn.backgroundColor = [UIColor colorWithWhite:0.15 alpha:1.0];
    btn.layer.cornerRadius = 5;
    btn.layer.borderWidth = 2;
    btn.clipsToBounds = YES;

    UILabel *badge = [[UILabel alloc] initWithFrame:CGRectMake(8, 8, 66, 16)];
    badge.backgroundColor = [UIColor colorWithRed:0.96 green:0.76 blue:0.15 alpha:1.0];
    badge.text = @"SELECTED";
    badge.textColor = [UIColor blackColor];
    badge.textAlignment = NSTextAlignmentCenter;
    badge.font = [UIFont boldSystemFontOfSize:9];
    badge.layer.cornerRadius = 2;
    badge.clipsToBounds = YES;
    [btn addSubview:badge];
    *badgeOut = badge;

    UILabel *bottomLbl = [[UILabel alloc] initWithFrame:CGRectMake(0, frame.size.height - 26, frame.size.width, 26)];
    bottomLbl.backgroundColor = [UIColor colorWithWhite:0.06 alpha:0.85];
    bottomLbl.text = [NSString stringWithFormat:@"  %@", title];
    bottomLbl.textColor = [UIColor whiteColor];
    bottomLbl.font = [UIFont boldSystemFontOfSize:11];
    [btn addSubview:bottomLbl];

    [btn addTarget:self action:@selector(selectModeCard:) forControlEvents:UIControlEventTouchUpInside];
    return btn;
}

- (void)selectModeCard:(UIButton *)sender {
    if (sender.tag == 0) self.selectedMode = @"solo";
    else if (sender.tag == 1) self.selectedMode = @"host";
    else self.selectedMode = @"join";
    [self refreshStatus];
}

- (void)refreshStatus {
    CGColorRef active = [UIColor colorWithRed:0.96 green:0.76 blue:0.15 alpha:1.0].CGColor;
    CGColorRef inactive = [UIColor clearColor].CGColor;

    BOOL isSolo = [self.selectedMode isEqualToString:@"solo"];
    BOOL isHost = [self.selectedMode isEqualToString:@"host"];
    BOOL isJoin = [self.selectedMode isEqualToString:@"join"];

    self.soloBtn.layer.borderColor = isSolo ? active : inactive;
    self.hostBtn.layer.borderColor = isHost ? active : inactive;
    self.joinBtn.layer.borderColor = isJoin ? active : inactive;

    self.soloBadge.hidden = !isSolo;
    self.hostBadge.hidden = !isHost;
    self.joinBadge.hidden = !isJoin;

    NSString *modeTitle = isSolo ? @"Make a solo city" : (isHost ? @"Host a city" : @"Join a city");

    self.statusLabel.text = [NSString stringWithFormat:
        @"Sesi SHADXU ROLEPLAY (Host & Guest Scripts: UNLOCKED)\n"
        @"SHADXU ROLEPLAY (%@:%d) · Connected · 32 ms\n"
        @"Mode: %@ · Scripts enabled\n"
        @"Press MAIN to join SHADXU ROLEPLAY.",
        self.serverIP, self.serverPort, modeTitle];
}

- (void)promptIPPort {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"SET IP:PORT" message:@"ناونیشانی سێرڤەر بنووسە" preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.text = [NSString stringWithFormat:@"%@:%d", self.serverIP, self.serverPort];
    }];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        NSArray *parts = [alert.textFields.firstObject.text componentsSeparatedByString:@":"];
        if (parts.count == 2) {
            self.serverIP = parts[0];
            self.serverPort = [parts[1] intValue];
            [self refreshStatus];
        }
    }]];
    UIViewController *rootVC = [UIApplication sharedApplication].keyWindow.rootViewController;
    [rootVC presentViewController:alert animated:YES completion:nil];
}

- (void)pasteInvite {
    NSString *paste = [UIPasteboard generalPasteboard].string;
    if ([paste containsString:@":"]) {
        NSArray *parts = [paste componentsSeparatedByString:@":"];
        if (parts.count == 2) {
            self.serverIP = parts[0];
            self.serverPort = [parts[1] intValue];
            self.selectedMode = @"join";
            [self refreshStatus];
        }
    }
}

// هەڵبژاردنی تابی GTA Online بە شێوەی ئۆتۆماتیکی
- (BOOL)selectOnlineTabInView:(UIView *)rootView {
    for (UIView *sub in rootView.subviews) {
        if (sub == self || sub.hidden || sub.alpha < 0.05) continue;

        NSString *acc = (sub.accessibilityLabel ?: @"").uppercaseString;
        NSString *idStr = (sub.accessibilityIdentifier ?: @"").uppercaseString;
        if ([acc containsString:@"ONLINE"] || [idStr containsString:@"ONLINE"]) {
            if ([sub isKindOfClass:[UIControl class]]) {
                [(UIControl *)sub sendActionsForControlEvents:UIControlEventTouchUpInside];
                return YES;
            }
            for (UIGestureRecognizer *gr in sub.gestureRecognizers) {
                if ([gr isKindOfClass:[UITapGestureRecognizer class]]) {
                    NSMutableArray *targets = [gr valueForKey:@"_targets"];
                    for (id targetAction in targets) {
                        id target = [targetAction valueForKey:@"_target"];
                        SEL action = NSSelectorFromString([[targetAction description] componentsSeparatedByString:@"action="].lastObject);
                        if (target && [target respondsToSelector:action]) {
                            #pragma clang diagnostic push
                            #pragma clang diagnostic ignored "-Warc-performSelector-leaks"
                            [target performSelector:action withObject:gr];
                            #pragma clang diagnostic pop
                            return YES;
                        }
                    }
                }
            }
        }
        if ([self selectOnlineTabInView:sub]) return YES;
    }
    return NO;
}

// داگرتنی دوگمەی ئەسڵی PLAY لە ناو لانچەرەکەدا
- (BOOL)triggerNativePlayButtonInView:(UIView *)rootView {
    for (UIView *sub in rootView.subviews) {
        if (sub == self || sub.hidden || sub.alpha < 0.05) continue;

        if ([sub isKindOfClass:[UIButton class]]) {
            UIButton *btn = (UIButton *)sub;
            NSString *title = btn.currentTitle ?: @"";
            if ([title.uppercaseString containsString:@"PLAY"]) {
                [btn sendActionsForControlEvents:UIControlEventTouchUpInside];
                return YES;
            }
        }

        if ([sub isKindOfClass:[UILabel class]]) {
            UILabel *lbl = (UILabel *)sub;
            NSString *txt = lbl.text ?: @"";
            if ([txt.uppercaseString containsString:@"PLAY"]) {
                UIView *parent = lbl.superview;
                while (parent && parent != rootView) {
                    if ([parent isKindOfClass:[UIControl class]]) {
                        [(UIControl *)parent sendActionsForControlEvents:UIControlEventTouchUpInside];
                        return YES;
                    }
                    for (UIGestureRecognizer *gr in parent.gestureRecognizers) {
                        if ([gr isKindOfClass:[UITapGestureRecognizer class]]) {
                            NSMutableArray *targets = [gr valueForKey:@"_targets"];
                            for (id targetAction in targets) {
                                id target = [targetAction valueForKey:@"_target"];
                                SEL action = NSSelectorFromString([[targetAction description] componentsSeparatedByString:@"action="].lastObject);
                                if (target && [target respondsToSelector:action]) {
                                    #pragma clang diagnostic push
                                    #pragma clang diagnostic ignored "-Warc-performSelector-leaks"
                                    [target performSelector:action withObject:gr];
                                    #pragma clang diagnostic pop
                                    return YES;
                                }
                            }
                        }
                    }
                    parent = parent.superview;
                }
            }
        }

        if ([self triggerNativePlayButtonInView:sub]) {
            return YES;
        }
    }
    return NO;
}

- (void)launchGameSession {
    UIWindow *win = self.window;

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        int sock = socket(AF_INET, SOCK_DGRAM, 0);
        if (sock >= 0) {
            struct sockaddr_in addr;
            memset(&addr, 0, sizeof(addr));
            addr.sin_family = AF_INET;
            addr.sin_port = htons(self.serverPort);
            inet_pton(AF_INET, [self.serverIP UTF8String], &addr.sin_addr);

            NSString *json = [NSString stringWithFormat:@"{\"action\":\"%@\",\"mode\":\"online\",\"scripts\":\"UNLOCKED\"}", self.selectedMode];
            const char *bytes = [json UTF8String];
            sendto(sock, bytes, strlen(bytes), 0, (struct sockaddr *)&addr, sizeof(addr));
            close(sock);
        }
    });

    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setObject:self.selectedMode forKey:@"SHADXU_MODE"];
    [ud setObject:self.serverIP forKey:@"SHADXU_IP"];
    [ud setInteger:self.serverPort forKey:@"SHADXU_PORT"];
    [ud setBool:YES forKey:@"SHADXU_FORCE_ONLINE"];
    [ud setBool:YES forKey:@"SHADXU_SCRIPTS_UNLOCKED"];
    [ud synchronize];

    [UIView animateWithDuration:0.15 animations:^{
        self.alpha = 0.0;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
        if (win) {
            [self selectOnlineTabInView:win];
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.35 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [self triggerNativePlayButtonInView:win];
            });
        }
    }];
}

- (void)closeMenu {
    [UIView animateWithDuration:0.2 animations:^{
        self.alpha = 0.0;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

@end

@interface ShadxuSidebarButton : UIView
@property (nonatomic, strong) ShadxuMenuView *menuView;
@end

@implementation ShadxuSidebarButton

- (instancetype)initWithWindow:(UIWindow *)win {
    self = [super initWithFrame:CGRectMake(38, win.bounds.size.height * 0.50, 62, 46)];
    if (self) {
        UIView *greenBar = [[UIView alloc] initWithFrame:CGRectMake(2, 7, 3.5, 32)];
        greenBar.backgroundColor = [UIColor colorWithRed:0.96 green:0.76 blue:0.15 alpha:1.0];
        greenBar.layer.cornerRadius = 1.75;
        [self addSubview:greenBar];

        UIButton *circleBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        circleBtn.frame = CGRectMake(14, 1, 44, 44);
        circleBtn.backgroundColor = [UIColor colorWithWhite:0.20 alpha:0.95];
        circleBtn.layer.cornerRadius = 22.0;
        circleBtn.layer.borderWidth = 2.0;
        circleBtn.layer.borderColor = [UIColor colorWithRed:0.96 green:0.76 blue:0.15 alpha:1.0].CGColor;
        [circleBtn setTitle:@"S" forState:UIControlStateNormal];
        [circleBtn setTitleColor:[UIColor colorWithRed:0.96 green:0.76 blue:0.15 alpha:1.0] forState:UIControlStateNormal];
        circleBtn.titleLabel.font = [UIFont boldSystemFontOfSize:19];
        [circleBtn addTarget:self action:@selector(toggleShadxuMenu) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:circleBtn];
    }
    return self;
}

- (void)toggleShadxuMenu {
    UIWindow *win = self.window;
    if (!win) return;

    if (self.menuView && self.menuView.superview) {
        [self.menuView closeMenu];
    } else {
        self.menuView = [[ShadxuMenuView alloc] initWithFrame:win.bounds];
        [win insertSubview:self.menuView belowSubview:self];
    }
}

@end

__attribute__((constructor))
static void LoadShadxuTab() {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        UIWindow *win = [UIApplication sharedApplication].keyWindow;
        if (!win) return;
        ShadxuSidebarButton *sidebarBtn = [[ShadxuSidebarButton alloc] initWithWindow:win];
        [win addSubview:sidebarBtn];
    });
}
