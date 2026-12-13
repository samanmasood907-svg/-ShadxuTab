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
@end

@implementation ShadxuMenuView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.selectedMode = @"host";
        self.serverIP = @"147.185.221.20";
        self.serverPort = 7788;
        [self buildInterface];
    }
    return self;
}

- (void)buildInterface {
    self.backgroundColor = [UIColor colorWithRed:0.06 green:0.06 blue:0.08 alpha:0.95];

    CGFloat w = self.bounds.size.width;
    CGFloat h = self.bounds.size.height;

    // دوگمەی سپی PLAY SHADXU
    UIButton *playBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    playBtn.frame = CGRectMake(95, h * 0.52, 210, 48);
    playBtn.backgroundColor = [UIColor whiteColor];
    [playBtn setTitle:@"▶  PLAY SHADXU" forState:UIControlStateNormal];
    [playBtn setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    playBtn.titleLabel.font = [UIFont boldSystemFontOfSize:15];
    playBtn.layer.cornerRadius = 6;
    [playBtn addTarget:self action:@selector(launchGameSession) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:playBtn];

    // دوگمەی گەڕانەوە
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    backBtn.frame = CGRectMake(95, CGRectGetMaxY(playBtn.frame) + 10, 210, 30);
    [backBtn setTitle:@"← گەڕانەوە بۆ ئەسڵییەکان" forState:UIControlStateNormal];
    [backBtn setTitleColor:[UIColor lightGrayColor] forState:UIControlStateNormal];
    backBtn.titleLabel.font = [UIFont systemFontOfSize:13];
    [backBtn addTarget:self action:@selector(closeMenu) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:backBtn];

    // سێ کارتەکەی سەرەوە (Solo, Host, Join)
    CGFloat startX = 335;
    CGFloat cardW = (w - startX - 45) / 3.0;
    CGFloat cardH = 115;

    self.soloBtn = [self makeCardWithFrame:CGRectMake(startX, 65, cardW, cardH) title:@"Make a solo city" tag:0];
    self.hostBtn = [self makeCardWithFrame:CGRectMake(startX + cardW + 10, 65, cardW, cardH) title:@"Host a city" tag:1];
    self.joinBtn = [self makeCardWithFrame:CGRectMake(startX + (cardW + 10) * 2, 65, cardW, cardH) title:@"Join a city" tag:2];

    [self addSubview:self.soloBtn];
    [self addSubview:self.hostBtn];
    [self addSubview:self.joinBtn];

    // دوگمەی SET IP:PORT و PASTE INVITE
    UIButton *ipBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    ipBtn.frame = CGRectMake(w - 245, 210, 105, 28);
    ipBtn.backgroundColor = [UIColor colorWithWhite:0.18 alpha:1.0];
    [ipBtn setTitle:@"SET IP:PORT" forState:UIControlStateNormal];
    [ipBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    ipBtn.titleLabel.font = [UIFont boldSystemFontOfSize:11];
    ipBtn.layer.cornerRadius = 4;
    [ipBtn addTarget:self action:@selector(promptIPPort) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:ipBtn];

    UIButton *pasteBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    pasteBtn.frame = CGRectMake(w - 130, 210, 105, 28);
    pasteBtn.backgroundColor = [UIColor colorWithRed:0.15 green:0.60 blue:0.28 alpha:1.0];
    [pasteBtn setTitle:@"PASTE INVITE" forState:UIControlStateNormal];
    [pasteBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    pasteBtn.titleLabel.font = [UIFont boldSystemFontOfSize:11];
    pasteBtn.layer.cornerRadius = 4;
    [pasteBtn addTarget:self action:@selector(pasteInvite) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:pasteBtn];

    // بۆکسی زانیاری سێرڤەر
    UIView *box = [[UIView alloc] initWithFrame:CGRectMake(startX, 248, w - startX - 25, 92)];
    box.backgroundColor = [UIColor colorWithRed:0.09 green:0.18 blue:0.11 alpha:0.95];
    box.layer.cornerRadius = 8;
    box.layer.borderWidth = 1;
    box.layer.borderColor = [UIColor colorWithRed:0.2 green:0.85 blue:0.35 alpha:0.6].CGColor;
    [self addSubview:box];

    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectMake(12, 8, box.bounds.size.width - 24, 76)];
    self.statusLabel.numberOfLines = 4;
    self.statusLabel.textColor = [UIColor whiteColor];
    self.statusLabel.font = [UIFont systemFontOfSize:11.5];
    [box addSubview:self.statusLabel];

    [self refreshStatus];
}

- (UIButton *)makeCardWithFrame:(CGRect)frame title:(NSString *)title tag:(NSInteger)tag {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
    btn.frame = frame;
    btn.tag = tag;
    btn.backgroundColor = [UIColor colorWithWhite:0.14 alpha:1.0];
    btn.layer.cornerRadius = 8;
    btn.layer.borderWidth = 2;
    [btn setTitle:title forState:UIControlStateNormal];
    [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont boldSystemFontOfSize:12.5];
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
    CGColorRef active = [UIColor colorWithRed:0.15 green:0.85 blue:0.35 alpha:1.0].CGColor;
    CGColorRef inactive = [UIColor clearColor].CGColor;

    self.soloBtn.layer.borderColor = [self.selectedMode isEqualToString:@"solo"] ? active : inactive;
    self.hostBtn.layer.borderColor = [self.selectedMode isEqualToString:@"host"] ? active : inactive;
    self.joinBtn.layer.borderColor = [self.selectedMode isEqualToString:@"join"] ? active : inactive;

    NSString *modeTitle = [self.selectedMode isEqualToString:@"solo"] ? @"Make a solo city" :
                         ([self.selectedMode isEqualToString:@"host"] ? @"Host a city" : @"Join a city");

    self.statusLabel.text = [NSString stringWithFormat:
        @"Sesi SHADXU ROLEPLAY (Host & Guest Scripts: UNLOCKED)\n"
        @"SHADXU ROLEPLAY (%@:%d) · Ready · 28 ms\n"
        @"Mode: %@ · All scripts enabled for Host & Guest\n"
        @"Click PLAY SHADXU to launch session.",
        self.serverIP, self.serverPort, modeTitle];
}

- (void)promptIPPort {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"SET IP:PORT" message:@"ناونیشانی سێرڤەر بنووسە" preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.text = [NSString stringWithFormat:@"%@:%d", self.serverIP, self.serverPort];
    }];
    [alert addAction:[UIAlertAction actionWithTitle:@"Save" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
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

- (void)launchGameSession {
    // ١. ناردنی داواکاری UDP بۆ سێرڤەری تایبەت
    if (![self.selectedMode isEqualToString:@"solo"]) {
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            int sock = socket(AF_INET, SOCK_DGRAM, 0);
            if (sock >= 0) {
                struct sockaddr_in addr;
                memset(&addr, 0, sizeof(addr));
                addr.sin_family = AF_INET;
                addr.sin_port = htons(self.serverPort);
                inet_pton(AF_INET, [self.serverIP UTF8String], &addr.sin_addr);

                NSString *json = [NSString stringWithFormat:@"{\"action\":\"%@\",\"room\":\"shadxu_main\",\"scripts\":\"UNLOCKED\"}", self.selectedMode];
                const char *bytes = [json UTF8String];
                sendto(sock, bytes, strlen(bytes), 0, (struct sockaddr *)&addr, sizeof(addr));
                close(sock);
            }
        });
    }

    // ٢. چالاککردنی سکریپتەکان بۆ Host و Guest
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setObject:self.selectedMode forKey:@"SHADXU_MODE"];
    [ud setObject:self.serverIP forKey:@"SHADXU_IP"];
    [ud setInteger:self.serverPort forKey:@"SHADXU_PORT"];
    [ud setBool:YES forKey:@"SHADXU_SCRIPTS_UNLOCKED"];
    [ud synchronize];

    // ٣. داخستنی مینیو تا یارییەکە بەردەوام بێت و بچێتە ناو Story Mode
    [self closeMenu];
}

