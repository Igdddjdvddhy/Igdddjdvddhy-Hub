#import <UIKit/UIKit.h>
#import <objc/runtime.h>

static const void *kBoiPopupActiveKey  = &kBoiPopupActiveKey;
static const void *kBoiPopupPendingKey = &kBoiPopupPendingKey;

static id gSceneActivationObserver;
static id gApplicationActivationObserver;

static UIWindow *BOIKeyWindow(void) {
    NSSet<UIScene *> *scenes = UIApplication.sharedApplication.connectedScenes;
    for (NSInteger pass = 0; pass < 2; pass++) {
        UISceneActivationState preferredState = pass == 0
            ? UISceneActivationStateForegroundActive
            : UISceneActivationStateForegroundInactive;
        for (UIScene *scene in scenes) {
            if (![scene isKindOfClass:[UIWindowScene class]] ||
                scene.activationState != preferredState) {
                continue;
            }

            UIWindowScene *windowScene = (UIWindowScene *)scene;
            for (UIWindow *window in windowScene.windows) {
                if (window.isKeyWindow && !window.hidden) return window;
            }
            for (UIWindow *window in windowScene.windows) {
                if (!window.hidden && window.alpha > 0.0) return window;
            }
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
    card.layer.cornerCurve = kCACornerCurveContinuous;
    card.layer.borderWidth = 1.0;
    card.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.13].CGColor;
    card.layer.shadowColor = UIColor.blackColor.CGColor;
    card.layer.shadowOpacity = 0.25;
    card.layer.shadowRadius = 18.0;
    card.layer.shadowOffset = CGSizeMake(0, 8);

    UIView *badge = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 0, 0)];
    badge.translatesAutoresizingMaskIntoConstraints = NO;
    badge.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.08];
    badge.layer.cornerRadius = 23.0;
    badge.layer.cornerCurve = kCACornerCurveContinuous;
    badge.layer.borderWidth = 1.0;
    badge.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.12].CGColor;

    UIImageView *symbol = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"sparkles"]];
    symbol.translatesAutoresizingMaskIntoConstraints = NO;
    symbol.tintColor = [UIColor colorWithWhite:1.0 alpha:0.88];
    symbol.contentMode = UIViewContentModeScaleAspectFit;
    symbol.preferredSymbolConfiguration = [UIImageSymbolConfiguration configurationWithPointSize:19
                                                                                         weight:UIImageSymbolWeightMedium];
    [badge addSubview:symbol];

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 0, 0)];
    title.translatesAutoresizingMaskIntoConstraints = NO;
    title.text = @"BOI hi owner";
    title.textColor = UIColor.whiteColor;
    title.font = [[UIFontMetrics metricsForTextStyle:UIFontTextStyleTitle2]
        scaledFontForFont:[UIFont systemFontOfSize:23 weight:UIFontWeightBold]];
    title.adjustsFontForContentSizeCategory = YES;
    title.textAlignment = NSTextAlignmentCenter;
    title.adjustsFontSizeToFitWidth = YES;
    title.minimumScaleFactor = 0.8;

    UILabel *subtitle = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 0, 0)];
    subtitle.translatesAutoresizingMaskIntoConstraints = NO;
    subtitle.text = @"keyless, enjoy";
    subtitle.textColor = [UIColor colorWithWhite:1.0 alpha:0.72];
    subtitle.font = [[UIFontMetrics metricsForTextStyle:UIFontTextStyleSubheadline]
        scaledFontForFont:[UIFont systemFontOfSize:15 weight:UIFontWeightMedium]];
    subtitle.adjustsFontForContentSizeCategory = YES;
    subtitle.textAlignment = NSTextAlignmentCenter;
    subtitle.numberOfLines = 0;

    UIStackView *content = [[UIStackView alloc] initWithArrangedSubviews:@[badge, title, subtitle]];
    content.translatesAutoresizingMaskIntoConstraints = NO;
    content.axis = UILayoutConstraintAxisVertical;
    content.alignment = UIStackViewAlignmentCenter;
    content.spacing = 9.0;

    [card addSubview:content];
    [overlay addSubview:card];
    [window addSubview:overlay];

    NSLayoutConstraint *preferredWidth = [card.widthAnchor constraintEqualToConstant:320.0];
    preferredWidth.priority = UILayoutPriorityDefaultHigh;

    [NSLayoutConstraint activateConstraints:@[
        [card.centerXAnchor constraintEqualToAnchor:overlay.centerXAnchor],
        [card.centerYAnchor constraintEqualToAnchor:overlay.centerYAnchor],
        [card.widthAnchor constraintLessThanOrEqualToAnchor:overlay.widthAnchor constant:-32.0],
        preferredWidth,
        [badge.widthAnchor constraintEqualToConstant:46.0],
        [badge.heightAnchor constraintEqualToConstant:46.0],
        [symbol.centerXAnchor constraintEqualToAnchor:badge.centerXAnchor],
        [symbol.centerYAnchor constraintEqualToAnchor:badge.centerYAnchor],
        [symbol.widthAnchor constraintEqualToConstant:22.0],
        [symbol.heightAnchor constraintEqualToConstant:22.0],
        [title.widthAnchor constraintEqualToAnchor:content.widthAnchor],
        [subtitle.widthAnchor constraintEqualToAnchor:content.widthAnchor],
        [content.topAnchor constraintEqualToAnchor:card.topAnchor constant:24.0],
        [content.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:24.0],
        [content.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-24.0],
        [content.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-24.0]
    ]];

    objc_setAssociatedObject(window, kBoiPopupActiveKey, overlay, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(window, kBoiPopupPendingKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    NSTimeInterval fadeInDuration = UIAccessibilityIsReduceMotionEnabled() ? 0.01 : 0.25;
    NSTimeInterval fadeOutDuration = UIAccessibilityIsReduceMotionEnabled() ? 0.01 : 0.35;
    [UIView animateWithDuration:fadeInDuration animations:^{
        overlay.alpha = 1.0;
    } completion:^(BOOL finished) {
        __weak UIWindow *weakWindow = window;
        __weak UIView *weakOverlay = overlay;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3.0 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            UIView *strongOverlay = weakOverlay;
            UIWindow *strongWindow = weakWindow;
            if (!strongOverlay) return;

            [UIView animateWithDuration:fadeOutDuration animations:^{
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

static void BOIInstallLifecycleObservers(void) {
    NSNotificationCenter *center = NSNotificationCenter.defaultCenter;
    gSceneActivationObserver =
        [center addObserverForName:UISceneDidActivateNotification
                            object:nil
                             queue:NSOperationQueue.mainQueue
                        usingBlock:^(__unused NSNotification *notification) {
        BOIShowPopupIfReady(20);
    }];
    gApplicationActivationObserver =
        [center addObserverForName:UIApplicationDidBecomeActiveNotification
                            object:nil
                             queue:NSOperationQueue.mainQueue
                        usingBlock:^(__unused NSNotification *notification) {
        BOIShowPopupIfReady(20);
    }];
}

__attribute__((constructor))
static void BOIDylibDidLoad(void) {
    BOIInstallLifecycleObservers();
    dispatch_async(dispatch_get_main_queue(), ^{
        BOIShowPopupIfReady(20);
    });
}
