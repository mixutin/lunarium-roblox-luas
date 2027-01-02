# dev — how Lunarium is built (open source)

Everything we use to research, build, document and test the Lunarium scripts lives in this folder. It is all **0BSD** — copy, modify and reuse anything, with or without attribution.

```
dev/
  tools/        publish pipeline, game dumper, Volt script dumper, batch decompiler
  probes/       live research probes written for Fisch and Knife For Animals
  notes/        longer research notes (Fisch, Saber Simulator)
  skills/       our OpenCode AI agent skills (decompilation, hub development, automation patterns, volt-cli, volt-roblox-script-dev, frost-mcp)
  docs/         development & decompilation documentation (markdown copies)
  site/         GitBook-style docs site generator (content/*.md -> docs/)
```

- **[How we make the scripts](docs/development.md)** — architecture, WindUI top-tab layout, hub loader, publish pipeline, config rules, testing workflow.
- **[Decompilation guide](docs/decompiling.md)** — dumping client scripts, batch decompiling, inspecting replicated modules and verifying live.
- **[Decompiled game docs](docs/decompiled/)** — [Knife For Animals](docs/decompiled/knifeforanimals.md), [Fisch](docs/decompiled/fisch.md), [Gakuran](docs/decompiled/gakuran.md).
- **[Tools & probes](docs/tools.md)**
- **[OpenCode skills](skills/README.md)**
- **[Blog: how we made everything](../BLOG.md)**

Full rendered docs: https://mixutin.github.io/lunarium-roblox-luas/dev/

## Quick commands

```powershell
# Rebuild the docs site from markdown sources into docs/
node dev/site/build_docs.mjs

# Dump scripts from a running client (edit lists first)
volt run --client <id> dev/tools/volt_dump_scripts.luau

# Batch decompile dumped .b64 files
python dev/tools/batch_decompile.py --workspace "C:\Users\<you>\AppData\Local\Volt\workspace" --out "C:\Users\<you>\AppData\Local\Temp\kfa_src"

# Publish comment-stripped scripts from your source workspace into this repo
node dev/tools/publish_github.mjs
```

> Only inspect games you are authorised to analyse. Decompilation notes here are published for educational purposes and learning only. Do not redistribute third-party game source code.
