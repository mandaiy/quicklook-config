XCODEGEN_VERSION := 2.45.3
XCODEGEN_DIR := bin/xcodegen
XCODEGEN := $(XCODEGEN_DIR)/bin/xcodegen
XCODEGEN_URL := https://github.com/yonaskolb/XcodeGen/releases/download/$(XCODEGEN_VERSION)/xcodegen.zip

PROJECT := QuickLookConfig.xcodeproj
SCHEME := QuickLookConfig
CONFIGURATION := Release
DERIVED_DATA := build

# Used to pass extra xcodebuild flags, e.g. in CI (such as CODE_SIGNING_ALLOWED=NO).
XCODEBUILD_FLAGS ?=

.PHONY: all project build clean

all: build

## Download the XcodeGen binary automatically into bin/.
$(XCODEGEN):
	@mkdir -p bin
	@echo "Downloading XcodeGen $(XCODEGEN_VERSION)..."
	@curl -fsSL -o bin/xcodegen.zip "$(XCODEGEN_URL)"
	@unzip -oq bin/xcodegen.zip -d bin
	@rm -f bin/xcodegen.zip
	@touch $(XCODEGEN)

## Generate the .xcodeproj from project.yml.
project: $(XCODEGEN)
	$(XCODEGEN) generate --spec project.yml

## Run a Release build.
build: project
	xcodebuild \
		-project $(PROJECT) \
		-scheme $(SCHEME) \
		-configuration $(CONFIGURATION) \
		-derivedDataPath $(DERIVED_DATA) \
		$(XCODEBUILD_FLAGS) \
		build

## Remove build artifacts.
clean:
	rm -rf $(PROJECT) $(DERIVED_DATA) DerivedData
