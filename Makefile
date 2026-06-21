TESTS_DIR := tests
PLENARY_DIR := $(shell nvim --headless -c 'lua io.write(vim.fn.stdpath("data") .. "/site/pack/core/opt/plenary.nvim")' -c 'qa' 2>&1)

.PHONY: test test-file lint

test:
	@nvim --headless --noplugin -u tests/minimal_init.lua \
		-c "lua require('plenary.busted')" \
		-c "PlenaryBustedDirectory $(TESTS_DIR) {minimal_init = 'tests/minimal_init.lua'}" \
		2>&1

test-file:
	@nvim --headless --noplugin -u tests/minimal_init.lua \
		-c "lua require('plenary.busted')" \
		-c "PlenaryBustedFile $(FILE)" \
		2>&1

lint:
	@luacheck lua/ tests/ --no-unused-args --no-max-line-length
