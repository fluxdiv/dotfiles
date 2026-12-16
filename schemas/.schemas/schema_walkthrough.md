# Schema walkthrough: project schemas + Neovim integration

This guide covers two common workflows:

1. A TOML config file backed by a generated JSON Schema.
2. A JSON config file backed by a generated JSON Schema.

Both guides end with the same editor setup: keep schemas in `~/.schemas/` and point Neovim's language server at them so hover docs, completion, validation, and enum suggestions work without adding a `#:schema ...` comment to every config file.

## Typically names for this proces
- **JSON Schema generation** - generating a JSON Schema from typed source code.

- **Schema-driven editor support** - using schemas for hover docs, autocomplete, validation diagnostics.

- **Config schema generation** - creating schemas for app/project config files.

- **Typed configuration** - defining config as typed structs/interfaces and deriving validation/schema from that.

- **Schema association** - mapping filenames/globs like Cargo.toml to a schema URI in an editor/LSP.

- **Schema drift checking** - testing that the committed schema matches the source-of-truth types.

- **Docs-from-schema / schema-driven docs** - generating reference docs from schema descriptions.

- Full workflow:
**Schema-backed config with generated JSON schema and LSP schema associations**

## Terms

- **Config file**: The file users edit, such as `Cargo.toml`, `mytool.toml`, or `mytool.json`.
- **Schema file**: A JSON Schema document, usually named something like `mytool.toml.json` or `mytool.schema.json`.
- **Language server**: The editor backend that reads the schema and powers diagnostics, hover, and completion.
- **Schema association**: The mapping from config filename/glob to schema URI.

Common tools:

- Rust config modeling: `serde`, `schemars`, `toml`, `serde_json`.
- TypeScript config modeling: `zod`, `zod-to-json-schema`, `typescript-json-schema`, `ts-json-schema-generator`.
- TOML LSP: `taplo`.
- JSON LSP: `jsonls` / `vscode-json-language-server`.
- Neovim LSP wiring: `nvim-lspconfig`, `mason.nvim`, `mason-lspconfig.nvim`, `nvim-cmp`.

---

# Guide 1: TOML config schema

Use this when your project has a config like:

```toml
schema_version = 1

[color]
name = "blue"
hex = "#0000FF"
```

The important detail: TOML language servers usually consume **JSON Schema**, not a TOML-specific schema format. So the project still generates a `.json` schema file.

## 1. Pick a source of truth

The cleanest setup is to make your application's typed config model the source of truth.

In Rust, that usually means:

- `serde::Deserialize` for parsing config files.
- `schemars::JsonSchema` for schema generation.
- doc comments on public fields for hover docs.

Example project layout:

```text
mytool/
  Cargo.toml
  src/
    config.rs
    main.rs
    bin/
      generate-schema.rs
  schemas/
    mytool.toml.json
```

## 2. Add dependencies

In `Cargo.toml`:

```toml
[dependencies]
anyhow = "1"
schemars = { version = "1", features = ["derive"] }
serde = { version = "1", features = ["derive"] }
serde_json = "1"
toml = "0.9"
```

Exact versions can differ by project. The important crates are `serde`, `schemars`, `serde_json`, and `toml`.

## 3. Define the TOML config type

In `src/config.rs`:

```rust
use schemars::JsonSchema;
use serde::Deserialize;

#[derive(Debug, Clone, Deserialize, JsonSchema)]
#[serde(deny_unknown_fields)]
pub struct Config {
    /// Schema format version for this config. The current supported value is `1`.
    pub schema_version: u32,

    /// Human-readable project name shown in logs and prompts.
    #[serde(default)]
    pub name: String,

    /// Color settings
    pub color: ColorConfig,
}

#[derive(Debug, Clone, Deserialize, JsonSchema)]
#[serde(deny_unknown_fields)]
pub struct ColorConfig {
    /// Name of color
    pub name: String,

    /// Hex code of color
    pub hex: String,

    /// Optional opacity
    pub opacity: Option<u32>,
}
```

Notes:

- `#[serde(deny_unknown_fields)]` makes unknown keys invalid. This lets the LSP underline typos.
- `///` comments become JSON Schema `description` fields. These power hover docs.
- `Option<T>` usually becomes optional/nullable depending on schema settings.
- Enums become completions for allowed string values when using `#[serde(rename_all = "...")]`.

Example enum:

```rust
#[derive(Debug, Clone, Deserialize, JsonSchema)]
#[serde(rename_all = "lowercase")]
pub enum Color {
    /// Like the sky
    Blue,

    /// Like the grass
    Green,
}
```

