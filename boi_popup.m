#import <UIKit/UIKit.h>
#import <objc/runtime.h>

static const void *kBoiPopupActiveKey  = &kBoiPopupActiveKey;
static const void *kBoiPopupPendingKey = &kBoiPopupPendingKey;

static UIWindow *BOIKeyWindow(void) {
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) continue;
        UIWindowScene *windowScene = (UIWindowScene *)scene;
        if (windowScene.activationState != UISceneActivationStateForegroundActive &&
            windowScene.activationState != UISceneActivationStateForegroundInactive) {
            continue;
        }
        for (UIWindow *window in windowScene.windows) {
            if (window.isKeyWindow) return window;
        }
        if (windowScene.windows.firstObject) {
            return windowScene.windows.firstObject;
        }
    }
    return nil;
}

static void BOIShowPopupIfReady(NSInteger retriesLeft) {
    UIWindow *window = BOIKeyWindow();
    if (!window) {
        if (retriesLeft > 0) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.35 * NSEC_PER_SEC)),
                           dispatch_get_main_queue(), ^{
                BOIShowPopupIfReady(retriesLeft - 1);
            });
        }
        return;
    }

    if (objc_getAssociatedObject(window, kBoiPopupActiveKey) ||
        objc_getAssociatedObject(window, kBoiPopupPendingKey)) {
        return;
    }

    objc_setAssociatedObject(window, kBoiPopupPendingKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    UIView *overlay = [[UIView alloc] initWithFrame:window.bounds];
    overlay.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    overlay.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.48];
    overlay.userInteractionEnabled = NO;
    overlay.alpha = 0.0;

    UIView *card = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 0, 0)];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    card.backgroundColor = [UIColor colorWithRed:0.10 green:0.11 blue:0.15 alpha:1.0];
    card.layer.cornerRadius = 18.0;
    card.layer.borderWidth = 1.0;
    card.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.13].CGColor;
    card.layer.shadowColor = UIColor.blackColor.CGColor;
    card.layer.shadowOpacity = 0.25;
    card.layer.shadowRadius = 18.0;
    card.layer.shadowOffset = CGSizeMake(0, 8);

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 0, 0)];
    title.translatesAutoresizingMaskIntoConstraints = NO;
    title.text = @"BOI hi owner";
    title.textColor = UIColor.whiteColor;
    title.font = [UIFont systemFontOfSize:23 weight:UIFontWeightBold];
    title.textAlignment = NSTextAlignmentCenter;
    title.adjustsFontSizeToFitWidth = YES;
    title.minimumScaleFactor = 0.8;

    UILabel *subtitle = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 0, 0)];
    subtitle.translatesAutoresizingMaskIntoConstraints = NO;
    subtitle.text = @"keyless, enjoy";
    subtitle.textColor = [UIColor colorWithWhite:1.0 alpha:0.72];
    subtitle.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    subtitle.textAlignment = NSTextAlignmentCenter;

    [card addSubview:title];
    [card addSubview:subtitle];
    [overlay addSubview:card];
    [window addSubview:overlay];

    NSLayoutConstraint *preferredWidth = [card.widthAnchor constraintEqualToConstant:300.0];
    preferredWidth.priority = UILayoutPriorityDefaultHigh;

    [NSLayoutConstraint activateConstraints:@[
        [card.centerXAnchor constraintEqualToAnchor:overlay.centerXAnchor],
        [card.centerYAnchor constraintEqualToAnchor:overlay.centerYAnchor],
        [card.widthAnchor constraintLessThanOrEqualToAnchor:overlay.widthAnchor constant:-48.0],
        preferredWidth,
        [card.heightAnchor constraintEqualToConstant:126.0],

        [title.topAnchor constraintEqualToAnchor:card.topAnchor constant:29.0],
        [title.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16.0],
        [title.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16.0],

        [subtitle.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:9.0],
        [subtitle.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:12.0],
        [subtitle.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-12.0]
    ]];

    objc_setAssociatedObject(window, kBoiPopupActiveKey, overlay, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(window, kBoiPopupPendingKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    [UIView animateWithDuration:0.25 animations:^{
        overlay.alpha = 1.0;
    } completion:^(BOOL finished) {
        __weak UIWindow *weakWindow = window;
        __weak UIView *weakOverlay = overlay;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3.0 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            UIView *strongOverlay = weakOverlay;
            UIWindow *strongWindow = weakWindow;
            if (!strongOverlay) return;

            [UIView animateWithDuration:0.35 animations:^{
                strongOverlay.alpha = 0.0;
            } completion:^(BOOL done) {
                [strongOverlay removeFromSuperview];
                if (strongWindow &&
                    objc_getAssociatedObject(strongWindow, kBoiPopupActiveKey) == strongOverlay) {
                    objc_setAssociatedObject(strongWindow, kBoiPopupActiveKey, nil,
                                             OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                }
            }];
        });
    }];
}

__attribute__((constructor))
static void BOIDylibDidLoad(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        BOIShowPopupIfReady(8);
    });
}
