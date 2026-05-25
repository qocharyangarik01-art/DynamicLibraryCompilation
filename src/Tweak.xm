#import <UIKit/UIKit.h>
#import <objc/runtime.h>

// ============================================================
// 测试插件：WeChatPlus v1.0
// 功能：微信启动时弹窗提示，验证 dylib 加载成功
// 作者：jun20262026
// ============================================================

// Hook MMAppDelegate 的 application:didFinishLaunchingWithOptions:
%hook MMAppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    BOOL ret = %orig;
    
    // 延迟 1.5 秒弹窗，确保 UI 已就绪
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"✅ WeChatPlus 已加载"
                                                                     message:@"版本：v1.0.0\n作者：jun20262026\n测试插件工作正常！\n\n如看到此弹窗，说明 dylib 注入成功 ✅"
                                                              preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction *okAction = [UIAlertAction actionWithTitle:@"确定 👍"
                                                         style:UIAlertActionStyleDefault
                                                       handler:nil];
        [alert addAction:okAction];
        
        // 获取当前顶层 VC
        UIWindow *window = [UIApplication sharedApplication].delegate.window;
        UIViewController *rootVC = window.rootViewController;
        
        // 如果 rootVC 是 UITabBarController 或 UINavigationController，取到顶层
        UIViewController *topVC = rootVC;
        if ([rootVC isKindOfClass:[UINavigationController class]]) {
            topVC = [(UINavigationController *)rootVC topViewController];
        } else if ([rootVC isKindOfClass:[UITabBarController class]]) {
            topVC = [(UITabBarController *)rootVC selectedViewController];
            if ([topVC isKindOfClass:[UINavigationController class]]) {
                topVC = [(UINavigationController *)topVC topViewController];
            }
        }
        
        if (topVC && topVC.presentedViewController == nil) {
            [topVC presentViewController:alert animated:YES completion:nil];
        } else if (topVC.presentedViewController) {
            [topVC.presentedViewController presentViewController:alert animated:YES completion:nil];
        }
    });
    
    return ret;
}

%end

// ============================================================
// 日志输出，方便调试（Console.app 里过滤 WeChatPlus）
// ============================================================
%ctor {
    NSLog(@"[WeChatPlus] ✅ Tweak loaded! Version 1.0.0 by jun20262026");
    NSLog(@"[WeChatPlus] Test mode: simple alert on launch");
}
