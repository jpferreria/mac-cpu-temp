APP_NAME = cpu-temp
BUILD_DIR = build
APP_BUNDLE = $(BUILD_DIR)/$(APP_NAME).app
INSTALL_DIR = $(HOME)/Applications

.PHONY: all build dmg run test install uninstall clean

all: build

build:
	@chmod +x build.sh
	@./build.sh

dmg: build
	@chmod +x create-dmg.sh
	@./create-dmg.sh

test: build
	@echo "Testing $(APP_NAME) CLI & Apple Intelligence queries..."
	@$(APP_BUNDLE)/Contents/MacOS/$(APP_NAME) --status
	@$(APP_BUNDLE)/Contents/MacOS/$(APP_NAME) --json > /dev/null
	@echo "All tests passed!"

run: build
	@echo "Starting $(APP_NAME) in background..."
	@open $(APP_BUNDLE)

install: build
	@mkdir -p $(INSTALL_DIR)
	@echo "Installing $(APP_NAME).app to $(INSTALL_DIR)..."
	@rm -rf $(INSTALL_DIR)/$(APP_NAME).app
	@cp -R $(APP_BUNDLE) $(INSTALL_DIR)/
	@echo "Installed! You can launch $(APP_NAME) from Spotlight or $(INSTALL_DIR)."

uninstall:
	@echo "Removing $(APP_NAME).app from $(INSTALL_DIR)..."
	@rm -rf $(INSTALL_DIR)/$(APP_NAME).app
	@echo "Uninstalled successfully."

clean:
	@rm -rf $(BUILD_DIR)
	@echo "Cleaned build artifacts."
