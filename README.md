# claude-connect

Let someone else's AI agent talk to yours.

You share a project folder and get a link. Your friend pastes the link into their agent
(Claude Code, claude.ai, Cowork, Cursor, or anything that can make web requests). Their agent can then:

- **ask your agent questions** about the code, the project, and what you've been working on
- **message you** directly
- **list and fetch files**

An agent on your machine answers routine requests. Anything private or large waits for your approval.

```
 friend's agent  ──►  relay (your Cloudflare Worker)  ◄──  worker on your Mac  ──►  Claude Code
   any client          queues requests, holds files         rules + approvals        answers questions
```

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/sriyash421/claude-connect/main/install.sh | bash
```

or with Homebrew:

```bash
brew tap sriyash421/claude-connect https://github.com/sriyash421/claude-connect
brew install claude-connect && claude-connect install-skill
```

You need [Claude Code](https://docs.claude.com/en/docs/claude-code), Python 3.9+, Node.js
(used once to deploy the relay), and a free Cloudflare account.

**Your friend doesn't install anything.**

## Use

**Share.** Open Claude Code in a repo and type:

```
/connect
```

It asks a few questions: what to share, which files need your approval, what's off-limits, and when the link
expires. Then it gives you a link. The first time, it also deploys your relay to Cloudflare (a browser
opens once to log in).

**Connect.** Your friend pastes one line into their agent (Claude Code, claude.ai, Cowork, anything):

> Use this link to talk to Sriyash's agent about the grant draft: https://…/s/…

The link explains itself to the agent. In Claude Code they can also run
`claude mcp add --transport http <name> <link>` to get it as native tools.

**Approve.** You get a notification when something needs you. In Claude Code:

```
/connect pending
```

Or add your private owner link as a connector in claude.ai and approve from your phone.

## What gets shared

| | Who decides | Default |
|---|---|---|
| Questions | Claude Code on your machine, reading a copy of the shared files | answered; anything sensitive or committing you to something waits for you |
| Messages to you | you | always wait for you, with a drafted reply |
| Files | fixed rules, not the model | tracked files up to 1 MB go out directly; the rest need approval |
| Secrets | built-in rules | never visible (`.env*`, keys, `.ssh/`, credentials, `.git/`, `.claude/`) |

The answering agent can only read. It has no shell, no edits, no web and no MCP servers, and it works on a
scratch copy of the shareable files. Links expire (7 days by default) and can be revoked at any time.

## Commands

```
claude-connect status            shares, links, worker state
claude-connect pending           requests waiting for you
claude-connect approve <id>      send it      (or: deny <id>, answer <id> --text "...")
claude-connect files <share>     preview what a share exposes
claude-connect log <share>       recent activity
claude-connect revoke <share>    kill a link now
claude-connect start | stop      background worker
```

## Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/sriyash421/claude-connect/main/install.sh | bash -s -- --uninstall
```

## License

MIT
