# Zed Mojo

Mojo language support for Zed, including current-syntax parsing, highlighting,
outline and text objects, snippets, run tasks, `mojo-lsp-server`, and
`lldb-dap`-based debugging.

Parsing uses
[`shuklaayush/tree-sitter-mojo`](https://github.com/shuklaayush/tree-sitter-mojo).
The grammar fork tracks [Lukas Hermann’s upstream](https://github.com/lsh/tree-sitter-mojo),
whose [public profile lists Modular](https://github.com/lsh). It includes current
Mojo enums, leading-dot members, `if case`/`while case`, `comptime match`,
constraint diagnostics (`where … else`), and `__async`/`__await`. The extension
supports macOS and Linux.

## Install for development

1. Install a current Mojo/MAX SDK using Pixi or uv, or activate an existing SDK
   so `mojo` and `mojo-lsp-server` are on the worktree shell `PATH`.
2. In Zed, run **Extensions: Install Dev Extension** and select this directory.
3. Open a worktree whose root contains `pixi.toml`, a Pixi-enabled
   `pyproject.toml`, `uv.lock`, or the activated Mojo environment.

## Language server

Discovery order is:

1. `lsp.mojo-lsp-server.binary.path` configured in Zed;
2. the default environment of a root Pixi project;
3. the `.venv` of a root uv/virtual-environment project;
4. `mojo-lsp-server` from the worktree shell `PATH`.

Project discovery is worktree-root based. For a named Pixi environment, a
nested project, or another SDK layout, activate the environment or configure
the executable explicitly:

```json
{
  "lsp": {
    "mojo-lsp-server": {
      "binary": {
        "path": "/absolute/path/to/mojo-lsp-server",
        "arguments": ["-I", "/absolute/path/to/mojo/modules"],
        "env": {
          "CUSTOM_VARIABLE": "value"
        }
      }
    }
  }
}
```

## Format and run

For an activated SDK:

```json
{
  "languages": {
    "Mojo": {
      "formatter": {
        "external": {
          "command": "mojo",
          "arguments": ["format", "-"]
        }
      }
    }
  }
}
```

Pixi projects can use `pixi run --frozen --no-progress --executable mojo
format -`; uv projects can use `uv run --frozen mojo format -`.

The bundled tasks provide activated-PATH, frozen Pixi, and frozen uv variants.
Top-level `def main` run indicators let you choose among them. Debugging
preserves compiler options before the source, program arguments after it, and
the task environment; optimization and debug-level overrides are ignored so
breakpoints remain reliable.

If Pixi cannot discover the intended manifest from the worktree root—for
example, the manifest is nested inside the worktree or lives in an unrelated
directory—override the runnable for that worktree in `.zed/tasks.json`:

```json
[
  {
    "label": "Mojo: run current file (external Pixi manifest)",
    "command": "pixi",
    "args": [
      "run",
      "--manifest-path",
      "/path/to/pixi.toml",
      "--frozen",
      "--no-progress",
      "--executable",
      "mojo",
      "run",
      "$ZED_FILE"
    ],
    "cwd": "$ZED_WORKTREE_ROOT",
    "tags": ["mojo-main"]
  }
]
```

Worktree task bindings take precedence. External-manifest source debugging
also requires that environment to be active when Zed starts.

## Debug

Debugger discovery uses the project SDK: `mojo-lldb-dap` for Pixi/Conda or
`lldb-dap` for a Python wheel. It loads the matching Mojo plugin and
visualizers.

Debug a prebuilt executable:

```json
[
  {
    "adapter": "mojo-lldb",
    "label": "Mojo binary",
    "request": "launch",
    "program": "${ZED_WORKTREE_ROOT}/build/my-program",
    "args": []
  }
]
```

Debug a source file directly:

```json
[
  {
    "adapter": "mojo-lldb",
    "label": "Mojo source",
    "request": "launch",
    "mojoFile": "${ZED_WORKTREE_ROOT}/main.mojo",
    "buildArgs": []
  }
]
```

Source launch uses `mojo build --no-optimization --debug-level full` and
applies the required ad-hoc signing on macOS.

TCP connections require an already-running adapter and a prebuilt program
visible to it; source builds and local plugin injection are unavailable.

## Development

The complete local check is:

```sh
(cd grammars/mojo && npm ci)
GRAMMAR_DIR=grammars/mojo \
TREE_SITTER=/path/to/tree-sitter \
scripts/check-all.sh
```

To check current syntax against a local Modular checkout, including stdlib
tests and semantic compile-fail examples in the documentation:

```sh
TREE_SITTER="$PWD/grammars/mojo/node_modules/.bin/tree-sitter" \
python3 scripts/check-modular.py ../modular
```

The CLI is pinned to 0.27.2 and the grammar retains ABI 15 for Zed. ESLint
stays on 9.39.5, the newest version compatible with the grammar lint plugin.
See [AGENTS.md](AGENTS.md) for update and validation details.

## License

MIT. See [LICENSE](LICENSE).
