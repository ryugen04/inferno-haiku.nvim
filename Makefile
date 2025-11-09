.PHONY: test test-file lint install-plenary clean

# デフォルトのテストディレクトリ
TEST_DIR := tests
PLENARY_DIR := /tmp/plenary.nvim

# すべてのテストを実行
test: install-plenary
	@echo "=== Running all tests ==="
	nvim --headless --noplugin -u $(TEST_DIR)/minimal_init.lua \
		-c "PlenaryBustedDirectory $(TEST_DIR) { minimal_init = '$(TEST_DIR)/minimal_init.lua' }"

# 特定のテストファイルを実行
# 使用例: make test-file FILE=tests/selector_spec.lua
test-file: install-plenary
	@if [ -z "$(FILE)" ]; then \
		echo "Error: FILE parameter is required"; \
		echo "Usage: make test-file FILE=tests/selector_spec.lua"; \
		exit 1; \
	fi
	@echo "=== Running $(FILE) ==="
	nvim --headless --noplugin -u $(TEST_DIR)/minimal_init.lua \
		-c "PlenaryBustedFile $(FILE)"

# plenary.nvimをインストール（テスト実行に必要）
install-plenary:
	@if [ ! -d "$(PLENARY_DIR)" ]; then \
		echo "Installing plenary.nvim to $(PLENARY_DIR)..."; \
		git clone --depth=1 https://github.com/nvim-lua/plenary.nvim $(PLENARY_DIR); \
	else \
		echo "plenary.nvim is already installed"; \
	fi

# Luaの構文チェック（luacheckerが必要）
lint:
	@echo "=== Running luacheck ==="
	@if command -v luacheck >/dev/null 2>&1; then \
		luacheck lua/ tests/ --globals vim; \
	else \
		echo "luacheck is not installed. Skipping lint."; \
		echo "Install with: luarocks install luacheck"; \
	fi

# クリーンアップ
clean:
	@echo "=== Cleaning up ==="
	rm -rf $(PLENARY_DIR)

# ヘルプ
help:
	@echo "ash-haiku.nvim Makefile"
	@echo ""
	@echo "Available targets:"
	@echo "  test           - Run all tests"
	@echo "  test-file      - Run a specific test file (usage: make test-file FILE=tests/selector_spec.lua)"
	@echo "  lint           - Run luacheck (requires luacheck)"
	@echo "  install-plenary - Install plenary.nvim for testing"
	@echo "  clean          - Remove plenary.nvim"
	@echo "  help           - Show this help message"
