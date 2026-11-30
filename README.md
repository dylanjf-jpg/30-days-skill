# 30-days-skill

My copy of [**last30days**](https://github.com/mvanhorn/last30days-skill) by Matt Van Horn (MIT): a Claude Code skill that researches any topic across Reddit, Hacker News, X, YouTube, TikTok, Polymarket, GitHub and more, limited to the last 30 days, and writes up a brief.

Pinned to upstream **v4.8.1** (commit `28fc8d4`). Upstream's tests, translations and demo media are left out. Everything needed to run the skill is here.

## What you need

| Requirement | Why | Status on a stock Mac |
|---|---|---|
| **Python 3.12+** | The engine refuses to run on older Python | macOS ships 3.9, so `setup.sh` installs 3.12 via [uv](https://docs.astral.sh/uv/) |
| **Node.js** | Vendored X/Twitter search client | Optional; only for X via browser cookies |
| **yt-dlp** | YouTube + keyless TikTok | Optional; `setup.sh` installs it |
| **API keys** | Extra sources | **All optional.** See `.env.example` |

With **zero keys** you still get Reddit (with comments), Hacker News, Polymarket, GitHub, StockTwits, and patent and careers signals for companies.

## Setup (one command)

```bash
git clone https://github.com/dylanjf-jpg/30-days-skill.git ~/30-days-skill
cd ~/30-days-skill && ./setup.sh
```

`setup.sh` does the following:
1. Finds Python 3.12+. If it can't, it installs `uv` and a managed Python 3.12.
2. Installs `yt-dlp`.
3. Symlinks `skills/last30days` into `~/.claude/skills/last30days`, so `/last30days` shows up in Claude Code.
4. Creates `~/.config/last30days/.env` from `.env.example`. Add keys there.
5. Runs `--preflight` to show what's enabled.

Then restart Claude Code and run:

```
/last30days AI video tools
```

The first run starts a short setup wizard that offers to unlock more free sources (arXiv, Techmeme, Yahoo Finance).

### Alternative: install as a Claude Code plugin from this repo

```
/plugin marketplace add dylanjf-jpg/30-days-skill
/plugin install last30days@30-days-skill
```

You still need Python 3.12+ on the machine. Running `./setup.sh` once takes care of that.

## Run it directly from a terminal

```bash
python3.12 skills/last30days/scripts/last30days.py "nvidia earnings reaction"
python3.12 skills/last30days/scripts/last30days.py "AI coding agents" --emit=json
python3.12 skills/last30days/scripts/last30days.py --preflight
```

(If you installed Python through uv, use `uv run --python 3.12 python ...` or the path that `uv python find 3.12` prints.)

## Updating from upstream

```bash
git clone --depth 1 https://github.com/mvanhorn/last30days-skill.git /tmp/l30
rsync -a --delete --exclude assets /tmp/l30/skills/last30days/ skills/last30days/
cp /tmp/l30/.claude-plugin/plugin.json /tmp/l30/.claude-plugin/hooks.json .claude-plugin/
```

## Files

- `skills/last30days/`: the skill (`SKILL.md`, engine scripts, reference docs)
- `.claude-plugin/`: plugin + marketplace manifests and the brief-capture `Stop` hook
- `setup.sh`: one-shot installer
- `.env.example`: template for optional API keys
- `CONFIGURATION.md`: upstream's full configuration reference
- `LICENSE`: upstream MIT license