## 4. Parse the TOML config in the app

In application code:

```rust
use std::path::Path;

use anyhow::Context;
use mytool::config::Config;

pub fn load_config(path: &Path) -> anyhow::Result<Config> {
    let text = std::fs::read_to_string(path)
        .with_context(|| format!("read {}", path.display()))?;
    let config: Config = toml::from_str(&text)
        .with_context(|| format!("parse {}", path.display()))?;
    Ok(config)
}
```

For a real project, prefer your project's filesystem helper conventions if it has them.

## 5. Add a schema generation binary

In `src/bin/generate-schema.rs`:

```rust
use schemars::schema_for;
use std::path::PathBuf;

use mytool::config::Config;

fn main() -> anyhow::Result<()> {
    let schema = schema_for!(Config);
    let json = serde_json::to_string_pretty(&schema)? + "\n";

    let path = repo_root().join("schemas/mytool.toml.json");
    std::fs::create_dir_all(path.parent().unwrap())?;
    std::fs::write(&path, json)?;
    eprintln!("wrote {}", path.display());
    Ok(())
}

fn repo_root() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR"))
}
```

If the binary lives in a workspace crate and the schema should be written at workspace root, adjust `repo_root()` accordingly.

## 6. Generate and commit the schema

Run:

```bash
cargo run --bin generate-schema
```

Commit:

```text
schemas/mytool.toml.json
```

Committing the generated schema is useful because:

- users can reference it directly,
- docs can be generated from it,
- editor support works without compiling the project,
- PR review shows schema/doc changes.

## 7. Add a schema drift test

This catches doc-comment/schema drift when someone changes config types but forgets to regenerate.

Example `tests/schema_no_drift.rs`:

```rust
#[path = "../src/bin/generate-schema.rs"]
#[allow(dead_code)]
mod generator;

#[test]
fn regenerated_schema_matches_disk() {
    let schema_path = std::path::Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("schemas/mytool.toml.json");
    let on_disk = std::fs::read_to_string(&schema_path).unwrap();
    let regenerated = generator::render_schema();
    assert_eq!(on_disk, regenerated, "run `cargo run --bin generate-schema`");
}
```

To support that, make your generator expose a function:

```rust
pub fn render_schema() -> String {
    let schema = schemars::schema_for!(Config);
    serde_json::to_string_pretty(&schema).unwrap() + "\n"
}
```

Then `main()` writes `render_schema()` to disk.

## 8. Add a public-description lint test

This is optional but useful for public schemas.

Check for:

- missing `description` fields,
- internal issue IDs,
- internal file paths,
- Rust type-link syntax like ``[`SomeType`]``,
- implementation details that users do not need.

## 9. Copy or symlink the schema into `~/.schemas`

Create a central local schema directory:

```bash
mkdir -p ~/.schemas
```

Prefer a symlink so your editor follows the project schema as it changes:

```bash
ln -sf ~/path/to/mytool/schemas/mytool.toml.json ~/.schemas/mytool.toml.json
```

## 10. Configure Neovim Taplo association

Add the schema to `taplo` setup in [`LSP.lua`](/nvim/.config/nvim/lua/plugins/LSP.lua)

```lua
local schemas_dir = vim.fn.expand("~/.schemas/")
local function schema_file_name(path)
  return vim.uri.from_fname(schemas_dir .. path)
end

local lsp_servers = {
  taplo = {
    settings = {
      evenBetterToml = {
        schema = {
          enabled = true,
          associations = {
            ["myapp\\.toml$"] = schema_file_name("myapp.toml.json"),
          },
        },
      },
    },
  },

}
```

Important details:

- The association direction is `file_pattern = schema_uri`.
- A file-level `#:schema ...` directive can override the global association.

## 11. Verify TOML support in Neovim

Open a matching config file, then run:

```vim
:LspInfo
```

You should see `taplo` attached.

Check the schema file exists from Neovim:

```vim
:lua print(vim.fn.filereadable(vim.fn.expand("~/.schemas/myapp.toml.json")))
```

Expected:

```text
1
```

Check Taplo's associated schema:

```vim
:lua vim.lsp.buf_request(0, "taplo/associatedSchema", { documentUri = vim.uri_from_bufnr(0) }, function(err, result) print(vim.inspect(err or result)) end)
```

Expected: a result containing your schema URI, not `{}`.

Then test editor behavior:

- Put the cursor on `schema_version` and press `K` for hover docs.
- Start typing a field name and trigger completion with your completion mapping.
- Add an unknown field and confirm diagnostics appear.

