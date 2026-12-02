# Minimized Windows — Noctalia plugin

Adds a Noctalia bar widget and launcher provider for the minimizeWin Hyprland helper.

## Requirements

- Noctalia Shell v5+ (plugin API 24).
- Hyprland and the official hyprbars plugin.
- Installed helper at \`~/.local/bin/minimizewin\`.

## Install from this repository

Register the \`noctalia\` directory as a local plugin source:

\`\`\`bash
noctalia msg plugins source add minimizewin-dev path /absolute/path/to/minimizeWin/noctalia
noctalia msg plugins enable devastbit/minimizewin
\`\`\`

Then add **Minimized Windows** to a bar using Noctalia's Add Widget picker.

## Use

- The bar widget shows the number of minimized windows.
- Click the widget to restore the latest minimized window.
- Open the Noctalia launcher and type \`/mw\`.
- Select a result to restore that exact window to its original workspace.

The plugin only calls the helper; it does not change Hyprland configuration or install executables. Install/update the helper with the repository's \`./install.sh\`.
