.PHONY: all build run clean install

all: build

build:
	@./scripts/build_app.sh

run: build
	@open build/Text++.app

clean:
	@rm -rf build
	@echo "Cleaned build directory."

install: build
	@cp -R "build/Text++.app" /Applications/
	@echo "Installed Text++.app to /Applications"

