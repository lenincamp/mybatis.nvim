# mybatis.nvim

Bidirectional navigation between Java classes and MyBatis XML mapper files.

## Features

- **Java → XML**: Jump from a Java interface/class to its corresponding MyBatis mapper XML statement or namespace
- **XML → Java**: Jump from a mapper XML statement to the Java interface method, namespace class, or parameterType class
- **Peek support**: Preview definitions without leaving the current buffer (via configurable callback)
- **SQL injection**: Treesitter-based SQL syntax highlighting inside MyBatis XML mapper statements
- **Smart detection**: Automatically resolves `session.selectOne("namespace.method")` references near the cursor

## Requirements

- Neovim >= 0.10
- [ripgrep](https://github.com/BurntSushi/ripgrep) (`rg`) in PATH

## Installation

With [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "lcampoverde/mybatis.nvim",
  ft = { "java", "xml" },
  opts = {},
}
```

## Configuration

```lua
require("mybatis").setup({
  -- Glob pattern for mapper XML files
  xml_glob = "*-sqlmap.xml",

  -- Project root markers
  root_markers = { ".git", "pom.xml", "build.gradle", "build.gradle.kts", "settings.gradle", "mvnw", "gradlew" },

  -- Register default keymaps
  keymaps = true,

  -- Keymap prefix (only used when keymaps = true)
  keymap_prefix = "<leader>m",

  -- Optional peek callback. Return true if handled.
  -- on_peek = function(location) ... end,
})
```

## Keymaps

| Key | Description |
|-----|-------------|
| `<leader>mX` | Java → mapper namespace |
| `<leader>mx` | Java → mapper statement id |
| `<leader>mJ` | XML → Java interface |
| `<leader>mj` | XML → Java method |
| `<leader>mp` | XML → parameterType class |

## API

```lua
local mybatis = require("mybatis")

mybatis.java_to_mapper_namespace()
mybatis.java_to_mapper_statement()
mybatis.xml_to_java_namespace()
mybatis.xml_to_java_method()
mybatis.xml_to_java_parameter_type()
mybatis.peek_definition() -- returns true if handled
```

## Peek Integration

To integrate with your peek/preview system:

```lua
require("mybatis").setup({
  on_peek = function(location)
    -- location = { filename, lnum, col, title }
    return require("your.peek").preview_location(location)
  end,
})
```

## Testing

```bash
make test
```

## License

MIT