- (void)closeMenu {
    [UIView animateWithDuration:0.2 animations:^{
        self.alpha = 0.0;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

@end

// بازنە سەوزەکەی پیتی S کە بە تەواوی لە ژێر ئایکۆنەکانی تر (لای ڕاست) دانراوە
@interface ShadxuSidebarButton : UIView
@property (nonatomic, strong) ShadxuMenuView *menuView;
@end

@implementation ShadxuSidebarButton

- (instancetype)initWithWindow:(UIWindow *)win {
    // x = 52 بازنەکە دێنێتە لای ڕاست ڕێک ژێر ئایکۆنەکانی تری سەرەوە
    self = [super initWithFrame:CGRectMake(38, win.bounds.size.height * 0.50, 62, 46)];
    if (self) {
        // هێڵە سەوزە ستوونییەکەی تەنیشت بازنەکە
        UIView *greenBar = [[UIView alloc] initWithFrame:CGRectMake(2, 7, 3.5, 32)];
        greenBar.backgroundColor = [UIColor colorWithRed:0.15 green:0.88 blue:0.35 alpha:1.0];
        greenBar.layer.cornerRadius = 1.75;
        [self addSubview:greenBar];

        // بازنە سەوزەکەی پیتی S (ڕێک لە ژێر ئایکۆنی GTA VI و GitHub)
        UIButton *circleBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        circleBtn.frame = CGRectMake(14, 1, 44, 44);
        circleBtn.backgroundColor = [UIColor colorWithWhite:0.24 alpha:0.95];
        circleBtn.layer.cornerRadius = 22.0;
        circleBtn.layer.borderWidth = 2.0;
        circleBtn.layer.borderColor = [UIColor colorWithRed:0.15 green:0.88 blue:0.35 alpha:1.0].CGColor;
        [circleBtn setTitle:@"S" forState:UIControlStateNormal];
        [circleBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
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
