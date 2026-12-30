APP := build/Snap.app

override SIGN := $(HOME)/code/steward/jobs/ios-build/run
override SIGN_TEAM := 2YE6RDKXDW
override SIGN_REQUIREMENT := identifier "com.kevin.snap" and anchor apple generic and certificate leaf[subject.OU] = "$(SIGN_TEAM)" and certificate leaf[subject.CN] = "Apple Development: Kevin Arifin (9D2HDH9PJG)"

.PHONY: build install run clean icon

build:
	mkdir -p $(APP)/Contents/MacOS
	swiftc -O -target arm64-apple-macos13 -o build/Snap-arm64 Sources/*.swift
	swiftc -O -target x86_64-apple-macos13 -o build/Snap-x86_64 Sources/*.swift
	lipo -create build/Snap-arm64 build/Snap-x86_64 -output $(APP)/Contents/MacOS/Snap
	cp Info.plist $(APP)/Contents/Info.plist
	mkdir -p $(APP)/Contents/Resources
	cp Assets/AppIcon.icns $(APP)/Contents/Resources/
	"$(SIGN)" sign-code --runtime "$(APP)"
	codesign --verify --strict -R='$(SIGN_REQUIREMENT)' $(APP)

install:
	/bin/bash Scripts/install.sh "$(APP)" '$(SIGN_REQUIREMENT)'

run: build
	$(MAKE) install
	open /Applications/Snap.app

clean:
	rm -rf build

# Regenerate Assets/icon.png and Assets/AppIcon.icns from Scripts/make-icon.swift
icon:
	mkdir -p build/AppIcon.iconset
	swift Scripts/make-icon.swift Assets/icon.png 1024
	for sz in 16 32 128 256 512; do \
	  swift Scripts/make-icon.swift build/AppIcon.iconset/icon_$${sz}x$${sz}.png $$sz; \
	  swift Scripts/make-icon.swift build/AppIcon.iconset/icon_$${sz}x$${sz}@2x.png $$((sz * 2)); \
	done
	iconutil -c icns build/AppIcon.iconset -o Assets/AppIcon.icns
