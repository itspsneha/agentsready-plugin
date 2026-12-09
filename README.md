# AgentsReady plugin for Claude Code

[![AgentsReady MCP connector](https://glama.ai/mcp/connectors/dev.agentsready/agentsready/badges/score.svg)](https://glama.ai/mcp/connectors/dev.agentsready/agentsready)

Public MIT distribution of the AgentsReady Claude Code plugin and marketplace.

Install in Claude Code:

```text
/plugin marketplace add itspsneha/agentsready-plugin
/plugin install agentsready@agentsready
```

Use `/agentsready:audit example.com`, `/agentsready:quick example.com`,
`/agentsready:fix example.com`, or `/agentsready:report example.com`.

The plugin includes two skills and connects to the free remote MCP server at
https://agentsready.dev/mcp; no API key is required.

See [plugin documentation](plugins/agentsready/README.md), the
[public repository](https://github.com/itspsneha/agentsready-plugin), and [MIT license](LICENSE).
