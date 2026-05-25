# ============================================================
# Makefile - WeChatPlus Tweak 编译配置
# ============================================================

ARCHS = arm64
TARGET = iphone:clang:15.0:13.0
PACKAGE_VERSION = 1.0.0
THEOS_PACKAGE_SCHEME = rootless

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = WeChatPlus
WeChatPlus_FILES = Tweak.xm
WeChatPlus_CFLAGS = -fobjc-arc -w -Wno-error
WeChatPlus_LDFLAGS = -lobjc -framework Foundation -framework UIKit
WeChatPlus_INSTALL_PATH = /var/jb/Library/MobileSubstrate/DynamicLibraries

include $(THEOS_MAKE_PATH)/tweak.mk

after-install::
	@echo "✅ WeChatPlus 安装完成，正在重启微信..."
	@killall -9 WeChat 2>/dev/null || true
	@sleep 1
	@echo "🎉 请手动打开微信查看效果"

before-uninstall::
	@echo "🗑️ 正在卸载 WeChatPlus..."
