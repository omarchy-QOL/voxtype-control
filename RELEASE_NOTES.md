# 0.5.0

Release candidate on `dev`; promotion to `main` remains pending.

## Changes

- Switch between Voxtype and Hex from the panel header without changing the
  model, language, replacements, and transcript workflows.
- Keep backend UI under `ui/voxtype` and `ui/hex`, with common controls under
  `ui/shared`.
- Keep panel width stable across backends and fit primary action labels.
- Discard stale status, backend-list, and model-catalog replies after changes.
- Follow dictation directly through the backend-aware helper.
- Keep shared replacements and durable transcript history outside the plugin.
- Provide transcript search, scrolling, copy-on-selection, clipboard feedback,
  and confirmed deletion. Full-entry copies offer a default-yes close prompt.
- Delete exactly the transcript the dialog asked about, also when a new
  dictation arrives while it is open.
- Report recording failures through notifications and the microphone indicator.

## Dependencies and ownership

Install the separate schema-5 `dictation-control` helper from the Workflow
Voxtype setup. The helper owns backend selection, model operations, shared
replacements, history, and delivery. Desktop shortcuts must call that entry
point. Hex additionally needs `hex-bin` and an installed model.

The companion helper changes serialize switching and recording, validate a
saved selection before stopping working dictation, and stop failed loads.
Hex transcript capture and delivery share the recording lock. Replacement
saves check the active backend before changing the dictionary.

The plugin ID is `omarchy-qol.voxtype-control`. Models, application settings,
replacements, and transcript history are independently owned and retained when
removing the plugin.

## Validation and remaining gates

The plugin passes native validation, Qt 6 lint, JavaScript checks, and 34
isolated Quickshell/QML cases. The companion helper passes its full suite, including real CLI configuration
validation, with no skips.

Isolated checks with the real backends have exercised mouse switching in both
directions, model restoration, stable panel width, transcript search/copy,
and speech delivered into an unsent terminal with matching stored text.
These checks do not replace the user's microphone acceptance or a real reboot
with Hex selected.

Applications opened from the panel, such as the Voxtype TUI and its terminal,
are independent and stay open after plugin removal.
This is the intended contract, so removal never interrupts unsaved editing.
A strict review that requires every launched process to exit records this as
an accepted exception, not as a clean result.

## Promotion

Complete the remaining acceptance checks and
record exact plugin/helper revisions before the merge decision. Publishing a
release and marketplace submission remain separate actions.
