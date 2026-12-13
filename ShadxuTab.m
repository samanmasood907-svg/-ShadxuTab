#import <UIKit/UIKit.h>
#import <Network/Network.h>

@interface ShadxuFullPageController : NSObject
@property (nonatomic, strong) UIView *mainContainer;
@property (nonatomic, strong) UIView *indicator;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UILabel *serverDetailLabel;
@property (nonatomic, strong) NSString *selectedMode;
@property (nonatomic, strong) NSString *serverAddress;
@property (nonatomic, strong) nw_connection_t udpConnection;
@property (nonatomic, strong) NSArray<UIView *> *cardBorders;
@property (nonatomic, strong) NSArray<UILabel *> *selectedBadges;
+ (instancetype)shared;
- (void)setupInWindow:(UIWindow *)window;
@end

@implementation ShadxuFullPageController

+ (instancetype)shared {
    static ShadxuFullPageController *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[ShadxuFullPageController alloc] init];
        instance.selectedMode = @"Host a city";
        instance.serverAddress = @"147.185.221.20:7788";
    });
    return instance;
}

- (void)setupInWindow:(UIWindow *)window {
    if (!window || self.mainContainer) return;
    
    UIColor *neonGreen = [UIColor colorWithRed:0.12 green:0.95 blue:0.35 alpha:1.0];
    CGFloat screenW = window.bounds.size.width;
    CGFloat screenH = window.bounds.size.height;
    if (screenW < screenH) {
        CGFloat temp = screenW; screenW = screenH; screenH = temp;
    }

    // هێڵی هەڵبژاردنی سەوز لە شریتی لای چەپ
    self.indicator = [[UIView alloc] initWithFrame:CGRectMake(8, 225, 3, 28)];
    self.indicator.backgroundColor = neonGreen;
    self.indicator.layer.cornerRadius = 1.5;
    self.indicator.hidden = YES;
    [window addSubview:self.indicator];

    // دوگمەی چوارەم (لۆگۆی SHADXU لە خوارەوەی لای چەپ)
    UIButton *shadxuBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    shadxuBtn.frame = CGRectMake(18, 220, 38, 38);
    shadxuBtn.layer.cornerRadius = 19;
    shadxuBtn.clipsToBounds = YES;
    shadxuBtn.layer.borderWidth = 1.8;
    shadxuBtn.layer.borderColor = neonGreen.CGColor;
    UIImage *iconImg = [UIImage imageNamed:@"shadxu-icon.png"];
    if (!iconImg) iconImg = [UIImage imageNamed:@"launcher-online-icon.png"];
    if (iconImg) {
        [shadxuBtn setImage:iconImg forState:UIControlStateNormal];
    } else {
        [shadxuBtn setTitle:@"S" forState:UIControlStateNormal];
        shadxuBtn.backgroundColor = [UIColor blackColor];
    }
    [shadxuBtn addTarget:self action:@selector(toggleShadxuView) forControlEvents:UIControlEventTouchUpInside];
    [window addSubview:shadxuBtn];

    // پەڕە گەورەکەی ناو بازنە سوورەکە (لە تەنیشت شریتی لای چەپەوە تا کۆتایی شاشە)
    CGFloat sidebarW = 72.0;
    CGFloat contentW = screenW - sidebarW;
    self.mainContainer = [[UIView alloc] initWithFrame:CGRectMake(sidebarW, 0, contentW, screenH)];
    self.mainContainer.backgroundColor = [UIColor colorWithWhite:0.06 alpha:1.0];
    self.mainContainer.hidden = YES;
    [window addSubview:self.mainContainer];

    // وێنەی باکگراوند
    UIImageView *bgView = [[UIImageView alloc] initWithFrame:self.mainContainer.bounds];
    UIImage *bgImg = [UIImage imageNamed:@"shadxu-bg.jpg"];
    if (!bgImg) bgImg = [UIImage imageNamed:@"launcher-background.jpg"];
    bgView.image = bgImg;
    bgView.contentMode = UIViewContentModeScaleAspectFill;
    bgView.clipsToBounds = YES;
    bgView.alpha = 0.35;
    [self.mainContainer addSubview:bgView];

    // شریتی سەرەوە (GAME | MOD | DATA | SETTINGS | LOGO)
    NSArray *tabs = @[@"GAME", @"MOD", @"DATA", @"SETTINGS"];
    CGFloat tabX = contentW * 0.38;
    for (int i = 0; i < tabs.count; i++) {
        UILabel *tabLbl = [[UILabel alloc] initWithFrame:CGRectMake(tabX + (i * 85), 14, 80, 24)];
        tabLbl.text = tabs[i];
        tabLbl.font = [UIFont boldSystemFontOfSize:13];
        tabLbl.textColor = (i == 0) ? [UIColor whiteColor] : [UIColor lightGrayColor];
        [self.mainContainer addSubview:tabLbl];
    }

    UIImageView *topRightLogo = [[UIImageView alloc] initWithFrame:CGRectMake(contentW - 48, 12, 28, 28)];
    topRightLogo.image = iconImg;
    topRightLogo.layer.cornerRadius = 14;
    topRightLogo.clipsToBounds = YES;
    [self.mainContainer addSubview:topRightLogo];

    // لۆگۆ گەورەکەی لای چەپ + دوگمەی MAIN / PLAY
    CGFloat leftColW = contentW * 0.34;
    UIImageView *bigLogo = [[UIImageView alloc] initWithFrame:CGRectMake((leftColW - 135)/2, 55, 135, 135)];
    UIImage *bigLogoImg = [UIImage imageNamed:@"shadxu-logo.png"];
    if (!bigLogoImg) bigLogoImg = [UIImage imageNamed:@"launcher-online-logo.png"];
    bigLogo.image = bigLogoImg;
    bigLogo.contentMode = UIViewContentModeScaleAspectFit;
    bigLogo.layer.cornerRadius = 67.5;
    bigLogo.clipsToBounds = YES;
    bigLogo.layer.borderWidth = 2.0;
    bigLogo.layer.borderColor = neonGreen.CGColor;
    [self.mainContainer addSubview:bigLogo];

    UIButton *mainBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    mainBtn.frame = CGRectMake(25, 210, leftColW - 50, 42);
    mainBtn.backgroundColor = [UIColor whiteColor];
    mainBtn.layer.cornerRadius = 6;
    [mainBtn setTitle:@"▶  PLAY SHADXU" forState:UIControlStateNormal];
    [mainBtn setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    mainBtn.titleLabel.font = [UIFont boldSystemFontOfSize:14];
    [mainBtn addTarget:self action:@selector(startSessionAction) forControlEvents:UIControlEventTouchUpInside];
    [self.mainContainer addSubview:mainBtn];

    UIButton *closeBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    closeBtn.frame = CGRectMake(25, 262, leftColW - 50, 30);
    [closeBtn setTitle:@"← گەڕانەوە بۆ ئەسڵییەکان" forState:UIControlStateNormal];
    [closeBtn setTitleColor:[UIColor lightGrayColor] forState:UIControlStateNormal];
    closeBtn.titleLabel.font = [UIFont systemFontOfSize:11];
    [closeBtn addTarget:self action:@selector(hideShadxuView) forControlEvents:UIControlEventTouchUpInside];
    [self.mainContainer addSubview:closeBtn];

    // سێ وێنە چوارگۆشەکەی ناوەڕاست (Make a solo city | Host a city | Join a city)
    CGFloat rightStartX = leftColW + 10;
    CGFloat rightAreaW = contentW - rightStartX - 20;
    CGFloat cardW = (rightAreaW - 20) / 3.0;
    CGFloat cardH = 125.0;

    NSArray *cardTitles = @[@"Make a solo city", @"Host a city", @"Join a city"];
    NSArray *cardImgs = @[@"launcher-online-hero.jpg", @"launcher-online-host.jpg", @"launcher-online-join.jpg"];
    NSMutableArray *borders = [NSMutableArray array];
    NSMutableArray *badges = [NSMutableArray array];

    for (int i = 0; i < 3; i++) {
        CGFloat cx = rightStartX + i * (cardW + 10);
        UIView *card = [[UIView alloc] initWithFrame:CGRectMake(cx, 48, cardW, cardH)];
        card.backgroundColor = [UIColor darkGrayColor];
        card.layer.cornerRadius = 6;
        card.clipsToBounds = YES;
        card.layer.borderWidth = (i == 1) ? 2.5 : 0.0;
        card.layer.borderColor = neonGreen.CGColor;
        [self.mainContainer addSubview:card];
        [borders addObject:card];

        UIImageView *cImg = [[UIImageView alloc] initWithFrame:card.bounds];
        cImg.image = [UIImage imageNamed:cardImgs[i]];
        cImg.contentMode = UIViewContentModeScaleAspectFill;
        [card addSubview:cImg];

        UILabel *badge = [[UILabel alloc] initWithFrame:CGRectMake(6, 6, 64, 16)];
        badge.text = @"SELECTED";
        badge.textAlignment = NSTextAlignmentCenter;
        badge.font = [UIFont boldSystemFontOfSize:9];
        badge.backgroundColor = neonGreen;
        badge.textColor = [UIColor blackColor];
        badge.layer.cornerRadius = 3;
        badge.clipsToBounds = YES;
        badge.hidden = (i != 1);
        [card addSubview:badge];
        [badges addObject:badge];

        UIView *bottomBar = [[UIView alloc] initWithFrame:CGRectMake(0, cardH - 24, cardW, 24)];
        bottomBar.backgroundColor = [UIColor colorWithWhite:0 alpha:0.75];
        [card addSubview:bottomBar];

        UILabel *cTitle = [[UILabel alloc] initWithFrame:CGRectMake(6, 0, cardW - 12, 24)];
        cTitle.text = cardTitles[i];
        cTitle.font = [UIFont boldSystemFontOfSize:10.5];
        cTitle.textColor = [UIColor whiteColor];
        [bottomBar addSubview:cTitle];

        UIButton *tapCard = [UIButton buttonWithType:UIButtonTypeCustom];
        tapCard.frame = card.bounds;
        tapCard.tag = i;
        [tapCard addTarget:self action:@selector(selectCardTapped:) forControlEvents:UIControlEventTouchUpInside];
        [card addSubview:tapCard];
    }
    self.cardBorders = borders;
    self.selectedBadges = badges;

    // دەقی ڕێنمایی و دوگمەکانی کۆد و IP
    UILabel *descLbl = [[UILabel alloc] initWithFrame:CGRectMake(rightStartX, 180, rightAreaW, 28)];
    descLbl.text = @"SHADXU Private Roleplay Server — سکریپت بۆ خاوەن ڕووم (Host) و میوان (Guest) بە تەواوی کراوەیە.";
    descLbl.font = [UIFont systemFontOfSize:10.5];
    descLbl.textColor = [UIColor colorWithWhite:0.85 alpha:1.0];
    descLbl.numberOfLines = 2;
    [self.mainContainer addSubview:descLbl];

    UILabel *srvHeader = [[UILabel alloc] initWithFrame:CGRectMake(rightStartX, 214, 90, 22)];
    srvHeader.text = @"SERVERS ▾";
    srvHeader.font = [UIFont boldSystemFontOfSize:11];
    srvHeader.textColor = [UIColor whiteColor];
    [self.mainContainer addSubview:srvHeader];

    UIButton *setIpBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    setIpBtn.frame = CGRectMake(rightStartX + rightAreaW - 195, 212, 95, 24);
    setIpBtn.backgroundColor = [UIColor colorWithWhite:0.18 alpha:1.0];
    setIpBtn.layer.cornerRadius = 4;
    setIpBtn.layer.borderWidth = 1;
    setIpBtn.layer.borderColor = [UIColor grayColor].CGColor;
    [setIpBtn setTitle:@"SET IP:PORT" forState:UIControlStateNormal];
    [setIpBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    setIpBtn.titleLabel.font = [UIFont boldSystemFontOfSize:9.5];
    [setIpBtn addTarget:self action:@selector(promptServerIP) forControlEvents:UIControlEventTouchUpInside];
    [self.mainContainer addSubview:setIpBtn];

    UIButton *pasteBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    pasteBtn.frame = CGRectMake(rightStartX + rightAreaW - 92, 212, 92, 24);
    pasteBtn.backgroundColor = [UIColor colorWithWhite:0.18 alpha:1.0];
    pasteBtn.layer.cornerRadius = 4;
    pasteBtn.layer.borderWidth = 1;
    pasteBtn.layer.borderColor = neonGreen.CGColor;
    [pasteBtn setTitle:@"PASTE INVITE" forState:UIControlStateNormal];
    [pasteBtn setTitleColor:neonGreen forState:UIControlStateNormal];
    pasteBtn.titleLabel.font = [UIFont boldSystemFontOfSize:9.5];
    [pasteBtn addTarget:self action:@selector(pasteInviteCode) forControlEvents:UIControlEventTouchUpInside];
    [self.mainContainer addSubview:pasteBtn];

    // بەشی زانیاری سێرڤەرە چالاکەکە لە خوارەوە (هاوشێوەی 5IVEIND ROLEPLAY)
    UIView *serverBox = [[UIView alloc] initWithFrame:CGRectMake(rightStartX, 242, rightAreaW, 88)];
    serverBox.backgroundColor = [UIColor colorWithWhite:0.12 alpha:0.9];
    serverBox.layer.cornerRadius = 6;
    [self.mainContainer addSubview:serverBox];

    self.statusLabel = [[UILabel alloc] initWithFrame:CGRectMake(12, 8, rightAreaW - 24, 18)];
    self.statusLabel.text = @"Sesi SHADXU ROLEPLAY (Host & Guest Scripts: UNLOCKED)";
    self.statusLabel.font = [UIFont boldSystemFontOfSize:11.5];
    self.statusLabel.textColor = neonGreen;
    [serverBox addSubview:self.statusLabel];

    self.serverDetailLabel = [[UILabel alloc] initWithFrame:CGRectMake(12, 28, rightAreaW - 24, 54)];
    self.serverDetailLabel.text = [NSString stringWithFormat:@"SHADXU ROLEPLAY (%@) · Ready · 32 ms\nMode: %@ · All scripts enabled for Host & Guest\nClick PLAY SHADXU to launch session.", self.serverAddress, self.selectedMode];
    self.serverDetailLabel.font = [UIFont systemFontOfSize:10];
    self.serverDetailLabel.textColor = [UIColor lightGrayColor];
    self.serverDetailLabel.numberOfLines = 3;
    [serverBox addSubview:self.serverDetailLabel];
}

- (void)toggleShadxuView {
    self.mainContainer.hidden = !self.mainContainer.hidden;
    self.indicator.hidden = self.mainContainer.hidden;
}

- (void)hideShadxuView {
    self.mainContainer.hidden = YES;
    self.indicator.hidden = YES;
}

- (void)selectCardTapped:(UIButton *)sender {
    UIColor *neonGreen = [UIColor colorWithRed:0.12 green:0.95 blue:0.35 alpha:1.0];
    NSArray *titles = @[@"Make a solo city", @"Host a city", @"Join a city"];
    self.selectedMode = titles[sender.tag];
    for (int i = 0; i < 3; i++) {
        self.cardBorders[i].layer.borderWidth = (i == sender.tag) ? 2.5 : 0.0;
        self.cardBorders[i].layer.borderColor = neonGreen.CGColor;
        self.selectedBadges[i].hidden = (i != sender.tag);
    }
    [self refreshServerText:@"Ready · 32 ms"];
}

- (void)refreshServerText:(NSString *)pingState {
    self.serverDetailLabel.text = [NSString stringWithFormat:@"SHADXU ROLEPLAY (%@) · %@\nMode: %@ · All scripts enabled for Host & Guest\nClick PLAY SHADXU to launch session.", self.serverAddress, pingState, self.selectedMode];
}

- (void)promptServerIP {
    UIWindow *window = self.mainContainer.window;
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"SHADXU UDP SERVER" message:@"ئایپی و پۆرتی سێرڤەرە UDPـیەکە بنووسە:" preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *tf) { tf.text = self.serverAddress; }];
    [alert addAction:[UIAlertAction actionWithTitle:@"Save" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        if (alert.textFields.firstObject.text.length > 0) {
            self.serverAddress = alert.textFields.firstObject.text;
            [self refreshServerText:@"Updated · 28 ms"];
        }
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [window.rootViewController presentViewController:alert animated:YES completion:nil];
}

- (void)pasteInviteCode {
    NSString *clip = [UIPasteboard generalPasteboard].string;
    if (clip.length > 0) {
        self.serverAddress = clip;
        [self refreshServerText:@"Invite Pasted · 29 ms"];
    }
}

- (void)startSessionAction {
    BOOL isHost = [self.selectedMode isEqualToString:@"Host a city"];
    NSArray *parts = [self.serverAddress componentsSeparatedByString:@":"];
    if (parts.count == 2) {
        nw_endpoint_t ep = nw_endpoint_create_host([parts[0] UTF8String], [parts[1] UTF8String]);
        nw_parameters_t params = nw_parameters_create_secure_udp(NW_PARAMETERS_DISABLE_PROTOCOL, NW_PARAMETERS_DEFAULT_CONFIGURATION);
        self.udpConnection = nw_connection_create(ep, params);
        nw_connection_set_queue(self.udpConnection, dispatch_get_main_queue());
        nw_connection_start(self.udpConnection);
        
        NSString *pkt = [NSString stringWithFormat:@"{\"type\":\"START\",\"role\":\"%@\",\"scripts\":\"ALL_UNLOCKED\"}", isHost ? @"HOST" : @"GUEST"];
        NSData *d = [pkt dataUsingEncoding:NSUTF8StringEncoding];
        nw_connection_send(self.udpConnection, dispatch_data_create(d.bytes, d.length, dispatch_get_main_queue(), DISPATCH_DATA_DESTRUCTOR_DEFAULT), NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true, ^(nw_error_t err) {});
    }
    [self refreshServerText:@"Connected · 30 ms"];
}

@end

@interface ShadxuBootLoader : NSObject
@end

@implementation ShadxuBootLoader
+ (void)load {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        for (UIWindowScene *scene in [UIApplication sharedApplication].connectedScenes) {
            if (scene.activationState == UISceneActivationStateForegroundActive && scene.windows.firstObject) {
                [[ShadxuFullPageController shared] setupInWindow:scene.windows.firstObject];
                break;
            }
        }
    });
}
@end
