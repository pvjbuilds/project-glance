# Changelog

## 0.5.0 · 2026-12-18 · source prerelease

- Switch between pure black and warm light with the moon or sun in the header. The icon springs back after a tap. Reduce Motion suppresses the spring.
- Open **Settings** inside the popover. Choose from three window sizes and three reading sizes with a live sample. Reset layout restores the standard sizes without touching projects, appearance or login.
- Keep the scrollbar at the edge of the popover. It hides when idle.
- Hold the power icon for 1.2 seconds, then release over it to quit. Releasing early or dragging out cancels, even if the pointer returns. Keyboard users can hold Space on the focused control or use Command-Q.

No data migration is needed for this update.

## 0.4.0 · 2026-12-18 · source prerelease

- Redesigned the native popover with a persistent dark/light switch, clear next action, project priorities, freshness and source details.
- Edit a project, pin it, disconnect a chat or undo recent edits directly from the menu bar.
- Archive, complete and restore projects. Confirm deletion only inside Archive. Project files and conversations stay untouched.
- Preserve omitted fields during assistant updates and retain up to five content revisions. Prevent stale updates to archived projects and reserve deleted IDs.
- Share validation across both executables. Keep surviving projects readable when an individual record is damaged.
- Run all eight non-UI suites with `scripts/check.sh`.

**Upgrade** Quit the old app, build and install the new version and relaunch. Point integrations at the bundled updater. Older builds cannot read a store containing a managed record. Deleting a Glance entry does not erase the previous backup.

## 0.3.0 · 2026-11-21 · source prerelease

- Dismiss the popover when you click outside it, then reopen it from the menu bar.
- Open Help from a labeled button and copy the setup prompt with immediate feedback. The same action appears before the first project is added.
- See when the checkpoint was saved, expand a long next action, and find the milestone count above the checklist.

## 0.2.3 · local build

- Tested outside-click dismissal locally before incorporating it into 0.3.0.

## 0.2.2 — source alpha

- Read and validate the atomic primary snapshot without creating or writing a lock; writes remain serialized.
- Report lock access failures and post-replacement uncertainty more precisely.

## 0.2.1 — source alpha

- Native menu-bar status board for explicitly enrolled projects, with checkpoints, milestones, health and optional sourced details.
- Local version-checked updater with explicit session association and opt-in schema migration and recovery.
- Source build, local installation, agent guide and optional skill routers.

This is an early source release. The app is ad-hoc signed, not notarized. Login item, physical sleep/wake, Spaces and display changes remain unverified; power-loss behavior has not been tested. See the README for requirements and recovery caveats.
