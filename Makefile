APP = build/Tuck.app

.PHONY: app test
app:
	mkdir -p $(APP)/Contents/MacOS
	blood build -o $(APP)/Contents/MacOS/Tuck
	cp Info.plist $(APP)/Contents/
	codesign --force --sign - $(APP)

test:
	blood test
	mkdir -p build
	xcrun clang -fobjc-arc -framework AppKit -framework Foundation bar_test.m -o build/bar_test
	./build/bar_test
