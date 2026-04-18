APP_NAME := Finder Terminal
APP_EXECUTABLE := FinderTerminalHost
APP_BUNDLE_NAME := $(APP_NAME).app
APP_BUNDLE_ID := com.example.finderterminal

EXTENSION_NAME := FinderTerminalExtension
EXTENSION_BUNDLE_NAME := $(EXTENSION_NAME).appex
EXTENSION_BUNDLE_ID := $(APP_BUNDLE_ID).extension

BUILD_ROOT := build
DIST_DIR := $(BUILD_ROOT)/dist
APP_BUNDLE := $(DIST_DIR)/$(APP_BUNDLE_NAME)
EXTENSION_BUNDLE := $(APP_BUNDLE)/Contents/PlugIns/$(EXTENSION_BUNDLE_NAME)

INSTALL_DIR ?= /Applications
INSTALLED_APP_BUNDLE := $(INSTALL_DIR)/$(APP_BUNDLE_NAME)
UNINSTALL_SCRIPT := BuildSupport/uninstall.sh

.PHONY: all build install uninstall clean

all: build

build:
	swift build -c release --product $(APP_EXECUTABLE)
	swift build -c release --product $(EXTENSION_NAME)
	BIN_DIR="$$(swift build -c release --show-bin-path)"; \
	rm -rf "$(APP_BUNDLE)"; \
	mkdir -p "$(APP_BUNDLE)/Contents/MacOS" "$(APP_BUNDLE)/Contents/PlugIns" "$(EXTENSION_BUNDLE)/Contents/MacOS"; \
	cp "App/Info.plist" "$(APP_BUNDLE)/Contents/Info.plist"; \
	cp "$$BIN_DIR/$(APP_EXECUTABLE)" "$(APP_BUNDLE)/Contents/MacOS/$(APP_EXECUTABLE)"; \
	cp "Extension/Info.plist" "$(EXTENSION_BUNDLE)/Contents/Info.plist"; \
	cp "$$BIN_DIR/$(EXTENSION_NAME)" "$(EXTENSION_BUNDLE)/Contents/MacOS/$(EXTENSION_NAME)"; \
	chmod 755 "$(APP_BUNDLE)/Contents/MacOS/$(APP_EXECUTABLE)" "$(EXTENSION_BUNDLE)/Contents/MacOS/$(EXTENSION_NAME)"; \
	xcrun swift-stdlib-tool --copy --platform macosx --destination "$(APP_BUNDLE)/Contents/Frameworks" --scan-executable "$(APP_BUNDLE)/Contents/MacOS/$(APP_EXECUTABLE)" --scan-executable "$(EXTENSION_BUNDLE)/Contents/MacOS/$(EXTENSION_NAME)" >/dev/null; \
	codesign --force --sign - --timestamp=none --entitlements "Extension/FinderTerminalExtension.entitlements" "$(EXTENSION_BUNDLE)"; \
	codesign --force --sign - --timestamp=none "$(APP_BUNDLE)"

install: build
	mkdir -p "$(INSTALL_DIR)"
	rm -rf "$(INSTALLED_APP_BUNDLE)"
	ditto "$(APP_BUNDLE)" "$(INSTALLED_APP_BUNDLE)"
	pluginkit -a "$(INSTALLED_APP_BUNDLE)/Contents/PlugIns/$(EXTENSION_BUNDLE_NAME)"
	pluginkit -e use -i "$(EXTENSION_BUNDLE_ID)"
	killall Finder || true

uninstall:
	bash "$(UNINSTALL_SCRIPT)" "$(INSTALLED_APP_BUNDLE)"

clean:
	rm -rf .build "$(BUILD_ROOT)"
