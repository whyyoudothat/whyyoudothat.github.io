# Multi-Model Cross-Checking for Claude ("check Claude with another AI") and Evaluation/Backtesting Tools, as of 2026-11-29

## 1. Second-opinion MCP servers, plugins and skills (GPT/Codex, Gemini, Grok, DeepSeek, Kimi, Qwen, local models from inside Claude Code/Desktop): which are best and most actively maintained?

### Takeaway
As of late November 2026, the strongest options are the vendor-official Claude Code plugins. OpenAI's `openai/codex-plugin-cc` (about 35.5k stars; `/codex:review`, `/codex:adversarial-review`, `/codex:rescue`) is the most used. xAI's new `xai-org/grok-build-plugin-cc` is the second. For multiple providers there is **PAL MCP Server**, which was renamed from Zen MCP in v9.4.2 on 2025-12-04: about 11.9k stars, last commit 2026-11-23, with the tools consensus, codereview, thinkdeep, challenge and clink. Lighter options are `raine/consult-llm` (formerly `consult-llm-mcp`; since v3.0.0 on 2026-04-26 a CLI plus skills rather than MCP) and Trail of Bits' `second-opinion` plugin. The Gemini route changed a lot: Google retired Gemini CLI for free, AI Pro and Ultra users on **2026-06-18**, and its successor is the Antigravity CLI (`agy`). Many Gemini-CLI wrappers are now stale or have switched to `agy`.

### Cited Findings
**Method note.** Star counts, last-push dates, license IDs and archived status for every GitHub repo below come from the GitHub search API (`gh api search/repositories` with `repo:` qualifiers), queried on 2026-11-29. README facts come from each repo's README at `raw.githubusercontent.com/<repo>/HEAD/README.md`, fetched the same day. The github.com HTML pages themselves could not be opened from this session (HTTP 403 through the proxy), so old-name redirects were not tested directly.

