---
name: mb-dev-tunnel-summary
description: 'Summarise whether a Microsoft Dev Tunnel is running, whether it is publicly accessible, and at what URL. Use when asked about the dev tunnel, public link or tunnel status. Read-only.'
argument-hint: '[tunnel name; omit for all tunnels]'
user-invocable: true
disable-model-invocation: false
---

# Dev Tunnel Summary

Answer three questions from live evidence:

1. Is the dev tunnel running?
2. Can the public reach it without signing in?
3. At what URL?

## Boundaries

This is a report. Do not sign in, create, host, restart, stop or delete a
tunnel, change access rules, or stop a process. If something is wrong, say what
and offer the fix; act only when the user asks.

## Procedure

Run the script in this skill's folder with PowerShell 7.1 or later:

```powershell
pwsh -NoProfile -File <this-skill-folder>/scripts/Get-DevTunnelSummary.ps1
```

Add `-TunnelName <name>` when the user names a tunnel, or the repository sets
one. Add `-Json` when another step will read the result.

Run it every time. Do not answer from a status file, an old terminal banner or
an earlier run: each can say "ready" after the link has stopped working.

## Reply

Lead with the answer, then at most a line or two of cause:

- **Running:** yes / no / stuck / unknown
- **Publicly accessible:** yes / no / unknown
- **URL:** the full link, or "none"

With several tunnels or ports, give one row for each. State the URL even when it
is not currently reachable, and say plainly that it is not.

## Reading the verdicts

| Evidence | Meaning | Usual fix to offer |
|---|---|---|
| Public `YES` | The link answered a request carrying no credentials | None |
| `STUCK`, public `NO` | A host process is alive but not serving the link | Stop that host, then start the tunnel again |
| `NO`, no host process | Nothing is hosting the tunnel | Start the tunnel |
| Public `NO`, sign-in required | The tunnel is private | Ask before allowing anonymous access: anyone with the link can then open the app |
| Local service not answering | The app behind the tunnel is down or hung | Start or restart the app first |
| Not signed in | Nothing can be read | The user runs `devtunnel user login` |

Offer the repository's own start and stop tasks or scripts when it has them.

## Limits

- The public request leaves from this machine. It shows the link works over the
  internet relay, not that every outside network allows it.
- Only tunnels made with the `devtunnel` CLI are covered. Ports forwarded from
  inside an editor may not appear.
