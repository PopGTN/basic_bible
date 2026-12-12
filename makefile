# Makefile for deploying the Flutter web app to GitHub Pages

OUTPUT ?= Basic_Bible_WEB
GITHUB_USER := PopGTN
GITHUB_REPO := https://github.com/$(GITHUB_USER)/$(OUTPUT).git
BUILD_VERSION := $(shell grep '^version:' pubspec.yaml | awk '{print $$2}')
CUSTOM_DOMAIN ?= bible.fromgravelhill.ca

ifeq ($(strip $(CUSTOM_DOMAIN)),)
BASE_HREF := /$(OUTPUT)/
else
BASE_HREF := /
endif

# Browser OAuth client id for Google sync, read from the gitignored
# dart_defines.json. A web client id is public by design, so it may ship;
# nothing else from that file is passed to a web build (and
# tool/check_web_build.dart fails the deploy if any other value turns up).
GOOGLE_WEB_CLIENT_ID ?= $(shell sed -n 's/.*"GOOGLE_WEB_CLIENT_ID" *: *"\([^"]*\)".*/\1/p' dart_defines.json 2>/dev/null)
WEB_DEFINES := --dart-define=GOOGLE_WEB_CLIENT_ID=$(GOOGLE_WEB_CLIENT_ID)

# SHA-256 fingerprint(s) of the key(s) that sign the Android app,
# comma-separated (AA:BB:...:FF). When set, the deploy serves
# /.well-known/assetlinks.json so Android opens shared links
# (https://$(CUSTOM_DOMAIN)/bible/...) straight in the app. Include every key
# people's installs are signed with (e.g. Google Play's app-signing key too).
# `make android-fingerprint` prints the release key's (android/key.properties).
ANDROID_PACKAGE := ca.fromgravelhill.bible
ANDROID_CERT_SHA256 ?=

# Port for `make run-web`. Must match an Authorized JavaScript origin of the
# web OAuth client (http://localhost:<port>) for Google sign-in to work.
WEB_PORT ?= 5000

# Hymnals to bundle. Override to hold one back, e.g. while publishing
# permission is pending:  make deploy HYMNALS=bhb
# A book left out here must also be commented out of kBundledHymnals in
# lib/src/features/hymns/data/hymnal_repository.dart.
HYMNALS ?= bhb nbhb

# Builds assets/hymnals/*.json.gz from the private hymnal sources submodule
# (PopGTN/basic_bible_hymnals). The built files hold full hymn text, so they
# are gitignored here and generated before every build that ships them.
# Old .json.gz files are removed first, so a hymnal left out of HYMNALS is
# never shipped from an earlier build.
hymnals:
	git submodule update --init tool/hymnals/sources
	rm -f assets/hymnals/*.json.gz
	dart run tool/hymnals/build_hymnal.dart $(HYMNALS)

deploy:
	@echo "Cleaning previous build artifacts..."
	flutter clean

	@echo "Building bundled hymnals..."
	$(MAKE) hymnals

	@echo "Getting packages..."
	flutter pub get

	@echo "Checking required web SQLite binaries..."
	@test -f web/sqlite3.wasm && test -f web/sqflite_sw.js || \
	(echo "Missing web/sqlite3.wasm or web/sqflite_sw.js. Run: dart run sqflite_common_ffi_web:setup"; exit 1)

	@echo "Building for GitHub Pages with base href $(BASE_HREF)..."
	flutter build web --base-href $(BASE_HREF) --release $(WEB_DEFINES)

	@echo "Preparing GitHub Pages artifacts..."
	touch build/web/.nojekyll
	cp build/web/index.html build/web/404.html
	dart run tool/write_assetlinks.dart build/web $(ANDROID_PACKAGE) "$(ANDROID_CERT_SHA256)"
	@if [ -n "$(CUSTOM_DOMAIN)" ]; then \
		echo "$(CUSTOM_DOMAIN)" > build/web/CNAME; \
		echo "Configured custom domain: $(CUSTOM_DOMAIN)"; \
	fi

	@echo "Checking the build for credentials and held-back hymnals..."
	dart run tool/check_web_build.dart build/web $(HYMNALS)

	@echo "Deploying build/web to $(GITHUB_REPO)..."
	cd build/web && \
	git init && \
	git add . && \
	git commit -m "Deploy Version $(BUILD_VERSION)" && \
	git branch -M main && \
	git remote add origin $(GITHUB_REPO) && \
	git push -u -f origin main

	@echo "Finished deploy: $(GITHUB_REPO)"
	@echo "Flutter web URL: https://$(GITHUB_USER).github.io/$(OUTPUT)/"

# Prints the SHA-256 fingerprint of the key Android builds are signed with,
# for ANDROID_CERT_SHA256: the release key from android/key.properties, or
# this machine's debug key when that file is missing. The password goes
# through the environment, not the command line, so `ps` never shows it.
android-fingerprint:
	@if [ -f android/key.properties ]; then \
		prop() { sed -n "s/^$$1=//p" android/key.properties; }; \
		STOREPASS="$$(prop storePassword)" keytool -list -v \
			-keystore "$$(prop storeFile)" -alias "$$(prop keyAlias)" \
			-storepass:env STOREPASS; \
	else \
		keytool -list -v -keystore $(HOME)/.android/debug.keystore \
			-alias androiddebugkey -storepass android; \
	fi | sed -n 's/^.*SHA256: *//p'

# Runs the web app locally with Google sync configured.
run-web:
	flutter run -d chrome --web-port $(WEB_PORT) $(WEB_DEFINES)

.PHONY: deploy hymnals run-web android-fingerprint
