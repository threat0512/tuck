APP = build/Tuck.app

.PHONY: app
app:
	mkdir -p $(APP)/Contents/MacOS
	blood build -o $(APP)/Contents/MacOS/Tuck
	cp Info.plist $(APP)/Contents/
	codesign --force --sign - $(APP)
