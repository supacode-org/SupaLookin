TARGET := iphone:clang:16.5:15.0
ARCHS = arm64 arm64e
THEOS_PACKAGE_SCHEME = rootless
INSTALL_TARGET_PROCESSES = Preferences SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = SupaLookinLoader

SupaLookinLoader_FILES = Tweak.xm
SupaLookinLoader_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/tweak.mk
SUBPROJECTS += Settings
include $(THEOS_MAKE_PATH)/aggregate.mk

internal-stage::
	$(ECHO_NOTHING)mkdir -p "$(THEOS_STAGING_DIR)/Library/Frameworks"$(ECHO_END)
	$(ECHO_NOTHING)cp -R "$(SPLKSERVER_FRAMEWORK)" "$(THEOS_STAGING_DIR)/Library/Frameworks/"$(ECHO_END)
	$(ECHO_NOTHING)codesign -f -s - "$(THEOS_STAGING_DIR)/Library/Frameworks/SPLKServer.framework"$(ECHO_END)
