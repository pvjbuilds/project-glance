# Glance · macOS menu bar project tracker

[![Source checks](https://github.com/pvjbuilds/project-glance/actions/workflows/ci.yml/badge.svg)](https://github.com/pvjbuilds/project-glance/actions/workflows/ci.yml)

See where you left off across Codex and Claude Code chats. Glance keeps a local checkpoint for each project you choose. Open the menu bar, see what needs you and pick up the next action. No account, background model or transcript import.

<p align="center">
  <a href="docs/media/glance-launch.mp4"><img src="docs/media/glance-launch-poster.jpg" alt="Play the 24-second Glance demo: one of several AI chats is waiting for an answer" width="380"></a><br>
  <a href="docs/media/glance-launch.mp4">Watch the 24-second demo</a> (with sound). The projects shown are fictional.
</p>

| Project overview | Manage a project |
| --- | --- |
| <img src="docs/images/app-overview.png" alt="Atlas waiting for review, with its checkpoint, next action and milestones" width="380"> | <img src="docs/images/app-manage.png" alt="Pin, complete, archive and disconnect controls for Atlas" width="380"> |

[Light mode](docs/images/app-light.png) · [Fictional project list](docs/images/app-all-projects.png) · [Setup screen](docs/images/app-help.png) · [Changelog](CHANGELOG.md) · [Agent guide](docs/agent/AgentGuide.md)

## What changed in 0.5.0?

- Use the moon or sun beside Help to switch themes. Dark mode uses true black. Glance remembers the setting.
- Open [Settings](docs/images/app-settings.png) to change window and reading sizes independently. Reset layout returns both to their defaults.
- Hold the power icon until the ring fills (1.2 seconds), then release over the icon. Drag away to cancel. Command-Q remains available.

## How do I manage my projects?

- **Edit** corrects the name, goal, checkpoint, status and next action. Omitted fields survive assistant updates. **Manage → Undo last edit** steps back through up to five saved revisions per project.
- **All projects** shows pinned projects first, then waiting and blocked work. Each row shows the age of its checkpoint. A stale label describes the save time, independent of project health.
- **Manage → Disconnect** unlinks a chat. You can disconnect the last chat and reconnect later.
- **Manage → Archive** removes a project from the active list. **Complete** does the same with a completed label. Open **Archive → Restore** to bring either back, even when the active list is empty.
- **Archive → Delete** asks for confirmation and removes the Glance record, its history and chat links. Your files, Git repository and chats stay intact. The ID stays reserved. The previous backup may retain the entry until the next write. Deletion is irreversible through the app.

**Upgrading from 0.3?** Quit Glance before replacing the app and relaunch afterward. Use the new bundled updater in every integration. Installation leaves the store alone. The first management action upgrades that record, after which older builds cannot read the whole store. Store migration remains a separate, explicit operation.

## Build and run on macOS

Install Apple's Command Line Tools (with Swift) before building. Python 3 is required for the checks. This is an MIT-licensed source prerelease. Build and install it on your Mac using the steps below.

```sh
git clone --branch v0.5.0 --depth 1 https://github.com/pvjbuilds/project-glance.git
cd project-glance
scripts/check.sh
scripts/show.sh
```

`scripts/build.sh` creates `build/ProjectOverview.app` and `build/glance-store`. `scripts/show.sh` opens the popover. Run the tests as a regular, non-root user. The [CI workflow](.github/workflows/ci.yml) runs the same eight non-UI checks. Run `python3 tests/native_ui_test.py` from a logged-in Mac desktop for the AppKit checks.

To install, run `scripts/install.sh`. It places the app in `~/Applications/Glance.app` and replaces only a recognized Glance installation. For an update, rebuild the new version and rerun the installer. Open Glance from its menu bar icon, then select **Help** to copy the setup prompt.

Local verification used macOS 26.6.2 on Apple silicon with Swift 6.3.3. The build uses the toolchain's deployment target. Compatibility with other macOS versions or Intel Macs has yet to be established. The local build is ad-hoc signed. The source release supplies no installer binary.

## How does it work?

```mermaid
flowchart LR
  A[Connected assistant] -->|Checked update| B[glance-store]
  C[Menu bar app] -->|Confirmed changes| B
  B -->|Locked atomic write| D[(Local JSON)]
  D -->|Validated snapshot| C
  B -->|Previous snapshot| E[(Backup)]
```

The app and updater share [validation rules](Sources/Model.swift). If one project is damaged, Glance can show the remaining valid records read-only. Refresh and review changes before retrying a conflicting save.

## Install with an AI agent

Paste this prompt into Codex or Claude Code:

> Use Glance v0.5.0 from https://github.com/pvjbuilds/project-glance/tree/v0.5.0. Read AGENTS.md and follow the project instructions. Build and test with `scripts/check.sh`. Report the results and app path. If I explicitly ask to install, use `scripts/install.sh`. Use a temporary store for examples. Ask before changing assistant skills or login settings, enrolling projects, scanning files or importing conversations.

After installing, `scripts/install-agent-skills.sh --codex-only` optionally adds the Codex router. Running it without that flag targets both Codex and Claude Code skill homes. It refuses to overwrite an unmanaged skill. Start a new chat if the new skill does not appear immediately.

## Frequently asked questions

### How do I add a project to Glance?

Open **Help**, click **Copy setup prompt**, and paste it into the chat for the project you want to track. The prompt points your agent to the included guide and updater. The first-run screen offers the same button. Your agent saves the checkpoint and reads it back to confirm. Only an explicit enrollment creates a store.

### How do I update a project from another chat?

Ask the new chat to connect to the existing Glance project before saving an update. The [agent guide](docs/agent/AgentGuide.md#read-enroll-connect-update-read-back) covers stable project IDs, session association, version checks and readback. Use `--store DIRECTORY` before an updater command to test with a separate store.

### Does Glance run an AI model or upload project data?

Glance reads a local store at `~/Library/Application Support/ProjectOverview/` by default. It does not run a model, upload data, scan for projects or import chat history. A session association helps cooperating agents coordinate updates. Keep secrets, raw prompts and transcripts out of saved status.

### What happens if the store is unavailable?

Glance labels an unavailable store and may show the last valid snapshot or a previous validated backup. A backup can omit later changes. For an explicit, digest-checked recovery, see the [recovery instructions](docs/agent/AgentGuide.md#explicit-migration-and-recovery).

### Does Glance open at login?

Launch at login is an opt-in setting. Physical verification of launch at login, sleep and wake, Spaces, external displays and VoiceOver is still open. See the [current verification record](docs/ai/CURRENT_STATE.md) for what has been tested.

## License

[MIT](LICENSE)

## Keywords

macOS menu bar project tracker, local-first project status dashboard, AI coding agent workflow, Codex project tracker, Claude Code project tracker, checkpoints and milestones
