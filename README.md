# mybatis.nvim

Bidirectional navigation between Java classes and MyBatis XML mapper files for Neovim.

## Features

- **Java → XML**: Jump from a Java interface/class to its corresponding MyBatis mapper XML statement or namespace declaration.
- **XML → Java**: Jump from a mapper XML statement to the Java interface method, namespace class, or `parameterType` class.
- **Peek support**: Preview definitions in a floating window without leaving the current buffer (via configurable callback).
- **SQL injection**: Treesitter-based SQL syntax highlighting inside MyBatis XML `<select>`, `<insert>`, `<update>`, and `<delete>` tags.
- **Smart detection**: Automatically resolves `session.selectOne("namespace.method")` and similar iBatis/MyBatis references near the cursor.
- **Filetype-aware**: Works in both `java` and `xml` buffers, detecting context automatically.

## Requirements

- Neovim >= 0.10
- [ripgrep](https://github.com/BurntSushi/ripgrep) (`rg`) in PATH
- Treesitter `xml` parser (for SQL injection highlighting)

## Installation

### [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
  "lcampoverde/mybatis.nvim",
  ft = { "java", "xml" },
  opts = {},
}
```

With custom configuration:

```lua
{
  "lcampoverde/mybatis.nvim",
  ft = { "java", "xml" },
  opts = {
    xml_glob = "*-sqlmap.xml",
    keymaps = true,
    keymap_prefix = "<leader>m",
    on_peek = function(location)
      -- Integrate with your peek/preview system
      return require("your.peek").preview_location(location)
    end,
  },
}
```

### [pckr.nvim](https://github.com/lewis6991/pckr.nvim) / [packer.nvim](https://github.com/wbthomason/packer.nvim)

```lua
use {
  "lcampoverde/mybatis.nvim",
  ft = { "java", "xml" },
  config = function()
    require("mybatis").setup({})
  end,
}
```

### Manual / [vim-plug](https://github.com/junegunn/vim-plug) / pack system

```lua
-- In your init.lua or after loading the plugin:
require("mybatis").setup({})
```

## Configuration

All options with their defaults:

```lua
require("mybatis").setup({
  -- Glob pattern for mapper XML files (passed to ripgrep --glob)
  xml_glob = "*-sqlmap.xml",

  -- Project root markers (first ancestor directory containing one of these)
  root_markers = {
    ".git",
    "pom.xml",
    "build.gradle",
    "build.gradle.kts",
    "settings.gradle",
    "mvnw",
    "gradlew",
  },

  -- Register default keymaps on setup
  keymaps = true,

  -- Keymap prefix (only used when keymaps = true)
  keymap_prefix = "<leader>m",

  -- Auto-detect and register with a peek/preview module.
  -- When true, requires peek_module and auto-wires on_peek + pre-handler.
  peek_integration = true,

  -- Module path to require for peek integration.
  -- Must export preview_location(loc) and optionally register_pre_handler(method, fn).
  peek_module = "modules.editor.peek",

  -- Peek callback: receives { filename, lnum, col, title }.
  -- Return true if handled (prevents fallback to :edit).
  -- Auto-set by peek_integration when peek_module is available.
  on_peek = nil,
})
```

## Keymaps

Default keymaps (registered when `keymaps = true`):

| Key | Mode | Description |
|-----|------|-------------|
| `<leader>mX` | n | Java → mapper XML namespace |
| `<leader>mx` | n | Java → mapper XML statement |
| `<leader>mJ` | n | XML → Java interface (namespace) |
| `<leader>mj` | n | XML → Java method |
| `<leader>mp` | n | XML → parameterType class |

All keymaps use the configured `keymap_prefix`. Set `keymaps = false` to disable
and define your own.

## API

```lua
local mybatis = require("mybatis")

-- Navigation (opens target file or location list if multiple matches)
mybatis.java_to_mapper_namespace(opts)  -- Java buffer → XML <mapper namespace="">
mybatis.java_to_mapper_statement(opts)  -- Java buffer → XML statement id
mybatis.xml_to_java_namespace(opts)     -- XML buffer → Java interface
mybatis.xml_to_java_method(opts)        -- XML buffer → Java method
mybatis.xml_to_java_parameter_type(opts)-- XML buffer → parameterType class

-- Peek (filetype-aware, returns true if handled)
mybatis.peek_definition()
```

### Navigation behavior

- **Single match**: Opens the target file at the matched location.
- **Multiple matches**: Populates the location list and opens it for selection.
- **Peek mode**: When called with `{ peek = true }` or via `peek_definition()`,
  delegates to the `on_peek` callback for floating preview.

### Smart statement detection

In Java buffers, `java_to_mapper_statement()` searches nearby lines for
iBatis/MyBatis session references like:

```java
session.selectOne("com.example.UserMapper.findById", id);
```

If found, it navigates directly to the XML statement. Otherwise, it uses the
cursor word as the statement id within the current class's namespace.

## Peek Integration

By default (`peek_integration = true`), mybatis.nvim auto-detects the peek
module and registers itself:

1. **on_peek** is auto-wired to call `peek.preview_location(location)`
2. A **pre-handler** for `textDocument/definition` is registered so peek
   shows mybatis results before falling back to LSP

To use a different peek module:

```lua
require("mybatis").setup({
  peek_module = "your.custom.peek",
})
```

To disable auto-integration and provide your own callback:

```lua
require("mybatis").setup({
  peek_integration = false,
  on_peek = function(location)
    -- location = { filename: string, lnum: number, col: number, title: string }
    return require("your.preview").show(location)
  end,
})
```

When using a peek system (e.g., `modules.editor.peek`), the preview float
typically provides these keymaps:

| Key | Action |
|-----|--------|
| `<CR>` | Jump to the previewed location |
| `<BS>` | Go back to previous peek |
| `q` / `<Esc>` | Close preview |
| `<C-Up>` | Increase preview height |
| `<C-Down>` | Decrease preview height |

## SQL Syntax Highlighting

mybatis.nvim ships treesitter injection queries that highlight SQL inside
MyBatis mapper XML tags (`<select>`, `<insert>`, `<update>`, `<delete>`).
This works automatically when the plugin is loaded and the `xml` treesitter
parser is installed.

## Project Root Detection

The plugin resolves the project root by walking up from the current buffer's
file path, looking for the first directory containing any of the configured
`root_markers`. This root is used as the search scope for ripgrep.

## Testing

```bash
make test          # Run all tests
make test-file FILE=tests/parser_spec.lua  # Run a single test file
make lint          # Luacheck
```

Requires [plenary.nvim](https://github.com/nvim-lua/plenary.nvim) for the test
framework.

## License

MIT
