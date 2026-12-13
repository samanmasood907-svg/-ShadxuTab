#import <UIKit/UIKit.h>
#import <Network/Network.h>

@interface ShadxuEngine : NSObject
@property (nonatomic, strong) nw_connection_t udpConnection;
@property (nonatomic, assign) BOOL isHost;
@property (nonatomic, assign) BOOL scriptsUnlockedForAll;
+ (instancetype)shared;
- (void)connectToUDPServer:(NSString *)host port:(uint16_t)port asHost:(BOOL)hostMode;
- (void)sendScriptPacket:(NSString *)scriptAction;
@end

@implementation ShadxuEngine

+ (instancetype)shared {
    static ShadxuEngine *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[ShadxuEngine alloc] init];
        instance.scriptsUnlockedForAll = YES;
    });
    return instance;
}

- (void)connectToUDPServer:(NSString *)host port:(uint16_t)port asHost:(BOOL)hostMode {
    self.isHost = hostMode;
    NSString *portStr = [NSString stringWithFormat:@"%d", port];
    nw_endpoint_t endpoint = nw_endpoint_create_host(host.UTF8String, portStr.UTF8String);
    nw_parameters_t parameters = nw_parameters_create_secure_udp(NW_PARAMETERS_DISABLE_PROTOCOL, NW_PARAMETERS_DEFAULT_CONFIGURATION);
    
    self.udpConnection = nw_connection_create(endpoint, parameters);
    nw_connection_set_queue(self.udpConnection, dispatch_get_main_queue());
    
    nw_connection_set_state_changed_handler(self.udpConnection, ^(nw_connection_state_t state, nw_error_t error) {
        if (state == nw_connection_state_ready) {
            NSString *joinMsg = [NSString stringWithFormat:@"{\"type\":\"JOIN\",\"role\":\"%@\",\"scripts\":\"UNLOCKED\"}", hostMode ? @"HOST" : @"GUEST"];
            NSData *data = [joinMsg dataUsingEncoding:NSUTF8StringEncoding];
            nw_connection_send(self.udpConnection, dispatch_data_create(data.bytes, data.length, dispatch_get_main_queue(), DISPATCH_DATA_DESTRUCTOR_DEFAULT), NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true, ^(nw_error_t sendError) {});
            [self receiveLoop];
        }
    });
    nw_connection_start(self.udpConnection);
}

- (void)sendScriptPacket:(NSString *)scriptAction {
    if (!self.udpConnection) return;
    NSString *msg = [NSString stringWithFormat:@"{\"type\":\"SCRIPT_EXEC\",\"role\":\"%@\",\"action\":\"%@\"}", self.isHost ? @"HOST" : @"GUEST", scriptAction];
    NSData *data = [msg dataUsingEncoding:NSUTF8StringEncoding];
    nw_connection_send(self.udpConnection, dispatch_data_create(data.bytes, data.length, dispatch_get_main_queue(), DISPATCH_DATA_DESTRUCTOR_DEFAULT), NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true, ^(nw_error_t error) {});
}

- (void)receiveLoop {
    nw_connection_receive_message(self.udpConnection, ^(dispatch_data_t content, nw_content_context_t context, bool is_complete, nw_error_t error) {
        if (content) {
            [[NSNotificationCenter defaultCenter] postNotificationName:@"ShadxuScriptSyncNotification" object:nil];
        }
        if (!error) {
            [self receiveLoop];
        }
    });
}

@end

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

    UIAlertController *menu = [UIAlertController alertControllerWithTitle:@"SHADXU UDP SERVER"
                                                                  message:@"بەشی تایبەتی SHADXU (سکریپت بۆ Host و Guest کراوەیە)"
                                                           preferredStyle:UIAlertControllerStyleAlert];

    [menu addTextFieldWithConfigurationHandler:^(UITextField *textField) {
        textField.placeholder = @"IP:PORT (بۆ نموونە: 147.185.221.20:7788)";
    }];

    [menu addAction:[UIAlertAction actionWithTitle:@"Host a Room (خاوەن ڕووم + سکریپت)" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        NSArray *parts = [menu.textFields.firstObject.text componentsSeparatedByString:@":"];
        if (parts.count == 2) {
            [[ShadxuEngine shared] connectToUDPServer:parts[0] port:[parts[1] intValue] asHost:YES];
        }
    }]];

    [menu addAction:[UIAlertAction actionWithTitle:@"Join a Room (میوان + سکریپت)" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        NSArray *parts = [menu.textFields.firstObject.text componentsSeparatedByString:@":"];
        if (parts.count == 2) {
            [[ShadxuEngine shared] connectToUDPServer:parts[0] port:[parts[1] intValue] asHost:NO];
        }
    }]];

    [menu addAction:[UIAlertAction actionWithTitle:@"داخستن" style:UIAlertActionStyleCancel handler:nil]];
    [window.rootViewController presentViewController:menu animated:YES completion:nil];
}

@end
