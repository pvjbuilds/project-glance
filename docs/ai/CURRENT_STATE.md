# Glance 0.5.0 · 18 December 2026

The black theme, header switch, sizing controls and hold-to-quit are described in [the changelog](../../CHANGELOG.md). Independent source review passed within scope at 098f14c at 01:52 IST (solo:codex, shared-provider blind spots). Local AppKit checks passed, including early release, outside release, returning after leaving, mixed inputs, threshold release, theme persistence and layout reset. Temporary layout checks covered all nine size pairs. Physical accessibility and multi-display checks remain outstanding.

# Glance 0.4.0 · 18 December 2026

The source prerelease adds native project management, guarded deletion, five prior content revisions, a dark/light switch with a saved preference and a shared validation layer. See [the review](reviews/2026-12-18-lifecycle.md) for evidence and limits. Publication and hosted check status are available on [GitHub](https://github.com/pvjbuilds/project-glance/actions).

Next verification is physical keyboard and VoiceOver use, clicks in other applications, sleep, Spaces, full-screen, external displays and explicit login launch. Preserve source prerelease status until desktop and distribution support are established.

# Historical checkpoints through 0.3.0

## Installed 0.3.0 candidate · 20 November 2026

0.3.0 build 7 is installed locally at `~/Applications/Glance.app`. It adds labeled Help and grouped guidance, setup copy with immediate feedback, checkpoint age beside the saved checkpoint, and a three-line Next preview with full disclosure when needed. The milestone count appears once beside the checklist.

Terra 6.1 medium implemented the candidate. Sol reviewed the frozen diff and rendered AppKit fixtures. Review caught an incorrectly disclosed short Next and a gray primary action. Terra corrected both, consolidated age diagnostics and moved the milestone count to the checklist. The final source review passed within scope (solo:codex, shared-provider blind spots). Reviewed Viewer SHA-256 `a3d03cdbc90b734630e147399cc2dd2127c02bc00e15a2de5f3defdbf049ebdc`.

The applied source built and passed the native desktop harness. Seven non-UI suites passed during review. The installed app passed signature and component-byte checks and restarted successfully. The installed updater read the saved records, and the store files matched their pre-install hashes. Physical VoiceOver, click-away on the installed candidate, wake, Spaces, displays and login remain unverified in this pass. Those checks establish local source-build behavior. The public 0.3.0 distribution is a source prerelease.

## Historical checkpoint · 20 November 2026

The public MIT source prerelease is v0.2.2 at `ab43b6a`. GitHub shows successful hosted checks for that revision. The local app has been updated to 0.2.3 build 6 for outside-click dismissal. The installed bundle matches the built viewer, updater, guide and plist, passes signature verification, and was relaunched successfully.

The AppKit desktop harness passed inside and outside local event dispatch, status-button handling, reopen, late show callbacks, and monitor cleanup. All seven non-UI suites passed. A physical click in another app, picker menu tracking, full accessibility, sleep/wake, Spaces, external displays and login launch still need targeted acceptance. The review and beta priorities are in [the 20 November project review](reviews/2026-11-20-project-review.md). Opus 5.5 medium advised on the passive dismissal design. The final implementation includes its show guard and close cleanup.

## Installed permission fix — 7 November 2026

Version0.2.2build5 installed; viewer/updater/guide match reviewed build, ad-hoc signature verified, managed routers refreshed. Installed updater list succeeded in the same Codex workspace-write sandbox without escalation. Primary bytes and the existing LocalVoice revision2 record digest remained unchanged; no LocalVoice source or record writes. Writer mutations still need host write permission for the shared store directory. CLI listing observes a complete validated primary snapshot, which may become stale; locked writer CAS remains authoritative. Independent local review and tests passed as recorded below; hosted CI pending at this checkpoint.

## 2026-11-07 read-only listing candidate — reviewed

Version 0.2.2 build 5 reads a validated primary snapshot for `list` without opening or creating the writer lock; atomic replacement supplies an old or new complete snapshot. Writers retain exclusive locking and version checks. Permission errors identify the lock path and possible host grant; errors after any successful replacement advise inspecting primary and backup. No backup is used for listing. This is a candidate, not evidence of installation. Independent fresh local Codex review passed within scope with no outstanding findings; same-provider blind spots apply. Reviewer independently compiled the frozen source and ran read-only and store tests on disposable fixtures. The coordinator verified candidate listing in the actual workspace sandbox and the LocalVoice record digest remained unchanged. Installed verification is pending. Reviewed Store SHA-256: 36f820358607f5a7b0736995c159186445536c2578bf3ff9f3710a386c17a6c2; test SHA-256: 0ef97c89236bf319b05eb9c8b638545366b546b5819dbab211ebc7bd4655fc5c.

## 2026-11-07 public source preparation — reviewed

Version 0.2.1 source documentation, portable release checks, a macOS CI workflow, and ignore rules for local backups and corrupt archives are being prepared for public review. Praj selected the MIT license. This work does not establish public-release approval or hosted CI results. Independent Astra review of the frozen source-alpha preparation passed within scope (solo:codex, accepted same-provider blind spots). Hosted CI and remote/publication verification remain pending. The architecture source and HTML were updated; validation, delivery, artifact and light/dark browser checks passed; light and dark captures were visually inspected. The non-UI store, improvements, release reliability, launcher, interrupted-write and interrupted-recovery suites passed locally. Interrupted-process checks are not power-loss tests. The README links the inspected light and dark diagrams.

## Current installed UI — 7 November 2026

Glance 0.2.1 build4 is installed and signature-verified; installed viewer/updater/guide hashes match the reviewed build. Praj selected direction3 Status board with reduced whitespace. Flat summary and all-projects sections, tighter aligned rows, friendly date/provider footer and Technical details disclosure replace earlier overview card styling. Goal, saved status, evidence, nested milestone choices and unavailable/stale/clock warnings remain accessible. Native UI RED then GREEN and final warning/disclosure tests passed in the working desktop. Real-record and fictional native captures were visually inspected. Independent fresh solo:codex source review passed within scope (same-provider blind spots), including the resolved all-projects card finding; see reviews/2026-11-07-compact-board.md. Live readback is one project, revision13; nine of ten improvement items complete, physical acceptance still pending. Explicit installed-app reopen succeeded. No store migration or recovery.

## Coordinating verification — Glance 0.2.0 installed

Installed version 0.2.0 build3 at ~/Applications/Glance.app. Parent verified installed app/updater/guide SHA equality to reviewed build and ad-hoc signature; refreshed both existing managed skill routers. Isolated installed executable launch and saved updater readback passed; this is process/CLI evidence, not packaged visual reload. Seven native UI RED/GREEN cycles passed in working desktop; corrected cacheDisplay captures visibly preserve fixed header/footer and readable effort/cycle/wait details. Independent solo:codex review passed within scope, accepted same-provider blind spots. Live record readback: one project, version12, nine of ten improvement items complete, item1 physical acceptance pending. Schema remains1; no live migration/recovery. Explicit open request succeeded.

# Current state

## Current release — 2026-11-06

Version 0.1.0 build 1 is installed at `~/Applications/Glance.app`. The coordinating session verified the bundle against the built binaries and guide and verified its ad-hoc signature. Independent local source review passed after the numeric validation, launcher and Help fixes; same-provider blind spots apply. The final native UI harness passed with its success marker in the working desktop environment. The first global skill installation was rejected by automatic approval review before execution. After explicit authorization, the coordinating session installed and verified both Codex and Claude skill router files; fresh-session discovery checks passed for both routers. See [release review and footprint](reviews/2026-11-06-release-review.md). Isolated fresh Codex sessions enrolled one fixture and connected and updated it in a second session; a user-authorized Haiku session then connected and updated that same fixture. The live Glance record is version 9, with seven of eight top-level milestones complete and lifecycle checks remaining.

The sections below preserve earlier checkpoints and their historical authorization and review status; where they differ, this current-release section supersedes them.

As of 2026-11-06, Asia/Kolkata. Writer: Codex implementation agent; next reviewer: independent reviewer for later material changes. Canonical checkout is this folder; the local `master` branch has a private remote verified by the coordinating session; the 5 November refinement passed local source review within its stated scope.

## Objective and checkpoint

Validate a local native menu-bar popover and explicit-enrollment shared store. This is a bounded local pilot, not a public release. Project Glance itself is the sole explicitly enrolled pilot item, stored outside the repository and associated with the explicitly connected Codex session. No global assistant integration, app installation, launch-at-login setting or account was configured.

## Prototype and evidence

`scripts/build.sh` compiles the app and CLI into ignored `build/` using the installed Swift toolchain. `python3 tests/store.py` checks explicit enrollment, repeat request, association, stale revision, eight concurrent update processes, invalid IDs and malformed records. One JSON envelope holds one logical record per ID, association metadata and the directory; writers use `flock` and atomic replacement. This removes the two-file partial-enrollment window. A same-ID, same-request retry is idempotent; request IDs cannot create a second project. Atomic replacement has not been tested against power loss and does not establish fsync durability. Session association is a workflow guard, not authentication against other local processes.

The app is a local pilot; repositioning, multi-display recovery, wake, full-screen/Spaces and accessibility require further desktop tests. Full-screen and Spaces behavior are unverified. A status-backed Open at Login menu action is implemented but has not been exercised; nothing was registered. Freshness updates each minute and marks seven-day-old records stale. A file watcher reloads the envelope; an in-memory last-valid snapshot is retained when reading fails. Missing and invalid records must not be represented as complete. On 2 November, the parent tested the earlier floating-panel app against its default store; those historical checks do not establish behavior of the 5 November popover. The parent then verified the window opens, its live watcher refreshes on enrollment and update, the four priority fields fit the card, the selector works, Command-Q quits, and the floating panel remains visible over Finder on an ordinary desktop. An isolated demo confirmed duplicate names select distinct checkpoints, long-content scrolling reaches the footer, close hides without quitting, reopen restores the selected project, and displayed age advances without agent updates. See [native validation](reviews/2026-11-02-native-validation.md). The first launch was not isolated; only this project was enrolled afterward. Other native checks remain in progress.

## Review packet

Claude Opus 5.5 returned **passed-within-scope (cross-provider)** for the bounded local pilot source and architecture recheck on 2026-11-02; see [review record](reviews/2026-11-02-claude.md). This is not a public-release or desktop pass. Claude verified native `CLAUDE.md` import of the shared contract, but did not test hooks. Diagram automated rendering gates passed; it was not visually reviewed. The later file-context safety fix was build-checked and reviewed in source by the parent; the reveal action was not desktop-tested and was outside Claude’s reviewed Viewer hash. Earlier rendering receipts remain ignored; the separately ignored recheck folder contains the later evidence. A1–A3 remain open for untested lifecycle and recovery behavior.

## Next action

Complete the remaining native lifecycle checks when practical and decide whether to install any global integration through the appropriate owner. Preserve explicit enrollment and review boundaries. Maintain current source and state together. No global integration until separately authorized.

## 2026-11-05 menu-bar redesign

The screenshot-style menu-bar popover is built. Structured read-only milestone checklists accept only unique IDs and JSON booleans; legacy records do not acquire invented completion. The build, expanded store checks and local skill validation passed. The coordinating session explicitly updated the sole real Project Glance record to version 7 with five completed and two pending milestones, and verified the revised app process was running. This establishes saved data and process presence, not menu-bar interaction.

See [rendering validation](reviews/2026-11-05-render-validation.md) for capture methods, hashes and the image-preview transport issue. Actual anchor, dismissal, login, wake and full-screen/Spaces interactions remain unverified. The 5 November source review passed within scope in a fresh local Codex session; see [local review](reviews/2026-11-05-codex.md). Same-provider review shares blind spots and is not cross-provider review; the earlier cross-provider review covers only the 2 November snapshot. No global agent skill or hook is installed.

## 2026-11-06 explicit show action

`scripts/show.sh` launches the built app with `--show`; reopening requests show rather than toggle the popover. Ordinary startup stays silent. A separate native QA bundle with an isolated missing store reported initial show, repeated show and reopen all true, and silent startup true. The parent delivered a reopen request to the previous built app but did not claim visual confirmation. The parent verified the final default bundle ran with `--show` and invoked the show script successfully; actual screen visibility and user click interactions remain unverified. A fresh Codex reviewer passed an activation-only source review without findings, with same-provider blind spots; it did not rerun the native test. See [show validation](reviews/2026-11-06-show-validation.md).

## 2026-11-06 nested milestone refinement

The candidate adds bounded nested checklist data, explicit current-branch expansion, per-project disclosure choices, optional scoped token estimates, a compact summary and a monochrome menu-bar icon. The coordinating session explicitly updated the sole live record to version 8: five of eight top-level milestones complete, with the current refinement branch and one pending user layout check. A fresh independent local Codex source/design review passed within scope after a picker-refresh fix; same-provider blind spots apply. See [review](reviews/2026-11-06-nested-review.md). The coordinating session launched the rebuilt default app with `--show` and verified the process; native visibility, menu-bar interaction and lifecycle behavior remain unverified. The version-8 content render is a local review artifact.

## 2026-11-06 local release candidate and handoff

The coordinating session authorized local release packaging, help and opt-in skill routers. Writer handoff: the earlier implementation agent stopped; the replacement Codex implementation agent integrated the staged artifacts. The app installer and two skill routers are prepared; this checkout change does not itself prove installation or skill discovery. The standalone guide is bundled with the app; sessions must be explicitly associated, and no discovery or history import is performed.

The updater validates the envelope and writes a synced, byte-exact predecessor before a synced atomic primary replacement. The viewer may read that backup when no in-memory snapshot is available, clearly marking it unavailable; it never promotes it. Missing or invalid primaries cannot be silently replaced when a backup exists. There is no restore command: a safe restoration must also resolve version reuse. An error after rename has an uncertain outcome; inspect state before retry. The two replacements are not a transaction, and power loss has not been tested. Twelve isolated SIGKILL trials stopped test-only instrumented writers at four save boundaries; all retained valid primary and backup data, released the lock and accepted a subsequent update.

Historical checkpoint: independent local review was pending at this point; the current release section records the subsequent pass. Same-provider blind spots remain. Login, sleep/wake, Spaces and actual power-loss behavior remain unverified.

## 2026-11-06 improvement batch 1 — reviewed candidate

The ten-item [improvement plan](IMPROVEMENT_PLAN.md) is saved. The candidate adds optional explicit health and reason, the associated session ID that last saved status, an exact saved timestamp in Details, and clearer update conflict/uncertain-write guidance. Age remains independent of health: waiting or parked records can still be stale. Legacy records need neither field. Session IDs are coordination identifiers, not verified human identities. Connecting a session changes the revision but not the last content-save time or saver. No live store changes or installation were performed by the writer.

Build and store tests passed, including all health states, rejection cases, old records, associated updater and connect preservation. Twelve isolated SIGKILL trials passed at four write boundaries; this is not a power-loss test. Isolated release reliability and fake launcher checks passed. The native UI harness exited zero but did not print its success marker and logged AppKit connection errors; it is unverified in this environment. Actual sleep/wake, login, Spaces and display changes remain untested. The revised candidate passed an independent source/design review within scope (`solo:codex`, same-provider blind spots); see [review](reviews/2026-11-06-improvement-batch1.md). The coordinating session ran the revised native harness to its success marker and visually inspected the fictional health render. A direct wake-handler test reloaded an isolated valid store and attached a watcher; it did not exercise physical wake or directory replacement. The coordinating session installed version 0.1.1 build 2, verified the signature and matching binaries and guide, refreshed both managed skill routers, and read back the live record at version 11: three of ten improvements complete, current item 5, health Moving. An initial restart returned -600; a subsequent launch succeeded (process 99207, `--show`), which does not establish visual visibility. Next: batch 5–7 and 9; actual physical lifecycle checks remain open.

## 2026-11-06 remaining improvements — reviewed candidate

Version 0.2.0 build 3 is a local candidate, not yet installed. It adds the all-enrolled-projects list, explicit checkpoint finish conditions and evidence, sourced effort ranges and separately sourced external waiting, opt-in recurring cycle fields, scoped usage in Details, and explicit schema-2 generation-aware migration and recovery. Schema 1 stays readable and supports numeric updates until explicitly migrated; older binaries reject schema 2. Recovery requires a deliberate data-loss acknowledgement and observed primary/backup digests, preserves corrupt primary bytes and the backup, and rotates generation to reject stale updates. Read [design](REMAINING_IMPLEMENTATION_DESIGN.md) and [TDD evidence](TDD_EVIDENCE.md). No live migration or recovery has been performed by the writer.

Seven desktop UI RED/GREEN cycles were run by the coordinator, and local CLI/store, release, launcher, and isolated interrupted-write and recovery checks passed. Recovery interruption checks are SIGKILL tests, not power-loss tests. Independent final source/design review passed within scope (`solo:codex`, same-provider blind spots); see [review record](reviews/2026-11-06-remaining-improvements.md). Coordinator inspected the fictional all-projects and Details renders, including mid-scroll content. Actual sleep/wake, login, Spaces/full-screen and display changes remain unverified. Next: freeze/review candidate, resolve findings, then coordinator validates installed behavior and handles release and live record.
