# Doit correspondre à la cible de Package.swift et à CFBundleExecutable dans Info.plist.
APP       := Pivot
BUNDLE    := build/$(APP).app
ICONSET   := build/AppIcon.iconset
INSTALL   := $(HOME)/Applications/$(APP).app
LSREGISTER := /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister

ENTITLEMENTS := Pivot.entitlements
ARCHS     := --arch arm64 --arch x86_64

# Mac App Store : TEAM_ID = Team ID de l'Apple Developer Program, PROFILE = profil
# « Mac App Store Connect » téléchargé depuis developer.apple.com pour com.tgrange.pivot.
TEAM_ID   ?=
PROFILE   ?= Pivot.provisionprofile
APP_SIGN  ?= Apple Distribution
PKG_SIGN  ?= 3rd Party Mac Developer Installer
# Les certificats sont choisis par équipe : le Mac en contient d'autres équipes.
PKG       := build/$(APP).pkg
BUNDLE_ID := $(shell /usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" Info.plist)

# Clé d'API App Store Connect, attendue dans ~/.appstoreconnect/private_keys/AuthKey_<API_KEY>.p8
API_KEY    ?=
API_ISSUER ?=

# Réglages personnels (TEAM_ID, API_KEY, API_ISSUER), hors git.
-include local.mk

.PHONY: all app bundle test install uninstall clean check-home appstore upload

all: app

bundle:
	swift build -c release $(ARCHS)
	rm -rf "$(BUNDLE)"
	mkdir -p "$(BUNDLE)/Contents/MacOS"
	cp "$$(swift build -c release $(ARCHS) --show-bin-path)/$(APP)" "$(BUNDLE)/Contents/MacOS/$(APP)"
	cp Info.plist "$(BUNDLE)/Contents/Info.plist"
	mkdir -p "$(BUNDLE)/Contents/Resources" "$(ICONSET)"
	cp -R Resources/*.lproj "$(BUNDLE)/Contents/Resources/"
	for s in 16 32 128 256 512; do \
		sips -z $$s $$s Icon/AppIcon.png --out "$(ICONSET)/icon_$${s}x$${s}.png" >/dev/null; \
		sips -z $$((s * 2)) $$((s * 2)) Icon/AppIcon.png --out "$(ICONSET)/icon_$${s}x$${s}@2x.png" >/dev/null; \
	done
	iconutil -c icns "$(ICONSET)" -o "$(BUNDLE)/Contents/Resources/AppIcon.icns"

# Signature locale, dans le même bac à sable que la version du Mac App Store.
app: bundle
	codesign --force --options runtime --entitlements "$(ENTITLEMENTS)" --sign - "$(BUNDLE)"

appstore: bundle
	@test -n "$(TEAM_ID)" || { echo "TEAM_ID manquant : make appstore TEAM_ID=XXXXXXXXXX" >&2; exit 1; }
	@test -f "$(PROFILE)" || { echo "Profil introuvable : $(PROFILE)" >&2; exit 1; }
	cp "$(PROFILE)" "$(BUNDLE)/Contents/embedded.provisionprofile"
	# Refusé par l'App Store : com.apple.quarantine (profil téléchargé depuis un navigateur).
	xattr -cr "$(BUNDLE)"
	cp "$(ENTITLEMENTS)" build/appstore.entitlements
	/usr/libexec/PlistBuddy -c "Add :com.apple.application-identifier string $(TEAM_ID).$(BUNDLE_ID)" \
		-c "Add :com.apple.developer.team-identifier string $(TEAM_ID)" build/appstore.entitlements
	codesign --force --options runtime --timestamp --entitlements build/appstore.entitlements \
		--sign "$$(security find-identity -v -p codesigning | grep "$(APP_SIGN): .*($(TEAM_ID))" | head -1 | awk '{print $$2}')" "$(BUNDLE)"
	productbuild --component "$(BUNDLE)" /Applications --sign "$$(security find-identity -v | grep -E "($(PKG_SIGN)|Mac Installer Distribution): .*($(TEAM_ID))" | head -1 | awk '{print $$2}')" "$(PKG)"
	@echo "Paquet prêt : $(PKG) (make upload pour l'envoyer)"

upload:
	xcrun altool --validate-app -f "$(PKG)" -t macos --apiKey $(API_KEY) --apiIssuer $(API_ISSUER)
	xcrun altool --upload-package "$(PKG)" -t macos --apiKey $(API_KEY) --apiIssuer $(API_ISSUER)

test:
	swift test

check-home:
	@test -n "$(HOME)" || { echo "HOME est vide, abandon." >&2; exit 1; }

install: check-home app
	-osascript -e 'quit app "$(APP)"'
	rm -rf "$(INSTALL)"
	mkdir -p "$(HOME)/Applications"
	cp -R "$(BUNDLE)" "$(INSTALL)"
	"$(LSREGISTER)" -f "$(INSTALL)"
	open "$(INSTALL)"

uninstall: check-home
	-osascript -e 'quit app "$(APP)"'
	-"$(INSTALL)/Contents/MacOS/$(APP)" --unregister-login-item
	"$(LSREGISTER)" -u "$(INSTALL)"
	rm -rf "$(INSTALL)"

clean:
	-"$(LSREGISTER)" -u "$(CURDIR)/$(BUNDLE)"
	rm -rf .build build
