# Voxtype Control for Omarchy

Local dictation controls in the Omarchy bar. Choose a speech model, switch
spoken languages, recover completed transcripts, and edit word replacements
without leaving your desktop.

![Voxtype Control with its model panel and transcripts](preview.png)

## Install

Set up Omarchy's own dictation first, then add the
[helper](https://github.com/omarchy-QOL/voxtype-control-helper) that switches
models and keeps your transcripts, and the plugin:

```bash
omarchy install dictation voxtype    # skip this if you dictate already
git clone https://github.com/omarchy-QOL/voxtype-control-helper
./voxtype-control-helper/install.sh
omarchy plugin add https://github.com/omarchy-QOL/voxtype-control --enable
```

It carries on with the model and shortcuts you have.

### Stock dictation indicator

This plugin does not automatically replace the stock dictation indicator.
To show only the plugin microphone, remove `Dictation` from the
`omarchy.indicators` entry's `items` array in `~/.config/omarchy/shell.json`.
Disabling or removing the plugin does not restore that entry automatically
(you have to add it back manually).

## Use

![The panel with model, language and copy last transcript](images/panel.png)

- **Left-click** the microphone to open model and language controls.
- Choose an installed model and language, then select **Apply model/language**.
- Wait for **Ready** before dictating. Finish dictation before switching.
- Select the red eject icon to unload the current model. Its files stay on disk.
- Click **[C]opy last transcript**, or press `c`, to copy the newest finished
  dictation without opening the history.
- Select **Transcripts** to search, review, copy, or explicitly delete completed
  dictations. Click an entry or press Enter to copy it; arrow-key browsing does
  not copy. Use the mouse wheel or scrollbar to read long transcripts.
  Highlighting text with the mouse copies that selection on release and shows a
  short in-panel confirmation. Full-entry copies flash the row yellow and send
  a five-second desktop notification after success.
- **Right-click**, or select **TUI**, to open Voxtype's terminal menu
  for model downloads and configuration.

Some models recognize the language automatically, others need you to pick one.
The language list shows what the selected model supports.

The header shows the current model; dropdowns show your pending selection.
The GPU row identifies hardware, not a guarantee of GPU acceleration.

You can close the menu while a model or language change is applying. The
microphone keeps pulsing yellow, then flashes green for one second when Ready.
You can dictate immediately; the flash does not add a delay.

Recording failures show a critical desktop notification. The microphone icon
also pulses yellow for five seconds so failures from a desktop shortcut remain
visible without a terminal.

## Keybindings

Inside the panel:

| Key                 | Action                    |
| ------------------- | ------------------------- |
| Arrows or `h/j/k/l` | Move between controls     |
| `Tab` / `Shift+Tab` | Next / previous control   |
| `Enter`             | Activate or open search   |
| `v`                 | Open TUI                  |
| `s`                 | Open settings             |
| `r`                 | Edit replacements         |
| `c`                 | Copy last transcript      |
| `t`                 | Open transcript history   |
| `q` / `Esc`         | Close the panel or dialog |

While typing in a search field, letters remain ordinary text. In transcript
history, arrow keys move, Enter copies, `Ctrl+D` deletes the selected entry,
and `Ctrl+Shift+D` deletes all transcript history. Both deletions require
confirmation.

Omarchy's dictation shortcuts keep working. The plugin adds none of its own.

## Word replacements

Select **Replacements** to edit spelling matches in your default editor:

```toml
"heard phrase" = "replacement"
```

Save and close to apply and return to the panel. New pairs append; existing
entries keep their order. Finish dictation before saving.

## Transcript privacy and delivery

![Transcripts with search and preview](images/transcripts.png)

The helper saves each finished dictation as text before Voxtype types it, so one
that landed in the wrong window is not lost. The files are readable only by you,
under `~/.local/state/voxtype-control/transcripts/`. Audio is never kept and
nothing is sent anywhere. Entries stay until you delete them with `Ctrl+D` or
`Ctrl+Shift+D`, also when you remove the plugin or the helper.

Dictated text is never submitted for you. If saving a transcript fails, the text
is still typed and a notification tells you.

## Remove

```bash
omarchy plugin remove io.github.ilyazar.voxtype-control
```

This removes the panel. To give dictation back to Voxtype's own service, also
run the helper's `uninstall.sh`. Voxtype, transcripts, models and replacements
stay. If you hid the stock dictation indicator, add `Dictation` back
as described above.

## Development

See [DEVELOPMENT.md](DEVELOPMENT.md) for the helper contract and tests.

## License

[MIT](LICENSE)
