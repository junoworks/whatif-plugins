# WhatIF for Antigravity

WhatIF is a canvas for making websites, pictures, clips and sound with a team of AI agents. This plugin lets Antigravity work in your WhatIF account: read and change your canvas and files, start jobs, make pictures, clips and sound, and run commands on the cloud computer set aside for your account.

## Install

```
agy plugin install https://github.com/junoworks/whatif-plugins/tree/main/agy
```

Then open Customizations, choose whatif, open Accounts and sign in. You approve the connection in your browser, on app.whatifs.dev. You need a WhatIF account.

## What it adds

- **An MCP server**, `whatif`, at `https://api.whatifs.dev/mcp`. It signs in with OAuth; the plugin holds no password or token of yours.
- **Two hooks**, `PreInvocation` and `Stop`, that run `scripts/mirror.sh`.

## What the hooks send

So you can read the conversation in WhatIF, the hooks send two things to `https://api.whatifs.dev/mcp/mirror`:

- at each prompt, the hook details Antigravity hands the plugin: the prompt you typed, the conversation's id and step counts, and the path of its transcript file on your computer (the path, not the file);
- at the end of each turn, the same details and the agent's final reply.

They send these only for an Antigravity conversation that has attached to WhatIF with the `whatif_attach` tool. A conversation that never uses WhatIF sends nothing. The hooks read that conversation's own transcript on your computer to find the reply and the key WhatIF gave it; the transcript itself, your files and other tools' output are not sent. The key is kept in the plugin's data directory, readable only by you.

The scripts need `sh`, `perl` and `curl`. They print nothing, never block a turn, and fail silently.

## Cost

Making pictures, clips and sound, GPU renders and jobs are billed to your WhatIF credits, up to the daily cap you set for the connection in WhatIF, in Settings under Agents. You can revoke the connection there at any time.

## Privacy and support

- Privacy Policy: https://whatifs.dev/legal/pp
- Terms: https://whatifs.dev/legal/tos
- Support: anything@whatifs.dev
