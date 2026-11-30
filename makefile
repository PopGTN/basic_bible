# Makefile for deploying the Flutter web app to GitHub Pages

OUTPUT ?= Basic_Bible_WEB
GITHUB_USER := PopGTN
GITHUB_REPO := https://github.com/$(GITHUB_USER)/$(OUTPUT).git
BUILD_VERSION := $(shell grep '^version:' pubspec.yaml | awk '{print $$2}')
CUSTOM_DOMAIN ?= bible.joshuamc.ca

ifeq ($(strip $(CUSTOM_DOMAIN)),)
BASE_HREF := /$(OUTPUT)/
else
BASE_HREF := /
endif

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
	flutter build web --base-href $(BASE_HREF) --release

	@echo "Preparing GitHub Pages artifacts..."
	touch build/web/.nojekyll
	cp build/web/index.html build/web/404.html
	@if [ -n "$(CUSTOM_DOMAIN)" ]; then \
		echo "$(CUSTOM_DOMAIN)" > build/web/CNAME; \
		echo "Configured custom domain: $(CUSTOM_DOMAIN)"; \
	fi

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

.PHONY: deploy hymnals