#### A. Vendor-official Claude Code plugins
**openai/codex-plugin-cc**: https://github.com/openai/codex-plugin-cc
- Maintainer: OpenAI (`openai` org). About 35,529 stars, last push 2026-07-08, Apache-2.0. Description: "Use Codex from Claude Code to review code or delegate tasks." — [GitHub](https://github.com/openai/codex-plugin-cc)
- Commands: `/codex:review` is a normal read-only review. It is not steerable, takes `--base <ref>` for branch review, and supports `--wait` and `--background`. `/codex:adversarial-review` is a "steerable challenge review" that accepts focus text, e.g. `--base main challenge whether this was the right caching and retry design`. `/codex:rescue` delegates via a `codex:codex-rescue` subagent and supports `--model`, `--effort`, `--resume` and `--fresh`. The other commands are `/codex:transfer`, `/codex:status`, `/codex:result`, `/codex:cancel` and `/codex:setup`. — [README](https://github.com/openai/codex-plugin-cc)
- Optional "review gate" (`/codex:setup --enable-review-gate`): "the plugin uses a `Stop` hook to run a targeted Codex review based on Claude's response. If that review finds issues, the stop is blocked so Claude can address them first." The README warns that it "can create a long-running Claude/Codex loop and may drain usage limits quickly." — [README](https://github.com/openai/codex-plugin-cc)
- Requirements and cost: "ChatGPT subscription (incl. Free) or OpenAI API key. Usage will contribute to your Codex usage limits." Needs Node.js 18.18 or later. — [README](https://github.com/openai/codex-plugin-cc)
- Install: `/plugin marketplace add openai/codex-plugin-cc`, then `/plugin install codex@openai-codex`, then `/codex:setup`. Setup can install `npm install -g @openai/codex`; then run `codex login`. — [README](https://github.com/openai/codex-plugin-cc)
- Surface: Claude Code (plugin system).

**xai-org/grok-build-plugin-cc**: https://github.com/xai-org/grok-build-plugin-cc
- Maintainer: `xai-org` (xAI's GitHub org). About 296 stars, last push 2026-11-07, Apache-2.0. — [GitHub](https://github.com/xai-org/grok-build-plugin-cc)
- "Bridge Grok Build into Claude Code for review, critique, delegation, and session import." Commands: `/grok-build:check`; `/grok-build:review`, a read-only review of local git state (`--base main`, `--model grok-build --effort high`); `/grok-build:critique`, a design/risk critique with structured JSON output; `/grok-build:delegate`, which runs through the `grok-build:grok-delegate` subagent. — [README](https://github.com/xai-org/grok-build-plugin-cc)
- Requirements: Node.js 18.18 or later, the Grok Build CLI (`grok`) on PATH, and a logged-in Grok CLI session (`grok models` succeeds). Install: `/plugin marketplace add xai-org/grok-build-plugin-cc`, then `/plugin install grok-build@xai-grok-build`. — [README](https://github.com/xai-org/grok-build-plugin-cc)

#### B. Multi-provider MCP servers and CLIs
**BeehiveInnovations/pal-mcp-server (formerly "Zen MCP Server")**: https://github.com/BeehiveInnovations/pal-mcp-server
- About 11,868 stars, last push 2026-11-23. GitHub shows the license as NOASSERTION, but the LICENSE file is Apache License 2.0. — [GitHub](https://github.com/BeehiveInnovations/pal-mcp-server), [LICENSE](https://raw.githubusercontent.com/BeehiveInnovations/pal-mcp-server/HEAD/LICENSE)
- Rename: "PAL MCP was previously called Zen MCP. We renamed to avoid confusion with another similarly named product and to better reflect our role as a Provider Abstraction Layer. The software and workflows are the same." Existing users must re-run `run-server.sh` and change `ZEN` names in `.env` to `PAL`. — [docs/name-change.md](https://raw.githubusercontent.com/BeehiveInnovations/pal-mcp-server/HEAD/docs/name-change.md)
- Rename date: the CHANGELOG entry for **v9.4.2 (2025-12-04)** reads "Rebranding, see docs/name-change.md for details". The newest CHANGELOG entry is v9.8.2 (2025-12-15), although commits continue to 2026-11-23. — [CHANGELOG](https://raw.githubusercontent.com/BeehiveInnovations/pal-mcp-server/HEAD/CHANGELOG.md)
- GitHub search no longer returns `BeehiveInnovations/zen-mcp-server`; it returns `pal-mcp-server`. Forks that keep the old Zen name also show up in search, e.g. `github.com/jray2123/zen-mcp-server` and `github.com/yiwenlu66/zen-mcp-server`. These were not verified via the API, so check that you install from BeehiveInnovations. — [search result listing](https://mcpservers.org/servers/jray2123/zen-mcp-server)
- Providers: Gemini, OpenAI, Anthropic, Grok, Azure, Ollama, OpenRouter, DIAL, and on-device models. The repo description targets "Claude Code / GeminiCLI / CodexCLI". — [README](https://github.com/BeehiveInnovations/pal-mcp-server)
- Tools enabled by default: `chat`, `thinkdeep`, `planner`, `consensus` ("expert opinions from multiple AI models with stance steering"), `codereview`, `precommit`, `debug`, `challenge` ("Prevent 'You're absolutely right!' responses with critical analysis"), `apilookup` and `clink`. Disabled by default because tool descriptions "consume valuable context window space": analyze, refactor, testgen, secaudit, docgen and tracer (controlled with `DISABLED_TOOLS`). — [README](https://github.com/BeehiveInnovations/pal-mcp-server)
- `clink` (CLI + Link): "Claude Code can spawn Codex subagents, Codex can spawn Gemini CLI subagents". It supports role presets (`planner`, `codereviewer`) and passes context between tools. Example prompt: "Use consensus with gpt-5 and gemini-pro to decide … Continue with clink gemini - implement the recommended feature". — [README](https://github.com/BeehiveInnovations/pal-mcp-server)
- Install, Option A: `git clone https://github.com/BeehiveInnovations/pal-mcp-server.git && cd pal-mcp-server && ./run-server.sh`. The script "Auto-configures Claude Desktop, Claude Code, Gemini CLI, Codex CLI, Qwen CLI" and takes API keys from the system environment or `.env`. Option B is a uvx JSON block for `~/.claude/settings.json` or `.mcp.json` that runs `uvx --from git+https://github.com/BeehiveInnovations/pal-mcp-server.git pal-mcp-server`, with env vars such as `GEMINI_API_KEY`, `OPENAI_API_KEY`, `OPENROUTER_API_KEY`, `DISABLED_TOOLS` and `DEFAULT_MODEL: auto`. Surfaces: Claude Code and Claude Desktop, plus the Gemini, Codex and Qwen CLIs. — [README](https://github.com/BeehiveInnovations/pal-mcp-server)

**raine/consult-llm (formerly `consult-llm-mcp`)**: https://github.com/raine/consult-llm
- About 151 stars, last push 2026-11-10, MIT. Description: "Get a second opinion from another AI model." — [GitHub](https://github.com/raine/consult-llm)
- "This project previously used MCP as its transport layer". The README has a "Migrating from MCP" guide for users of the `consult-llm-mcp` npm package (`npm uninstall -g consult-llm-mcp`). The tool is now a CLI that agents call through installed skills, in Claude Code, Codex, OpenCode and Pi. — [README](https://github.com/raine/consult-llm)
- Changelog, **v3.0.0 (2026-04-26)**: "Migrated from MCP server to standalone CLI … The MCP server, rmcp runtime, and npm packaging have been removed. Skills have been rewritten to invoke the CLI instead of the MCP tool. Package renamed from `consult-llm-mcp` to `consult-llm`". The latest release is v3.0.40 (2026-11-10). A later v3.0.x release (between 2026-04-26 and 2026-10-07) lets Claude CLI profiles "authenticate through Claude.ai subscriptions using the CLI's normal authentication state". — [CHANGELOG](https://raw.githubusercontent.com/raine/consult-llm/HEAD/CHANGELOG.md)
- Backends:
  - `api`: direct calls with an API key, e.g. `GEMINI_API_KEY`, `DEEPSEEK_API_KEY`, `XAI_API_KEY`, `ZAI_API_TOKEN`, `OPENROUTER_API_KEY`.
  - CLI backends that "use existing subscriptions … without API keys": Gemini CLI, Codex CLI, Grok CLI, Cursor CLI, OpenCode, Pi, and Claude CLI profiles.
  - Kimi through an OpenAI-compatible gateway.
  
  The README lists current models such as "GPT-6 Astra, Gemini 3.8 Flash, Claude Opus 5.5, DeepSeek V4 Pro, MiniMax M2.7, Grok 4.7, and GLM 5.2", plus any `openrouter/*` model. These are README claims. — [README](https://github.com/raine/consult-llm)
- Install: `brew install raine/consult-llm/consult-llm` (or the curl install script), then `consult-llm install-skills`. `consult-llm doctor` checks keys and binaries. The README shows Claude consulting Gemini and Codex in parallel and comparing their answers. — [README](https://github.com/raine/consult-llm)

**jamubc/gemini-mcp-tool**: https://github.com/jamubc/gemini-mcp-tool
- About 2,313 stars, last push 2026-11-15. **License caveat:** GitHub shows NOASSERTION and the README badge says MIT, but the LICENSE file is "MIT License (Non-Commercial)". It grants rights "for non-commercial purposes only" and states "Commercial use of this software is prohibited without prior written permission from the copyright holder." Business or client use needs the author's permission. — [GitHub](https://github.com/jamubc/gemini-mcp-tool), [LICENSE](https://raw.githubusercontent.com/jamubc/gemini-mcp-tool/HEAD/LICENSE)
- Install: `claude mcp add gemini-cli -- npx -y gemini-mcp-tool`. It also supports Claude Desktop JSON config and `claude mcp add-from-claude-desktop`. Tools include `ask-gemini` and Gemini sandbox mode. — [README](https://github.com/jamubc/gemini-mcp-tool)
- From 2026-06-18 it switches automatically to the Antigravity CLI (`agy`) backend, because Gemini CLI was retired for free, AI Pro and Ultra users. The README says the `agy` backend "is **experimental**: print mode is Gemini 3.5 Flash-only … tool execution isn't sandboxed in `-p`". Enterprise, Standard-license and paid-API-key users can keep the Gemini CLI backend with `GEMINI_MCP_BACKEND=gemini`. Users on affected tiers install `agy` with `curl -fsSL https://antigravity.google/cli/install.sh | bash` and sign in once. — [README](https://github.com/jamubc/gemini-mcp-tool)

**Gemini CLI retirement, which affects every "Gemini CLI as MCP server" setup**
- `google-gemini/gemini-cli`: about 109,376 stars, Apache-2.0, still pushed on 2026-11-29. — [GitHub](https://github.com/google-gemini/gemini-cli)
- Google announced on 2026-05-19 that on June 18, 2026, Gemini CLI and the Gemini Code Assist IDE extensions would stop serving requests for Google AI Pro, Ultra and free-tier users. Enterprise and Standard license holders keep access, and Gemini CLI "will remain accessible via paid Gemini and Gemini Enterprise Agent Platform API keys". The successor, Antigravity CLI, keeps Agent Skills, Hooks, Subagents and Extensions (now called "Antigravity plugins"), without 1:1 feature parity. — [Google Developers Blog](https://developers.googleblog.com/an-important-update-transitioning-gemini-cli-to-antigravity-cli/), [The Register, 2026-05-20](https://www.theregister.com/ai-ml/2026/05/20/bye-bye-gemini-cli-google-nudges-devs-toward-antigravity/5243605), [9to5Google, 2026-06-17](https://9to5google.com/2026/06/17/gemini-cli-code-assist-shutting-down/)
- Gemini Code Assist for GitHub stopped accepting new installations from June 18. — [The Register](https://www.theregister.com/ai-ml/2026/05/20/bye-bye-gemini-cli-google-nudges-devs-toward-antigravity/5243605), [Virtualization Review](https://virtualizationreview.com/articles/2026/05/19/google-moves-gemini-cli-into-antigravity-cli-as-agent-platform-expands.aspx)
- Other Gemini wrappers:
  - `GuDaStudio/geminimcp` wraps Gemini CLI as MCP: 288 stars, no license detected, last push 2025-12-16, so stale and pre-retirement. — [GitHub](https://github.com/GuDaStudio/geminimcp)
  - `RLabs-Inc/gemini-mcp`: 226 stars, MIT, last push 2026-07-08. — [GitHub](https://github.com/RLabs-Inc/gemini-mcp)
  - `aliargun/mcp-server-gemini` (Gemini API): 265 stars, MIT, last push 2025-07-14, so stale. — [GitHub](https://github.com/aliargun/mcp-server-gemini)
  - `cmdaltctr/claude-gemini-mcp-slim` is **ARCHIVED**. — [GitHub](https://github.com/cmdaltctr/claude-gemini-mcp-slim)
- Antigravity-based Claude Code plugins:
  - `simplybychris/antigravity-plugin-cc`: 95 stars, MIT, last push 2026-11-06. "Use Google Antigravity CLI (agy) from inside Claude Code — delegate tasks, run quick prompts…" — [GitHub](https://github.com/simplybychris/antigravity-plugin-cc)
  - `thepushkarp/cc-gemini-plugin`: 76 stars, no license, last push 2026-11-28. "Agy CLI integration (prev gemini cli) for Claude Code and Codex". — [GitHub](https://github.com/thepushkarp/cc-gemini-plugin)

**Codex CLI as an MCP server (official), plus community bridges**
- `openai/codex`: about 136,783 stars, Apache-2.0, pushed 2026-11-29. — [GitHub](https://github.com/openai/codex)
- Official command: OpenAI's "Use Codex with the Agents SDK" guide starts Codex as an MCP server with `codex mcp-server`. This was seen via search; developers.openai.com is not reachable from this session. A Tessl registry page for the npm package lists `codex mcp serve` instead, so check `codex --help`. — [OpenAI guide](https://developers.openai.com/codex/guides/agents-sdk), [Tessl](https://tessl.io/registry/tessl/npm-openai--codex/files/docs/mcp-management.md)
- A docs mirror warns that the server can run code and modify files for connected clients, so only connect trusted clients. Run `codex login` before starting it. — [Mintlify mirror of Codex docs](https://mintlify.com/openai/codex/cli/mcp-server)
- `tuannvm/codex-mcp-server`: about 649 stars, last push 2026-05-25, no license file detected (the README badge points to npm). Install with `claude mcp add codex-cli -- npx -y codex-mcp-server`. It has a `review` tool for "uncommitted changes, branches, or commits" and one-click install for VS Code and Cursor. — [GitHub/README](https://github.com/tuannvm/codex-mcp-server)
- `GuDaStudio/codexmcp`: about 2,001 stars, MIT, last push 2026-01-13. The README is in Chinese and claims session persistence, parallel execution and reasoning tracing that the official Codex MCP lacks. It casts Claude Code as the architect and Codex as the implementer, bug-finder and code reviewer. — [GitHub/README](https://github.com/GuDaStudio/codexmcp)

**OpenRouter-based MCPs (hundreds of models behind one key)**
- `stabgan/openrouter-mcp-multimodal`: 105 stars, Apache-2.0, pushed 2026-11-29. "One install · 21 tools · 300+ OpenRouter models", with suffixes `:nitro/:floor/:free/:online/:exacto`. Needs `OPENROUTER_API_KEY`; "free tier works". — [GitHub/README](https://github.com/stabgan/openrouter-mcp-multimodal)
- `th3nolo/openrouter-mcp`: 14 stars, MIT, last push 2026-10-31. "Stateless MCP server and CLI for OpenRouter … use any OpenRouter model from Claude C[ode]". — [GitHub](https://github.com/th3nolo/openrouter-mcp)
- `disler/just-prompt` (IndyDevDan): 735 stars, no license detected, last push 2025-08-10, so stale. Its `ceo_and_board` tool sends "a prompt to multiple 'board member' models and have a 'CEO' model make a decision". — [GitHub/README](https://github.com/disler/just-prompt)
- `YuChenSSR/multi-ai-advisor-mcp`: 88 stars, MIT, last push 2025-04-02, so stale. "council of models for decision". — [GitHub](https://github.com/YuChenSSR/multi-ai-advisor-mcp)

**Grok, DeepSeek, Kimi, Qwen and GLM**
- `GuDaStudio/GrokSearch`: 1,845 stars, MIT, last push 2026-03-09. Grok handles AI web search and Tavily (with Firecrawl fallback) handles fetch and map, as an MCP server for Claude Code. It is a search add-on, not a reviewer. — [GitHub/README](https://github.com/GuDaStudio/GrokSearch)
- `DMontgomery40/deepseek-mcp-server`: 367 stars, MIT, last push 2026-10-30. It is badged as listed in the official MCP Registry and covers "DeepSeek V4.1 Flash and V4 Pro APIs": chat, Responses API, FIM, Files API and `list_models`. — [GitHub/README](https://github.com/DMontgomery40/deepseek-mcp-server)
- Small delegator MCPs:
  - `arizen-dev/deepseek-mcp`: 56 stars, MIT. "DeepSeek as a cheap supervised worker for Claude Code, Codex". — [GitHub](https://github.com/arizen-dev/deepseek-mcp)
  - `fjgbue/claude-delegator-deepseek-mcp`: 52 stars, MIT. Delegates to "DeepSeek, Kimi, GLM, Qwen, Grok, or any O[penAI-compatible]". — [GitHub](https://github.com/fjgbue/claude-delegator-deepseek-mcp)

#### C. "Second opinion" skills and plugin bundles
- **trailofbits/skills, plugin `second-opinion`**: repo about 8,489 stars, CC-BY-SA-4.0, last push 2026-11-27. — [GitHub](https://github.com/trailofbits/skills)
  - It gets "an independent review of uncommitted changes, a branch diff, or a commit using OpenAI Codex or Google Antigravity", with Gemini CLI where the account still supports it.
  - "This skill produces findings; it does not apply fixes". It can run both providers for comparison.
  - Install: `/plugin marketplace add trailofbits/skills`, then `/plugin install second-opinion@trailofbits`. Allowed tools are limited to Bash, Read, Glob, Grep and AskUserQuestion. — [plugin README](https://raw.githubusercontent.com/trailofbits/skills/HEAD/plugins/second-opinion/README.md), [SKILL.md](https://raw.githubusercontent.com/trailofbits/skills/HEAD/plugins/second-opinion/skills/second-opinion/SKILL.md)
- **garrytan/gstack**: about 143,018 stars, MIT, pushed 2026-11-29. It is a Claude Code "virtual engineering team" (`/review`, `/autoplan`, `/gstack-ship`). — [GitHub/README](https://github.com/garrytan/gstack)
  - Install: `git clone --single-branch --depth 1 https://github.com/garrytan/gstack.git ~/.claude/skills/gstack && cd ~/.claude/skills/gstack && ./setup`. Requires Claude Code, Git and Bun v1.4.2+. Claude Code support is "full"; Codex CLI, OpenCode, Cursor, Copilot CLI, Antigravity CLI and Gemini CLI are "experimental" hosts. — [README](https://github.com/garrytan/gstack)
  - Cross-model part: "Outside reviews require the selected CLI to be installed and authenticated: Claude Code when using gstack in Codex, or Codex on other harnesses". External harnesses expose these as `/gstack-claude-code` and `/gstack-codex`. — [docs/hosts.md](https://raw.githubusercontent.com/garrytan/gstack/HEAD/docs/hosts.md)
  - Its own November 2026 test found "Claude Opus 5.5 fixed 58 with gstack installed and 61 of 99 without it … So gstack gave no gain". — [README](https://github.com/garrytan/gstack)
- **chaseai-yt/claudex-loop**: about 3,636 stars; the README badge says MIT and GitHub shows NOASSERTION; last push 2026-10-14. Skills `codex-review`, `codex-build` and `claudex-route` provide "four-phase plan hardening (recon, interrogate, Codex adversarial review, cross-mo[del]…)". "Both CLIs must be installed and authenticated … no … separate API keys are required." — [GitHub/README](https://github.com/chaseai-yt/claudex-loop)
- **greenpolo/cc-multi-cli-plugin**: 197 stars, Apache-2.0, pushed 2026-11-28. It brings OpenAI (ChatGPT/Codex), Cursor, OpenCode Zen, Antigravity and Grok models into one Claude Code session through the `/model` picker and provider workers started from the Agent tool. Needs Node 24.12 or later. Install: `/plugin marketplace add greenpolo/cc-multi-cli-plugin`, then `/plugin install multi-openai@cc-multi-cli-plugin`. — [GitHub/README](https://github.com/greenpolo/cc-multi-cli-plugin)
- **Reverse-direction bridges:**
  - `sendbird/cc-plugin-codex` (236 stars, Apache-2.0) lets Codex use Claude Code and Claude models. — [GitHub](https://github.com/sendbird/cc-plugin-codex)
  - `tasict/opencode-plugin-cc` has 40 stars. — [GitHub](https://github.com/tasict/opencode-plugin-cc)
  - `steipete/claude-code-mcp` ("Claude Code as one-shot MCP server") is **ARCHIVED**; last push 2026-05-15. — [GitHub](https://github.com/steipete/claude-code-mcp)
- **Discovery lists:**
  - `anthropics/claude-plugins-official` (48,664 stars), the official Anthropic-managed plugin directory. — [GitHub](https://github.com/anthropics/claude-plugins-official)
  - `punkpeye/awesome-mcp-servers` (98,648 stars). — [GitHub](https://github.com/punkpeye/awesome-mcp-servers)
  - `hesreallyhim/awesome-claude-code` (59,050 stars). — [GitHub](https://github.com/hesreallyhim/awesome-claude-code)
  - `VoltAgent/awesome-agent-skills` (37,642 stars). — [GitHub](https://github.com/VoltAgent/awesome-agent-skills)

### Inferences
- **Best picks by situation:**
  1. Claude Code users with any ChatGPT plan should start with `openai/codex-plugin-cc`. It is official, by far the most popular, has read-only and adversarial review modes, and needs no extra API billing.
  2. Users who want true multi-model consensus across Gemini, OpenAI, Grok, OpenRouter and local models from any MCP client should use PAL MCP.
  3. Users who want a minimal, subscription-reusing second opinion across many vendors should use `raine/consult-llm` or Trail of Bits' `second-opinion`. Trail of Bits is a security firm, which is a plus for trust.
  4. Grok users can try xAI's plugin, which is young.
- **Maintenance:** PAL, consult-llm (v3.0.40 on 2026-11-10), the Trail of Bits skills, the xAI plugin, gemini-mcp-tool and cc-multi-cli-plugin all had commits in November 2026. PAL's formal release notes stop at v9.8.2 (2025-12-15). `codex-plugin-cc` last changed on 2026-07-08, which may mean it is stable or slowing down; check releases before relying on it. just-prompt, multi-ai-advisor-mcp, aliargun/mcp-server-gemini, GuDaStudio/geminimcp and tuannvm (May 2026) are stale.
- **Billing model matters.**
  - The plugin and CLI routes reuse subscriptions and run into usage limits: Codex plugin, consult-llm CLI backends, Trail of Bits, claudex-loop and gstack.
  - The MCP and API routes bill per token on every consult: PAL, OpenRouter MCPs and DeepSeek MCPs.
  - A consensus call across 3 models costs at least 3 extra model calls, and more once Claude's own tokens for reading the replies are counted.
- **Claude Desktop:** the documented route in these READMEs is an MCP server (PAL, gemini-mcp-tool, `codex mcp-server`). The `/plugin` commands are Claude Code-specific.
- **Privacy (DACH/DSGVO):** every second opinion sends code and prompts to another processor (OpenAI, Google, xAI, DeepSeek, or OpenRouter and its upstream providers). For client code, check data-processing terms and training opt-outs per provider before enabling auto-review loops.
- **Gemini via CLI is fragile in 2026.** For a Gemini second opinion, a paid Gemini API key through PAL or consult-llm is more robust than wrappers around the retired consumer Gemini CLI or the experimental `agy`.

### Gaps
- PAL's CHANGELOG has no entry after v9.8.2 (2025-12-15), although commits continue to 2026-11-23. Whether 2026 brought meaningful changes or only maintenance was not reviewed; the GitHub commit history was not accessible from this session.
- Grok Build pricing and subscription requirements: not stated in the README excerpt.
- Whether Gemini CLI or Antigravity CLI has a *native* MCP-server mode: no evidence found. Gemini CLI appears to be an MCP client only, and wrappers fill the gap.
- The exact current Codex subcommand (`codex mcp-server` vs. `codex mcp serve`): OpenAI's docs could not be fetched directly because developers.openai.com is outside this session's allowed network.
- Reddit and other first-hand user reviews of PAL/Zen: search returned only docs and mirrors.
- Kimi (Moonshot) and Qwen (Alibaba) have no dedicated, popular second-opinion MCP verified here. They are reachable via OpenRouter, consult-llm (Kimi via an OpenAI-compatible gateway) and claude-code-router.

## 2. Multi-model council, debate and mixture-of-agents frameworks: any with good results?

### Takeaway
`karpathy/llm-council` (about 27k stars) popularized a three-step pattern: independent answers, then anonymized peer ranking, then a chairman synthesis. It is an unsupported, "99% vibe coded" weekend hack from November 2025 that runs through OpenRouter. The popular Claude Code "LLM council" skills mostly simulate five advisors with Claude itself, so they are not cross-model. True cross-model councils inside Claude are PAL's `consensus`, `gcpdev/llm-council-skill` and just-prompt's `ceo_and_board`. The academic reference code (MAD, Du et al., Together MoA) is stale but citable. No council framework has independent evidence of consistently better results.

### Cited Findings
- **karpathy/llm-council**: https://github.com/karpathy/llm-council. About 27,130 stars, **no license**, last push 2025-11-22. — [GitHub](https://github.com/karpathy/llm-council)
  - Stage 1 sends the query to all LLMs separately. In stage 2, "LLM identities are anonymized so that the LLM can't play favorites" while they rank each other's answers. In stage 3, a Chairman LLM compiles the final answer. — [README](https://github.com/karpathy/llm-council)
  - Default council: `openai/gpt-5.1`, `google/gemini-3-pro-preview`, `anthropic/claude-sonnet-4.5`, `x-ai/grok-4`. Chairman: `google/gemini-3-pro-preview`. Needs `OPENROUTER_API_KEY` and purchased OpenRouter credits. Setup: `uv sync`, `cd frontend && npm install`, `./start.sh`. — [README](https://github.com/karpathy/llm-council)
  - Karpathy writes: "This project was 99% vibe coded as a fun Saturday hack … I'm not going to support it in any way … I don't intend to improve it." — [README](https://github.com/karpathy/llm-council)
  - Karpathy reported that "Quite often, the models are surprisingly willing to select another LLM's response as superior to their own". He also found GPT-5.1 verbose and personally preferred Gemini, so his judgment differed from the council's. — [VentureBeat (via search)](https://venturebeat.com/ai/a-weekend-vibe-code-hack-by-andrej-karpathy-quietly-sketches-the-missing)
- **Claude Code "council" skills:**
  - `aiwithremy/claude-skills-llm-council`: about 3,329 stars, no license, last push 2026-04-26. "Claude spins up 5 different advisors" who review each other, then a chairman synthesizes. Works in Claude Code and Claude Cowork. — [GitHub/README](https://github.com/aiwithremy/claude-skills-llm-council)
  - `tenfoldmarc/llm-council-skill`: 1,108 stars, no license. "Spawns 5 advisors in parallel, each with a different thinking style … Anonymizes their responses and runs a peer review". — [GitHub/README](https://github.com/tenfoldmarc/llm-council-skill)
  - Neither README excerpt mentions calling other vendors' models.
  - `gcpdev/llm-council-skill` (516 stars, MIT, last push 2026-01-08) is genuinely cross-model. It queries ChatGPT and Gemini with your own OpenAI and Gemini API keys before presenting a plan; the default OpenAI model is `gpt-5-nano-2025-08-07`, chosen as "highly cost-effective". — [GitHub/README](https://github.com/gcpdev/llm-council-skill)
- **machine-theory/lm-council**: 325 stars, no license, last push 2025-07-20. Install with `pip install lm-council`. It is the code archive of a research paper on LLMs deciding "by consensus, who among them is the best". — [GitHub/README](https://github.com/machine-theory/lm-council)
- **Research reference implementations, all low activity:**
  - `togethercomputer/MoA`: 2,996 stars, Apache-2.0, last push 2025-01-07. "Together Mixture-Of-Agents (MoA) – 65.1% on AlpacaEval with OSS models". Paper: arXiv 2406.04692. — [GitHub](https://github.com/togethercomputer/MoA), [arXiv link from README](https://arxiv.org/abs/2406.04692)
  - `composable-models/llm_multiagent_debate`: 561 stars, no license, last push 2025-04-24. "ICML 2024: Improving Factuality and Reasoning in Language Models through Multiagent Debate". Paper: arXiv 2305.14325. — [GitHub](https://github.com/composable-models/llm_multiagent_debate), [arXiv](https://arxiv.org/abs/2305.14325)
  - `Skytliang/Multi-Agents-Debate` (MAD): 627 stars, GPL-3.0, last push 2025-12-16. — [GitHub](https://github.com/Skytliang/Multi-Agents-Debate)
- **Newer or smaller MoA and council projects:**
  - `retomeier/MoMoA` ("Mixture of Mixture of Agents"): 119 stars, Apache-2.0, last push 2026-09-16. — [GitHub](https://github.com/retomeier/MoMoA)
  - `drivelineresearch/moa-x` ("utilizing the MoA framework in agentic coding tools"): 32 stars, MIT, last push 2026-11-10. — [GitHub](https://github.com/drivelineresearch/moa-x)
  - `skapadia3214/groq-moa`: 932 stars, last push 2024-08-09, so stale. — [GitHub](https://github.com/skapadia3214/groq-moa)
  - `looptroop-ai/LoopTroop` ("LLM-council planning"): 182 stars, MIT. — [GitHub](https://github.com/looptroop-ai/LoopTroop)
  - `the-open-engine/zeroshot`: 2,251 stars, MIT. A multi-agent graph harness for Claude Code and Codex with separate review agents; install with `npm install -g @the-open-engine-company/zeroshot`. — [GitHub/README](https://github.com/the-open-engine/zeroshot)
  - `danielrosehill/LLM-Council-V3` appeared in search only and was not verified via the API. — [search hit](https://github.com/danielrosehill/LLM-Council-V3)
- **Evidence on debate.** "Stop Overvaluing Multi-Agent Debate" (first titled "If Multi-Agent Debate is the Answer, What is the Question?") evaluated 5 MAD methods on 9 benchmarks with 4 models. Debate "often fail[s] to outperform simple single-agent baselines such as Chain-of-Thought and Self-Consistency", and the gap is worse at equal call or token budget. It calls **model heterogeneity** "a universal antidote" that consistently improves MAD. — [arXiv 2502.08788](https://arxiv.org/abs/2502.08788)
- **Contrary evidence.** "Talk Isn't Always Cheap" reports that debate can harm group performance, "particularly with heterogeneous LLM agents". — [arXiv 2509.05396](https://arxiv.org/html/2509.05396v2)
- A June 2026 preprint (ARMOR-MAD) proposes training-free heterogeneous debate with agreement-based control. Only the abstract was seen. — [arXiv 2606.13197](https://arxiv.org/html/2606.13197)

### Inferences
- **Cost.** An llm-council-style run with N models makes about 2N+1 calls: N answers, N reviews that each read all answers (long prompts), and 1 chairman. With 4 frontier models that is roughly 9 premium calls per question, so use councils for high-stakes decisions, not routine coding.
- **Persona councils are not cross-model.** The "5 advisors" skills inside Claude share Claude's blind spots. They give perspective diversity but not model diversity; cross-model value needs other vendors (see §6 on correlated errors).
- **Use llm-council as a template.** It has no license and no support, so it is not a dependency for production. Its anonymized peer-review step is the design element worth copying.

### Gaps
- No independent benchmark of llm-council, of the Claude council skills, or of PAL `consensus` quality was found.
- No Hacker News thread on llm-council surfaced in search. Reddit threads could not be retrieved, because search returned blogs instead and the web-search budget was then exhausted.
- These classic papers could not be re-verified in this session (arxiv.org unreachable, search budget used up), so the writer should verify before citing: Liang et al. MAD (arXiv 2305.19118), Self-MoA / "Rethinking Mixture-of-Agents" (arXiv 2502.00674, reported to find that mixing different LLMs can underperform repeated sampling from the best one), ReConcile (arXiv 2309.13007), and "Should we be going MAD?" (arXiv 2311.17371).

## 3. Cross-model automated code review: GitHub Actions and bots combining Claude with other models, and "adversarial review" workflows

### Takeaway
A practical cross-vendor PR review stack can be built entirely from official, actively maintained GitHub Actions. You run `anthropics/claude-code-action`, `openai/codex-action` and `google-github-actions/run-gemini-cli` on the same PR, or use the model-agnostic **PR-Agent**, now community-owned at `The-PR-Agent/pr-agent` after Qodo donated it. Inside Claude Code, the "Codex reviews Claude's code" pattern is now first-class through OpenAI's `/codex:adversarial-review` and its Stop-hook review gate. Anthropic's own Code Review (March 2026) is multi-agent but single-vendor.

### Cited Findings
- **anthropics/claude-code-action**: 10,131 stars, MIT, last push 2026-11-25. — [GitHub](https://github.com/anthropics/claude-code-action)
- **openai/codex-action**: 1,315 stars, Apache-2.0, last push 2026-11-18. — [GitHub](https://github.com/openai/codex-action)
  - Runs Codex in GitHub Actions; "Users must provide an API key … (for example, `OPENAI_API_KEY` … or `AZURE_OPENAI_API_KEY`)".
  - Example PR-review workflow: `uses: openai/codex-action@v1` with `openai-api-key: ${{ secrets.OPENAI_API_KEY }}` and a `prompt`.
  - The README notes that "Codex cloud offers a powerful code review tool" as an alternative. — [README](https://github.com/openai/codex-action)
- **google-github-actions/run-gemini-cli**: 2,136 stars, Apache-2.0, last push 2026-11-19. — [GitHub](https://github.com/google-github-actions/run-gemini-cli)
  - Runs PR reviews and issue triage, triggered automatically or by comments such as `@gemini-cli /review` and `@gemini-cli /triage`.
  - Uses a `GEMINI_API_KEY` repo secret, or Vertex AI. — [README](https://github.com/google-github-actions/run-gemini-cli)
- **The-PR-Agent/pr-agent (formerly `qodo-ai/pr-agent`, originally `Codium-ai/pr-agent`)**: 16,757 stars, MIT, pushed 2026-11-29. — [GitHub](https://github.com/The-PR-Agent/pr-agent)
  - "Qodo has donated PR-Agent to the open-source community … The project now lives in the PR-Agent org on GitHub, is fully community-owned". It is "a community-maintained legacy project of Qodo" and "not the Qodo free tier". — [README](https://github.com/The-PR-Agent/pr-agent)
  - Models: "OpenAI GPT, Anthropic Claude, Google Gemini, DeepSeek, Mistral, and any other model reachable through LiteLLM (Azure OpenAI, AWS Bedrock, Vertex AI, Databricks, OpenRouter, Ollama…)".
  - Install: as a GitHub Action (recommended) or with `pip install "pr-agent[github]"`. Also supports GitLab, Bitbucket and Azure DevOps. — [README](https://github.com/The-PR-Agent/pr-agent)
  - The old `qodo-ai/pr-agent` and `Codium-ai/pr-agent` paths no longer return results in GitHub search. Redirects could not be tested.
- **Anthropic Code Review for Claude Code**: launched March 2026 as a research preview for Team and Enterprise.
  - Several agents look for logic errors in parallel, others verify findings to filter false positives, and a final agent de-duplicates and ranks by severity. It does not approve PRs.
  - Anthropic says PRs with substantive review comments rose from 16% to 54%.
  - Average review time is about 20 minutes; billing is token-based and averages $15–25 per review. — [Claude blog](https://claude.com/blog/code-review), [InfoQ](https://infoq.com/news/2026/04/claude-code-review), [heise](https://heise.de/-11205497), [DevOps.com](https://devops.com/anthropic-code-review-dispatches-agent-teams-to-catch-the-bugs-that-skim-reads-miss/)
- **Adversarial review inside Claude Code:**
  - `/codex:adversarial-review` "can take extra focus text", e.g. `--background look for race conditions and question the chosen approach`.
  - The review gate automatically runs a Codex review whenever Claude tries to stop. — [codex-plugin-cc README](https://github.com/openai/codex-plugin-cc)
  - xAI's `/grok-build:critique` is a "design/risk critique". — [grok-build-plugin-cc README](https://github.com/xai-org/grok-build-plugin-cc)
  - claudex-loop includes a "Codex adversarial review" phase. — [claudex-loop](https://github.com/chaseai-yt/claudex-loop)
- **CodeRabbit:** `coderabbitai/ai-pr-reviewer`, CodeRabbit's old open-source action, returned no result in GitHub search, either by `repo:` qualifier or by name under user `coderabbitai`. It appears to be deleted, renamed or private; this could not be verified. — [GitHub search API, 2026-11-29](https://github.com/coderabbitai)

### Inferences
- **Recommended cheap cross-model CI setup.** Keep `claude-code-action` for implementation help. Add `codex-action` (OpenAI API key) and/or `run-gemini-cli` (Gemini API key) as independent read-only reviewers on the same PR, then have a human merge.
  - PR-Agent fits teams that want one self-hosted bot and can switch models via LiteLLM. Note LiteLLM's 2026 supply-chain incidents (§4); pin versions.
  - Each reviewer is a separate per-PR API cost, so limit runs to `ready_for_review` PRs or label triggers.
- **Gemini licensing in CI.** The Gemini Action uses an API key, so it should not be affected by the June 2026 consumer Gemini CLI retirement (Google says paid API keys keep access). Teams relying on consumer-tier Gemini Code Assist for GitHub lost it.

### Gaps
- CodeRabbit, Greptile and Qodo (commercial) model mixes, pricing and DACH data residency could not be verified in this session (search budget exhausted). They are SaaS, not GitHub-hosted open source.
- Official details of Codex cloud code review (`@codex review`, automatic reviews) could not be fetched, because developers.openai.com is not allowed in this session's network.
- There is no head-to-head study of false-positive rates for Claude vs. Codex vs. Gemini reviewers.

## 4. Routers and proxies (claude-code-router, LiteLLM, OpenRouter, claude-code-proxy): when are they useful for cross-checking, and what are the terms-of-service and cost caveats?

### Takeaway
Routers do not cross-check Claude. They *replace* the model behind the Claude Code harness, which is useful for A/B-running the same task with DeepSeek, Kimi, Qwen, GLM, Gemini or GPT inside the same tools. They are also the plumbing that council and review tools use: llm-council relies on OpenRouter and PR-Agent on LiteLLM. There are three main caveats:
- Anthropic's terms allow subscription OAuth only for Claude Code and Anthropic's own apps, so third-party harnesses and routers need API keys.
- LiteLLM's PyPI package was **compromised twice in 2026** (March and October).
- OpenRouter adds a credit-purchase fee and passes your data to upstream providers unless you enforce ZDR.

### Cited Findings
- **musistudio/claude-code-router (CCR)**: 38,409 stars, MIT, last push 2026-11-21. — [GitHub](https://github.com/musistudio/claude-code-router)
  - It is now "a local model gateway and control plane for coding agents" with a desktop app (v3.1.6). Supported clients: Claude Code, Claude Design, Codex, Grok CLI, Kimi CLI, Kilo Code, OpenCode, Pi, ZCode and WorkBuddy.
  - Providers: OpenAI Chat/Responses, Anthropic Messages, Gemini, OpenRouter, DeepSeek, SiliconFlow, Moonshot, Kimi Code, Mistral, Z.AI, Bailian (Alibaba) and custom compatible endpoints.
  - Install: `npm install -g @musistudio/claude-code-router@latest`, then `ccr ui`. — [README](https://github.com/musistudio/claude-code-router)
- **BerriAI/litellm**: 64,126 stars, pushed 2026-11-29. "The fastest, litest AI Gateway. Rust core with Python SDK. Call 100+ LLM APIs". The license is mixed: content under `litellm/enterprise/` is licensed separately (GitHub shows NOASSERTION). — [GitHub](https://github.com/BerriAI/litellm), [LICENSE](https://raw.githubusercontent.com/BerriAI/litellm/HEAD/LICENSE)
- **LiteLLM supply-chain incidents:**
  - **March 24, 2026**: malicious PyPI versions **1.82.7 and 1.82.8**, a credential stealer published after PyPI credentials were stolen through a poisoned Trivy GitHub Action in CI (TeamPCP campaign). Version 1.82.6 and earlier were safe. — [BleepingComputer](https://bleepingcomputer.com/news/security/popular-litellm-pypi-package-compromised-in-teampcp-supply-chain-attack), [JFrog](https://research.jfrog.com/post/litellm-compromised-teampcp/), [heise](https://heise.de/-11224139), [Snyk](https://snyk.io/articles/poisoned-security-scanner-backdooring-litellm)
  - **October 21, 2026**: a second malicious release, **1.107.0**, according to StepSecurity "in every compiled wheel" and in the official Docker images. PyPI quarantined it, and the attacker's tooling differed from March. — [StepSecurity](https://www.stepsecurity.io/blog/litellm-1-107-0-compromised-pypi-backdoored-wheels-credential-stealer), [OX Security](https://www.ox.security/blog/litellm-1-107-0-compromised-with-a-rat-infostealer/)
  - Only a few sources cover the October incident, and no official postmortem was found.
- **Claude Code proxies:**
  - `1rgs/claude-code-proxy`: 3,766 stars, no license, last push 2026-06-23. "Use Anthropic clients (like Claude Code) with Gemini, OpenAI, or direct Anthropic backends … all via LiteLLM". — [GitHub/README](https://github.com/1rgs/claude-code-proxy)
  - `fuergaosi233/claude-code-proxy`: 2,798 stars, MIT, last push 2026-03-12. Supports OpenAI, Azure, Ollama and any OpenAI-compatible API, with BIG/SMALL model mapping (`BIG_MODEL` defaults to `gpt-4o`). Usage: `ANTHROPIC_BASE_URL=http://localhost:8082 ANTHROPIC_API_KEY="any-value" claude`. — [GitHub/README](https://github.com/fuergaosi233/claude-code-proxy)
- **Anthropic terms (current docs page):**
  - "OAuth authentication is intended exclusively for purchasers of Claude Free, Pro, Max, Ultra, Team, and Enterprise subscription plans and is designed to support ordinary use of Claude Code and other native Anthropic applications."
  - "Developers building products or services that interact with Claude's capabilities, including those using the Agent SDK, should use API key authentication … Anthropic does not permit third-party developers to offer Claude.ai login into their own applications".
  - "Advertised usage limits for Pro, Max, and Ultra plans assume ordinary, individual usage of Claude Code and the Agent SDK."
  - Under the HIPAA configuration, "Claude Code routed through a third-party cloud provider or a gateway aren't covered". — [Claude Code legal & compliance](https://code.claude.com/docs/en/legal-and-compliance)
  - Timeline: Anthropic clarified the ban on third-party harnesses using Claude subscriptions on about 2026-02-19/20. — [The Register, 2026-02-20](https://www.theregister.com/2026/02/20/anthropic_clarifies_ban_third_party_claude_access)
  - Developer reports show third-party apps getting HTTP 400s saying they now draw from paid extra usage. — [anthropics/claude-code issue](https://github.com/anthropics/claude-code/issues/28089), [pi issue](https://github.com/earendil-works/pi/issues/3372)
- **OpenRouter:**
  - The pricing page states a fee on credit purchases of 5.5% (Standard) and 8% (Business). The FAQ mentions a separate 5% fee for usage above an allowance, so check the live page. — [OpenRouter pricing](https://openrouter.ai/pricing), [OpenRouter Business](https://openrouter.ai/business), [FAQ](https://openrouter.ai/docs/faq)
  - Zero Data Retention can be enforced globally, per model group or per request (`zdr: true`). The terms make the customer responsible for opting out of models that train on data. — [OpenRouter ZDR docs](https://openrouter.ai/docs/guides/privacy/zero-data-retention), [OpenRouter enterprise terms](https://openrouter.ai/terms-of-service-enterprise)
- **DACH privacy and DeepSeek:** On 2025-06-27, the Berlin data protection commissioner (Meike Kamp) reported the DeepSeek app to Apple and Google as illegal content under the DSA. The reason was unlawful transfer of German users' data to China under GDPR Art. 46(1), since there is no EU adequacy decision for China. — [BlnBDI press release (PDF)](https://www.datenschutz-berlin.de/fileadmin/user_upload/pdf/pressemitteilungen/2025/20250627-BlnBDI-Press-Release_DeepSeek.pdf), [heise](https://heise.de/-10462419), [netzpolitik.org](https://netzpolitik.org/2025/datenschutzbehoerde-greift-ein-deepseek-fliegt-aus-den-app-stores/)

### Inferences
- **When routers help cross-checking:**
  1. Run the same Claude Code task with a second model (via CCR profiles) and diff the results. This is cheap with DeepSeek, Kimi or GLM.
  2. Give council tools one key for many models (OpenRouter).
  3. Let self-hosted reviewers like PR-Agent switch vendors (LiteLLM).
  
  Routers do not help when you want Claude itself verified: then you need a second model *reviewing* Claude's output (plugins and MCPs in §1), not a model *replacing* Claude.
- **ToS-safe pattern:**
  - Pointing Claude Code at non-Anthropic models with *their* API keys through `ANTHROPIC_BASE_URL` does not involve a Claude subscription token.
  - Routing a Claude Pro/Max OAuth token through third-party tools or routers to reach Claude violates Anthropic's current terms. Use an Anthropic API key instead.
  - OpenAI's own plugin uses a ChatGPT login inside Claude Code, which is OpenAI's sanctioned path.
- **LiteLLM hygiene:** pin exact versions or hashes and avoid `latest` Docker tags. Rotate cloud and LLM keys if 1.82.7, 1.82.8 or 1.107.0 was ever installed.
- **DACH:** prefer EU-hosted or ZDR-enforced routes for client code. Treat direct DeepSeek API use, which processes data in China, as high-risk under GDPR. A Germany-based user can still use DeepSeek or Qwen open weights locally (e.g. via Ollama) for second opinions without data export.

### Gaps
- One unverified source reports a May 2026 Anthropic change that moved the Agent SDK, `claude -p` and GitHub Actions to a separate credit pool. The current legal page excerpt does not mention it.
- OpenAI's, Google's and xAI's terms on using their CLI subscriptions inside third-party harnesses were not checked (search budget exhausted).
- Current EU data-residency options of OpenRouter: the Business page says "Run inference in a region you choose", but details were not fetched.

## 5. Evaluation and backtesting of AI outputs (promptfoo, DeepEval, Inspect AI, OpenAI Evals, Langfuse, Braintrust, RAGAS, LLM-as-judge): how to use them to validate Claude's answers or agent pipelines, including reasoning behind trading strategies or business decisions?

### Takeaway
For systematically "backtesting" Claude, meaning a fixed case set re-run after every prompt, model or agent change:
- **promptfoo** is the most practical tool: MIT, about 27.8k stars, side-by-side model comparison, red teaming, CI, and providers for the Claude Agent SDK and the OpenAI Codex SDK. It has been **owned by OpenAI** since the March 2026 deal.
- **DeepEval** (pytest-style metrics with any judge model) and **Inspect AI** (UK AI Security Institute; rigorous agent evals) are the main neutral alternatives.
- **Langfuse** (acquired by ClickHouse in January 2026, still MIT core and self-hostable) is the GDPR-friendly choice for tracing production runs and LLM-as-judge scoring.
- OpenAI Evals has gone quiet.

For trading and forecast reasoning, LLM memorization creates look-ahead bias, so only post-cutoff data gives valid tests.

### Cited Findings
- **promptfoo/promptfoo**: 27,814 stars, MIT, pushed 2026-11-29. — [GitHub](https://github.com/promptfoo/promptfoo)
  - The README says "Promptfoo is now part of OpenAI. Promptfoo remains open source and MIT licensed." Install with `npm install -g promptfoo`, `brew install promptfoo`, `pip install promptfoo` or `npx promptfoo@latest`. Features: "Compare models side-by-side (OpenAI, Anthropic, Azure, Bedrock, Ollama…)", red teaming and vulnerability scanning, and CI/CD checks. — [README](https://github.com/promptfoo/promptfoo)
  - Provider docs `claude-agent-sdk.md` and `openai-codex-sdk.md` exist in the repo (HTTP 200 on 2026-11-29). — [claude-agent-sdk doc](https://raw.githubusercontent.com/promptfoo/promptfoo/HEAD/site/docs/providers/claude-agent-sdk.md), [openai-codex-sdk doc](https://raw.githubusercontent.com/promptfoo/promptfoo/HEAD/site/docs/providers/openai-codex-sdk.md)
  - OpenAI announced the acquisition on 2026-03-09 and plans to integrate it into OpenAI Frontier. It says it will keep improving the open-source project, and that Promptfoo is used by more than 25% of the Fortune 500. — [OpenAI](https://openai.com/index/openai-to-acquire-promptfoo/), [Promptfoo blog](https://www.promptfoo.dev/blog/promptfoo-joining-openai/), [TechCrunch](https://www.techcrunch.com/2026/03/09/openai-acquires-promptfoo-to-secure-its-ai-agents/)
- **confident-ai/deepeval**: 19,732 stars, Apache-2.0, pushed 2026-11-29. — [GitHub](https://github.com/confident-ai/deepeval)
  - "Similar to Pytest but specialized for unit testing LLM apps". Metrics are "powered by ANY LLM of your choice, statistical methods, or NLP models that run locally". It evaluates "complete AI agent trajectories" and individual steps (tool use, retrieval, sub-agent handoffs).
  - The README also promotes "JevEval", scored by "Jev, a System One model", which is a vendor-specific judge. — [README](https://github.com/confident-ai/deepeval)
- **UKGovernmentBEIS/inspect_ai**: 3,366 stars, MIT, pushed 2026-11-29. "A framework for large language model evaluations created by the UK AI Security Institute". Docs, including an `llms.txt` for coding agents, are at inspect.aisi.org.uk. — [GitHub/README](https://github.com/UKGovernmentBEIS/inspect_ai)
  - The companion `UKGovernmentBEIS/inspect_evals` collection has 762 stars, MIT, pushed 2026-11-29. — [GitHub](https://github.com/UKGovernmentBEIS/inspect_evals)
- **OpenAI's eval repos have low activity:**
  - `openai/evals`: 19,820 stars, last push **2026-04-14**; GitHub shows the license as NOASSERTION. — [GitHub](https://github.com/openai/evals)
  - `openai/simple-evals`: 4,715 stars, MIT, last push 2026-04-22. — [GitHub](https://github.com/openai/simple-evals)
- **langfuse/langfuse**: 37,980 stars, pushed 2026-11-29. Description: "Open source AI engineering platform: AI Gateway, agent observability, evals, and prompt/skill management". — [GitHub](https://github.com/langfuse/langfuse)
  - The LICENSE reads "Copyright (c) 2023-2026 ClickHouse, Inc. Portions of this software are licensed as follows…", a mixed license. — [LICENSE](https://raw.githubusercontent.com/langfuse/langfuse/HEAD/LICENSE)
  - ClickHouse acquired Langfuse in mid-January 2026. Langfuse says there are "no planned changes to licensing", self-hosting remains first-class, and core features keep the MIT license. — [Langfuse blog](https://langfuse.com/blog/joining-clickhouse), [ClickHouse blog](https://clickhouse.com/blog/clickhouse-acquires-langfuse-open-source-llm-observability), [InfoWorld](https://www.infoworld.com/article/4118621/clickhouse-buys-langfuse-as-data-platforms-race-to-own-the-ai-feedback-loop.html)
- **braintrustdata/autoevals** (open-source part of Braintrust): 1,089 stars, MIT, pushed 2026-11-27. "AutoEvals is a tool for quickly and easily evaluating AI model outputs using best practices." — [GitHub](https://github.com/braintrustdata/autoevals)
- **RAGAS moved to `vibrantlabsai/ragas`**: 16,470 stars, Apache-2.0, last push 2026-11-14. The README now references vibrantlabsai URLs, and `explodinggradients/ragas` no longer appears in search. — [GitHub/README](https://github.com/vibrantlabsai/ragas)
- **Other tools:**
  - `Arize-ai/phoenix`: 12,481 stars; the LICENSE is **Elastic License 2.0 (ELv2)**. — [GitHub](https://github.com/Arize-ai/phoenix), [LICENSE](https://raw.githubusercontent.com/Arize-ai/phoenix/HEAD/LICENSE)
  - `comet-ml/opik`: 23,528 stars, Apache-2.0. — [GitHub](https://github.com/comet-ml/opik)
  - `truera/trulens`: 3,707 stars, MIT. — [GitHub](https://github.com/truera/trulens)
  - `mlflow/mlflow`: 29,020 stars, Apache-2.0. — [GitHub](https://github.com/mlflow/mlflow)
  - `EleutherAI/lm-evaluation-harness`: 14,558 stars, MIT, for benchmark-style evals. — [GitHub](https://github.com/EleutherAI/lm-evaluation-harness)
  - `prometheus-eval/prometheus-eval` (open judge models): 1,125 stars, Apache-2.0, last push 2025-04-25, so stale. — [GitHub](https://github.com/prometheus-eval/prometheus-eval)
  - `stanford-crfm/helm`: 2,979 stars, Apache-2.0. — [GitHub](https://github.com/stanford-crfm/helm)
  - `Kiln-AI/Kiln`: 5,305 stars. — [GitHub](https://github.com/Kiln-AI/Kiln)
- **LLM-as-judge bias evidence:**
  - "Great Models Think Alike and this Undermines AI Oversight" (Goel et al., arXiv 2502.04313, PMLR v267) finds that LLM judges favor models *similar* to themselves, which generalizes self-preference beyond the judge's own outputs. It also finds model mistakes "becoming more similar with increasing capabilities", so a held-out judge from a different family does not automatically remove the bias. — [arXiv](https://arxiv.org/abs/2502.04313), [PMLR](https://proceedings.mlr.press/v267/goel25b.html)
  - Wataoka et al. tie self-preference bias to familiarity: judges prefer lower-perplexity text. — [arXiv 2410.21819](https://arxiv.org/abs/2410.21819)
  - "Correlated Errors in Large Language Models" finds judges systematically inflate the accuracy of models less accurate than themselves, because of correlated errors. — [arXiv 2506.07962](https://arxiv.org/pdf/2506.07962)
  - A 2026 paper reports that advanced capability is often uncorrelated, or negatively correlated, with low self-preference bias, which partly conflicts with Goel et al. — [arXiv 2604.22891](https://arxiv.org/pdf/2604.22891)
- **Trading and forecast backtests with LLMs:**
  - "The Memorization Problem" (Lopez-Lira, Tang, Zhu) shows LLMs recall exact pre-cutoff economic and financial values. Forecast skill before the cutoff cannot be separated from memorization, and small post-cutoff "robustness checks" are not valid. — [arXiv 2504.14765](https://arxiv.org/html/2504.14765v2)
  - "Detecting Lookahead Bias in LLM Forecasts" (Gao, Jiang, Yan) gives a statistical test and finds that a non-trivial share of apparent predictive content is memorization. — [arXiv 2512.23847](https://arxiv.org/pdf/2512.23847)
  - Look-Ahead-Bench is a benchmark for point-in-time LLMs. — [arXiv 2601.13770](https://arxiv.org/pdf/2601.13770)
  - FinCAD (arXiv 2605.24564) is an inference-time mitigation; it is a newer preprint. — [arXiv 2605.24564](https://arxiv.org/abs/2605.24564)

### Inferences
- **A practical "Claude backtest" recipe:**
  1. Freeze a case set of past tasks or decisions with known outcomes or expert labels.
  2. Run Claude and one or two other vendors through promptfoo or Inspect, with the same prompts and tools.
  3. Score with deterministic assertions first (tests pass, numbers match, JSON schema). Then add an LLM-rubric judge from a *different* family, checked against a small human-labeled calibration set.
  4. Track results in CI so every prompt or model change shows regressions.
  
  For agent pipelines, promptfoo's Claude Agent SDK provider and Inspect's agent and sandbox support fit best. For production traces, use a self-hosted Langfuse (DSGVO).
- **Neutrality after the acquisitions.** promptfoo is now OpenAI-owned, so for vendor comparisons that include OpenAI, cross-check with a neutral harness such as Inspect AI (government-run) or DeepEval. Phoenix's ELv2 license is source-available rather than OSI open source, so check it before embedding Phoenix in products.
- **Business and trading decisions.** Cross-model agreement is not validation when all models share the same training data. Use only periods after every model's knowledge cutoff, point-in-time data, and outcome-based scoring. Use LLM judges only for reasoning quality (consistency, risk factors considered), not for "was this right".

### Gaps
- These canonical judge-bias papers could not be re-verified in this session: Zheng et al. "Judging LLM-as-a-Judge" (MT-Bench; arXiv 2306.05685; position, verbosity and self-enhancement bias), Panickssery et al. "LLM Evaluators Recognize and Favor Their Own Generations" (arXiv 2404.13076), Verga et al. "Replacing Judges with Juries" (PoLL, arXiv 2404.18796; a panel of diverse smaller models reportedly beats a single large judge at lower cost), and Huang et al. "LLMs Cannot Self-Correct Reasoning Yet" (arXiv 2310.01798). They are well known but should be verified before citing.
- The Braintrust platform's pricing and open versus closed parts, beyond autoevals, were not checked.
- No published case study was found of a team "backtesting" Claude agent decisions in finance with these tools. The trading-specific tools are covered by another researcher.

## 6. Practical workflows power users recommend (2025–2026), and evidence that cross-model checking improves accuracy

### Takeaway
The dominant 2026 workflow is "Claude implements or plans, Codex reviews read-only (or adversarially), Claude fixes, a human merges". Gemini, now Antigravity, or Grok sometimes join as a second reviewer, and PAL or consult-llm give multi-model consensus for design decisions. The evidence is mixed. Heterogeneous models help debate more than same-model debate does, but debate often fails to beat cheap self-consistency. LLM judges favor similar models, and frontier models' errors are increasingly correlated. Treat a second model as a bug-finding *reviewer* with human arbitration, not as a vote that "verifies" correctness.

### Cited Findings
- **Workflows documented by tool authors:**
  - PAL's flagship example: "Perform a codereview using gemini pro and o3 and use planner to generate a detailed plan, implement the fixes and do a final precommit check by continuing from the previous codereview". — [PAL README](https://github.com/BeehiveInnovations/pal-mcp-server)
  - The Codex plugin's "Typical Flows" are "Review Before Shipping" (`/codex:review`) and "Hand A Problem To Codex" (`/codex:rescue investigate why the build is failing in CI`). — [codex-plugin-cc README](https://github.com/openai/codex-plugin-cc)
  - consult-llm shows Claude consulting "both Gemini and Codex … in parallel" and summarizing both. — [consult-llm README](https://github.com/raine/consult-llm)
  - Trail of Bits offers "both" providers "when the user wants a comparison" and keeps the skill findings-only, with no auto-fix. — [SKILL.md](https://raw.githubusercontent.com/trailofbits/skills/HEAD/plugins/second-opinion/skills/second-opinion/SKILL.md)
- **Practitioner reports (search-snippet level; full texts not fetched):**
  - Bloggers describe running Claude Code's output through Codex as a review-only second pass, Claude as implementer with Codex as reviewer, and a "Claude for planning → Codex for review & implementation → Claude for final check" sequence. — [dev.to: "I let Claude and Codex argue about my code for a week"](https://dev.to/brianmello/i-let-claude-and-codex-argue-about-my-code-for-a-week-heres-what-they-caught-gg0), [Steve Kinney: "Codex as a second opinion"](https://stevekinney.com/writing/codex-as-a-second-opinion), [Gal Sapir: "A second opinion" (2026-02-11)](https://galsapir.github.io/sparse-thoughts/2026/02/11/a-second-opinion), [Pablo Stanley: "A Heated Rivalry: Claude Code + OpenAI Codex"](https://pablostanley.substack.com/p/a-heated-rivalry-claude-code-openai), [dev.to: "I made Claude Code and Codex argue about my code until they agreed"](https://dev.to/nunc/i-made-claude-code-and-codex-argue-about-my-code-until-they-agreed-1pkd), [Towards Data Science: "Don't let Claude gaslight you"](https://towardsdatascience.com/dont-let-claude-gaslight-you/)
  - A community "codex-peer-review" skill exists on Smithery. — [Smithery](https://smithery.ai/skills/leegonzales/codex-peer-review)
  - A LeadDev article reportedly says pairing Claude with the wrong reviewer dragged its solo pass rate from 91.4% to 82.8%, and warns against letting the reviewer rewrite the first agent's work. This is **unverified**: snippet only, and leaddev.com is unreachable from this session. — [LeadDev](https://leaddev.com/ai/your-ai-coding-agents-might-need-an-org-chart)
  - A dev.to post cites a "500-Reddit-developer survey" with 65% preferring Codex; the search tool flagged it as unverifiable. — [dev.to](https://dev.to/max_quimby/codex-pulling-ahead-of-claude-code-read-the-2026-shift-7m9)
- **Evidence for cross-model diversity:**
  - Heterogeneous foundation models boost multi-agent debate frameworks, called "a universal antidote". — [arXiv 2502.08788](https://arxiv.org/abs/2502.08788)
  - Karpathy observed models "surprisingly willing to select another LLM's response as superior to their own". — [VentureBeat](https://venturebeat.com/ai/a-weekend-vibe-code-hack-by-andrej-karpathy-quietly-sketches-the-missing)
  - Together MoA reports 65.1% on AlpacaEval with open-source models. — [togethercomputer/MoA](https://github.com/togethercomputer/MoA)
  - Same-model multiagent debate improved factuality and reasoning (ICML 2024). — [composable-models/llm_multiagent_debate](https://github.com/composable-models/llm_multiagent_debate)
- **Evidence for limits:**
  - Debate often fails to beat CoT or self-consistency at equal compute. — [arXiv 2502.08788](https://arxiv.org/abs/2502.08788)
  - Debate can hurt, especially with heterogeneous agents. — [arXiv 2509.05396](https://arxiv.org/html/2509.05396v2)
  - Judges favor similar models, and errors grow more correlated with capability. — [arXiv 2502.04313](https://arxiv.org/abs/2502.04313)
  - Correlated errors inflate judged accuracy. — [arXiv 2506.07962](https://arxiv.org/pdf/2506.07962)
  - gstack's own November 2026 test showed no fix-rate gain from adding its review/workflow skill pack (58 vs. 61 of 99 tasks), and its authors say to use it "for the workflow, the reviews … not for a higher fix rate". — [gstack README](https://github.com/garrytan/gstack)
  - Anthropic's multi-agent Code Review raised the share of PRs with substantive comments from 16% to 54%. That is a vendor metric, single-vendor, and not independently verified. — [Claude blog](https://claude.com/blog/code-review)
- **Cost of automatic loops:** OpenAI warns its review gate "may drain usage limits quickly". — [codex-plugin-cc README](https://github.com/openai/codex-plugin-cc)

### Inferences
- **Recommended pattern for a DACH power user:**
  1. Claude plans and implements.
  2. `/codex:review` (read-only) before every commit. Use `/codex:adversarial-review` with explicit focus text for risky design decisions.
  3. For architecture or business decisions, a PAL `consensus` or consult-llm parallel consult with one or two other families (Gemini via paid API, Grok). Anonymize the answers when asking for ranking, as llm-council does.
  4. Claude fixes; a human reviews disagreements.
  5. Regression-test prompts and agents with promptfoo or Inspect.
  
  Do not let reviewers rewrite code automatically, and keep auto-loops (review gate) off unless monitored.
- **Disagreement matters more than agreement.** Because frontier errors correlate, agreement between Claude and GPT or Gemini is weak evidence of correctness. A *disagreement* is a high-value signal for human attention. Deterministic checks (tests, type checks, backtests on post-cutoff data) remain the real verification.
- **Cost and privacy budget.** Every extra reviewer roughly doubles the model spend per change and adds another data processor. Many users can cover routine reviews with subscription-based CLIs (ChatGPT/Codex, Grok, Antigravity) and keep per-token API use (OpenRouter, PAL) for occasional consensus calls.

### Gaps
- Reddit (r/ClaudeAI, r/ClaudeCode, r/ChatGPTCoding), X and YouTube threads could not be retrieved directly. Search returned mostly blogs, and the shared web-search budget was then exhausted. Practitioner claims above are snippet-level.
- No controlled study was found that measures "Claude + Codex review" vs. "Claude alone" on real-world bug-fix accuracy. The LeadDev figures are unverified.
- Hosts that blocked or were unreachable in this session: developers.openai.com, leaddev.com, stevekinney.com, arxiv.org (direct and API), and github.com HTML pages via curl. All GitHub metadata was instead verified via the GitHub search API and raw.githubusercontent.com.