---

# Guide 2: JSON config schema

Use this when your project has config like:

```json
{
  "schema_version": 1,
  "color": {
    "name": "blue",
    "hex": "#0000FF"
  }
}
```

JSON is simpler in one way: the config format and the schema format are both JSON-family formats. Editors commonly have first-class JSON Schema support.

## 1. Pick a source of truth

Common options:

### Rust

Use the same Rust stack as TOML:

- `serde::Deserialize`
- `schemars::JsonSchema`
- `serde_json`

This is ideal if the app is Rust and parses config into Rust structs.

### TypeScript with Zod

Use:

- `zod` for runtime validation and TypeScript inference,
- `zod-to-json-schema` to emit JSON Schema.

This is common in TypeScript apps.

### TypeScript type declarations

Use:

- `typescript-json-schema`, or
- `ts-json-schema-generator`.

This is useful when TypeScript interfaces are already the source of truth.

### Hand-written JSON Schema

Useful for small or language-agnostic projects, but it can drift from application validation unless carefully tested.

## 2. Rust JSON config: define config types

In `src/config.rs`:

```rust
use schemars::JsonSchema;
use serde::Deserialize;

#[derive(Debug, Clone, Deserialize, JsonSchema)]
#[serde(deny_unknown_fields)]
pub struct Config {
    /// Schema format version for this config. The current supported value is `1`.
    pub schema_version: u32,

    /// Human-readable project name shown in logs and prompts.
    #[serde(default)]
    pub name: String,

    /// Color settings
    pub color: ColorConfig,
}


#[derive(Debug, Clone, Deserialize, JsonSchema)]
#[serde(deny_unknown_fields)]
pub struct ColorConfig {
    /// Name of color
    pub name: String,

    /// Hex code of color
    pub hex: String,

    /// Optional opacity
    pub opacity: Option<u32>,
}

#[derive(Debug, Clone, Deserialize, JsonSchema)]
#[serde(rename_all = "lowercase")]
pub enum Provider {
    /// Like the sky
    Blue,

    /// Like the grass
    Green,
}
```

Parse JSON with:

```rust
pub fn load_config(path: &std::path::Path) -> anyhow::Result<Config> {
    let text = std::fs::read_to_string(path)?;
    Ok(serde_json::from_str(&text)?)
}
```

## 3. Rust JSON config: generate schema

`src/bin/generate-schema.rs`:

```rust
use schemars::schema_for;
use std::path::PathBuf;

use mytool::config::Config;

fn main() -> anyhow::Result<()> {
    let schema = schema_for!(Config);
    let json = serde_json::to_string_pretty(&schema)? + "\n";

    let path = repo_root().join("schemas/mytool.schema.json");
    std::fs::create_dir_all(path.parent().unwrap())?;
    std::fs::write(&path, json)?;
    eprintln!("wrote {}", path.display());
    Ok(())
}

fn repo_root() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR"))
}
```

Run:

```bash
cargo run --bin generate-schema
```

Commit:

```text
schemas/mytool.schema.json
```

## 4. TypeScript JSON config: Zod option

Install:

```bash
npm install zod zod-to-json-schema
```

Define the schema in `src/config-schema.ts`:

```ts
import { z } from "zod";

export const ConfigSchema = z.object({
  schema_version: z.literal(1).describe("Schema format version for this config."),
  color: z.object({
    name: z.enum(["blue", "green"]).describe("Name of color"),
    hex: z.string().describe("Hex code of color"),
  }).describe("Color settings"),
}).strict();

export type Config = z.infer<typeof ConfigSchema>;
```

Generate JSON Schema in `scripts/generate-schema.ts`:

```ts
import { writeFileSync, mkdirSync } from "node:fs";
import { dirname } from "node:path";
import { zodToJsonSchema } from "zod-to-json-schema";
import { ConfigSchema } from "../src/config-schema";

const schema = zodToJsonSchema(ConfigSchema, {
  name: "Config",
  target: "jsonSchema7",
});

const path = "schemas/mytool.schema.json";
mkdirSync(dirname(path), { recursive: true });
writeFileSync(path, `${JSON.stringify(schema, null, 2)}\n`);
console.error(`wrote ${path}`);
```

Run with your project runtime:

```bash
node scripts/generate-schema.ts
# or
bun scripts/generate-schema.ts
# or
pnpm tsx scripts/generate-schema.ts
```

## 5. TypeScript JSON config: TypeScript type generator option

If you already have interfaces:

