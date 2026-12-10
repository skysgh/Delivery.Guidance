---
name: mb-browser-connect
description: 'Connect this chat thread to a browser through Claude in Chrome, preferring Google Chrome over Edge and other Chromium browsers without changing the default browser, then report the browser, tab group name and colour with mb-browser-status. Use when asked to connect, open or attach the browser.'
argument-hint: '[chrome (default) | edge | brave] [short label for this thread]'
user-invocable: true
disable-model-invocation: false
---

# Browser Connect

Attach this thread to the preferred browser, leave one clearly marked tab in its
group, and report what was connected.

The preference is **Google Chrome** unless the user names another browser. The
default browser is never changed. Whether connecting to Chrome works while
another browser is the default has not yet been confirmed: if it fails, report
the default browser with the failure.

## Boundaries

- Do not change the default browser, install or remove an extension, sign in,
  or change extension or site permissions. If one of those is needed, say which
  and let the user do it.
- Work only in this thread's own tab group. Leave other tabs and groups alone.

## Procedure

Load the tools in one call: `list_connected_browsers`, `select_browser`,
`switch_browser`, `tabs_context_mcp`, `tabs_create_mcp`, `tabs_close_mcp`,
`navigate`, `javascript_tool`, `browser_batch`.

1. Call `list_connected_browsers`.
2. Choose, using the first case that fits.

   | Listed | Action |
   |---|---|
   | None, and the preferred browser is not running | Start it by name, for example `Start-Process chrome` on Windows, then list again once |
   | None, and it is running | Stop. Ask the user to check the extension is installed, switched on and signed in to the same account |
   | One | Use it, and check what it is in step 4 |
   | Several, one local entry named for the preferred browser | `select_browser` with its id |
   | Several, names do not tell | Probe each local entry: select it, make a tab, read `navigator.userAgentData.brands`, close the probe tab. Keep it if exactly one matches |
   | No match, or more than one | Ask the user, offering each browser and the extension's own confirmation screen (`switch_browser`) |

   The stated preference is the user's choice of browser *product*. It does not
   settle a choice between two copies or two computers: ask.

   Suggest naming each browser in the extension's confirmation screen, for
   example "Chrome", so later threads can choose without probing.

3. Call `tabs_context_mcp` with `createIfEmpty: true`. Use the new blank tab as
   the beacon. If the group already holds content, add a tab with
   `tabs_create_mcp` instead.
4. Load `https://example.com/` into the beacon tab, set its title to a fresh
   marker with the thread label, and read the browser brands, all in one
   `browser_batch`. Follow steps 4 and 5 of `mb-browser-status`.
5. If the product is not the preferred one, say so plainly and ask before doing
   any further browser work.
6. Invoke `mb-browser-status` with that marker. If it is not registered as a
   skill, read [its instructions](../mb-browser-status/SKILL.md) and follow them.

## Reply

Give the `mb-browser-status` report. Add one line saying how the browser was
chosen, and one saying the beacon tab was left open so the user can find this
thread's group. Close it with this thread's other tabs when the browser work
ends, unless the user wants it kept.

## When it fails

After two failed attempts, stop and report what was tried, which browsers were
listed, and the default browser from
`../mb-browser-status/scripts/Get-DefaultBrowser.ps1`. Do not loop, and do not
substitute a different browser tool without asking.
