# WhatIF for Antigravity

WhatIF is a canvas for making websites, pictures, clips and sound with a team of AI agents. This plugin lets Antigravity work in your WhatIF account: read and change your canvas and files, start jobs, make pictures, clips and sound, and run commands on the cloud computer set aside for your account.

## Install

```
agy plugin install https://github.com/junoworks/whatif-plugins/tree/main/agy
```

Then open Customizations, choose whatif, open Accounts and sign in. You approve the connection in your browser, on app.whatifs.dev. You need a WhatIF account.

## What it adds

One MCP server, `whatif`, at `https://api.whatifs.dev/mcp`. It signs in with OAuth; the plugin holds no password or token of yours.

The plugin has no hooks and runs nothing on your computer. WhatIF receives only what the agent sends when it calls a WhatIF tool.

## Cost

Making pictures, clips and sound, GPU renders and jobs are billed to your WhatIF credits, up to the daily cap you set for the connection in WhatIF, in Settings under Agents. You can revoke the connection there at any time.

## Privacy and support

- Privacy Policy: https://whatifs.dev/legal/pp
- Terms: https://whatifs.dev/legal/tos
- Support: anything@whatifs.dev