```ts
export interface Config {
  /** Schema format version for this config. */
  schema_version: 1;
  /** Color settings. */
  color: ColorConfig;
}

export interface ColorConfig {
  /** Color name */
  name: "blue" | "green";
  /** Color hex code */
  hex: string;
}
```

Generate with `ts-json-schema-generator`:

```bash
npx ts-json-schema-generator \
  --path 'src/config.ts' \
  --type 'Config' \
  --out 'schemas/mytool.schema.json'
```

This can work well, but runtime validation is separate. Zod keeps runtime validation and schema generation closer together.

## 6. Add drift checks

For any language, add a CI/test step that regenerates the schema and fails if the committed file differs.

Common patterns:

```bash
npm run gen:schema
git diff --exit-code schemas/mytool.schema.json
```

or a Rust unit test similar to the TOML drift test above.

## 7. Add local schema symlink

Create/update your central schema directory:

```bash
mkdir -p ~/.schemas
ln -sf ~/path/to/mytool/schemas/mytool.schema.json ~/.schemas/mytool.schema.json
```

## 8. Configure Neovim JSON language server

Jsonls expects a list of schema objects:

```lua
local schemas_dir = vim.fn.expand("~/.schemas/")
local function schema_file_name(path)
  return vim.uri.from_fname(schemas_dir .. path)
end

local lsp_servers = {
  jsonls = {
    settings = {
      json = {
        schemas = {
          {
            fileMatch = { "mytool.json", ".mytool.json", "**/mytool.json" },
            url = schema_file_name("mytool.schema.json"),
          },
        },
        validate = { enable = true },
      }
    }
  },
}
```

## 9. Verify JSON support in Neovim

Open a matching JSON config file and run:

```vim
:LspInfo
```

You should see `jsonls` attached.

Check schema readability:

```vim
:lua print(vim.fn.filereadable(vim.fn.expand("~/.schemas/mytool.schema.json")))
```

Expected:

```text
1
```

Test behavior:

- Hover a field with `K`.
- Trigger autocomplete.
- Type an unknown key and confirm diagnostics appear.
- Try an invalid enum value and confirm diagnostics appear.

## 10. Optional JSON file-level schema directive

For one-off testing, JSON supports a `$schema` property:

```json
{
  "$schema": "file:///home/username/.schemas/mytool.schema.json",
  "schema_version": 1
}
```

For project config files, prefer editor associations instead of requiring every user config to include `$schema`.

---

# Practical checklist

For each new project config schema:

1. Define typed config structs/interfaces/schemas.
2. Put user-facing docs on every public field.
3. Generate JSON Schema into `schemas/`.
4. Commit the generated schema.
5. Add a drift check.
6. Symlink the schema into `~/.schemas/`.
7. Add a Neovim association:
   - TOML: Taplo `evenBetterToml.schema.associations`, `file_pattern = schema_uri`.
   - JSON: JSON LS `json.schemas`, `{ fileMatch = ..., url = ... }`.
8. Restart the LSP.
9. Verify association via hover/completion/diagnostics.

# Troubleshooting

## TOML: Taplo attached but no hover or completion

Run:

```vim
:LspInfo
```

If `taplo` is attached, check schema association:

```vim
:lua vim.lsp.buf_request(0, "taplo/associatedSchema", { documentUri = vim.uri_from_bufnr(0) }, function(err, result) print(vim.inspect(err or result)) end)
```

If it returns `{}`, Taplo has no matching schema association.

## TOML: Taplo log says `No such file or directory`

The schema URI points to a file that does not exist. Check:

```vim
:lua print(vim.fn.filereadable(vim.fn.expand("~/.schemas/myapp.toml.json")))
```

Expected `1`.

## TOML: File-level `#:schema` breaks global association

A directive like this:

```toml
#:schema ./schemas/myapp.toml.json
```

is resolved relative to the TOML file. If that relative path is wrong, hover/completion will fail even though Taplo is attached.

Remove the directive or use a correct absolute URI for testing.

## JSON: JSON LS attached but no schema behavior

Check that:

- the file extension is JSON or recognized by `jsonls`,
- `jsonls` is attached in `:LspInfo`,
- `fileMatch` matches the current file,
- `url` is a readable `file://` URI.

Example:

```lua
local lsp_servers = {
  jsonls = {
    settings = {
      json = {
        schemas = {
          {
            fileMatch = { "mytool.json", ".mytool.json", "**/mytool.json" },
            url = schema_file_name("mytool.schema.json"),
          },
        },
        validate = { enable = true },
      }
    }
  },
}
```
