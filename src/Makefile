TARGET := iphone:clang:latest:14.0
ARCHS  := arm64

include $(THEOS)/makefiles/common.mk

LIBRARY_NAME = libolliE
libolliE_FILES = $(wildcard *.mm)
libolliE_CFLAGS = -fobjc-arc -std=c++17 -Wno-deprecated-declarations
libolliE_FRAMEWORKS = Foundation UIKit QuartzCore Metal
libolliE_LIBRARIES = substrate

include $(THEOS_MAKE_PATH)/library.mk
