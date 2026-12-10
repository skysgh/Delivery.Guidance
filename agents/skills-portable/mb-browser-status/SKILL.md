---
name: mb-browser-status
description: 'Report which browser this chat thread is driving: browser and engine, connection, tab group name, colour and position, and tab ids. Use when asked which browser, tab group or colour belongs to this thread, and as the last step of mb-browser-connect.'
argument-hint: '[marker already set on a tab; omit to make one]'
user-invocable: true
disable-model-invocation: false
---

# Browser Status

Answer from live evidence: which browser, and which tab group, belongs to **this**
chat thread. Every thread gets its own group, and several can share one name, so
a name alone does not identify one.

## Boundaries

This is a report. Do not create a tab group, choose or switch browser, change the
default browser, rename a group, or open, close or navigate a tab that holds real
content. The only changes allowed are the temporary title marker below and
loading a harmless page into this thread's own blank tab. If nothing is
connected, say so and offer `mb-browser-connect`.

## Procedure

Needs the Claude in Chrome tools (`mcp__claude-in-chrome__*`). Load them in one
call: `list_connected_browsers`, `tabs_context_mcp`, `navigate`,
`javascript_tool`, `browser_batch`.

1. Call `tabs_context_mcp` without `createIfEmpty`. Note the group id and tab
   ids. Always re-read them: a tab id can change while the group stays.
2. Call `list_connected_browsers`. Note the name and device id of the one in use.
3. Pick a tab in this group:
   - the tab already carrying this thread's marker, if there is one;
   - else a blank tab, loaded with `https://example.com/`;
   - else any web page, keeping its current title so you can restore it.
4. Set the marker and read the engine in one `javascript_tool` call. Use a fresh
   marker such as `MB-3F9A2C`, optionally followed by a few words naming the
   work. Put nothing personal or secret in it.

   ```js
   document.title = 'MB-3F9A2C short label';
   JSON.stringify({ brands: navigator.userAgentData?.brands, ua: navigator.userAgent })
   ```

   If the call times out, `navigate` that same blank or beacon tab again and
   retry once in one `browser_batch`.
5. Name the browser from `brands`: `Microsoft Edge`, `Brave` or `Google Chrome`.
   `Chromium` alone means an unidentified Chromium browser. The user agent text
   alone is not enough, because Edge also contains `Chrome`.
6. On Windows, run the script in this skill's folder with PowerShell 7.1 or
   later. Use `-Browser msedge` or `-Browser brave` to match step 5.

   ```powershell
   pwsh -NoProfile -File <this-skill-folder>/scripts/Get-BrowserTabGroup.ps1 -Marker 'MB-3F9A2C'
   ```

7. On Windows, read the default browser with
   `scripts/Get-DefaultBrowser.ps1`. Do not read the `UserChoice` registry key
   yourself: newer Windows 11 builds can leave it stale.
8. Restore the title if you borrowed a content page. Leave a beacon tab marked.

Run it every time. Group colour and position change; do not repeat an earlier
answer.

## Reply

Give these lines, then at most a line of cause for anything unknown:

- **Browser:** product, engine version, and whether it is on this computer
- **Connection:** the listed browser name and the first 8 characters of its id
- **Tab group:** name, **colour**, position among the groups in that window
- **Find it by:** the marker shown as the tab title
- **Tabs:** ids and titles of this thread's tabs only
- **Look-alikes:** colour and position of other groups with the same name
- **Default browser:** what Windows opens links with, which may differ from the
  browser being driven

## Reading the results

| Result | Meaning |
|---|---|
| `found: true`, `grouped: true` | Name and colour were read from the window |
| `grouped: false` | The tab was dragged out of its group |
| `marker-not-found` | The browser is on another computer, the group is collapsed, or the title was overwritten |
| `colourReason: window-minimised` | The name is good; restore the window to read the colour |
| `unsupported-platform` | Not Windows: report the rest and ask the user to read the colour |
| `groupStatus` | A symbol the extension puts before the name; it changes as the thread works |

Never guess a colour. Say "unknown" and why.

## Limits

- The browser tools do not report a group's name or colour. The script reads them
  from the local window, so it works only for a browser on this computer.
- Colour is judged from pixels. If it looks wrong, rerun with
  `-ProofPath <file.png>` and view the saved label.
- The script does not print other tabs' titles or save a picture of the window.
- Renaming a group by hand may stop the extension recognising it later.
