# Final mobile parity fixes

## Outcome and boundaries

Fix six source-confirmed gaps against backend main5dd20a4. Base mobile main74b5608. Work only in mobile-final-fixes / fix/mobile-final-parity; preserve dirty main. No backend changes, new dependencies, permission expansion or speculative features.

## Diagnosis and choice

Backend now sends terminal live data/socket events, closure warnings and retry session IDs. Mobile drops these fields/events. Parent schedule drops session instructor ID while chat uses a primary-teacher ID; its label uses a different name. New substitution notices fall back to content-only; absence reject sends blank notes that backend rejects.

Two viable approaches are duplicating parsers in each screen or sharing a small validated live-event parser with existing Cubits owning cleanup. Choose the shared parser and existing Cubits: consistent trust checks, bounded input and no new state framework. Existing REST responses and backend DM guards remain authoritative. Parent routes with missing child context must use an explicit safe scope/choice rather than silently using the selected child.

## Ownership

- Root: core/realtime/live_session_events.dart, student live room and sessions Cubits, open_live.dart, live-session DI wiring, related tests; all ARBs/generated output and integration/review.
- Teacher owner: teacher_live_room_screen.dart, teacher_start_now_sheet.dart, teacher_absence_requests_screen.dart and related tests. Root shared parser API is agreed before parallel edits.
- Parent owner: schedule session models/repository/actions Cubit/detail/footer and related tests. Separate teacher-of-session from authorized contact; never silently redirect chat to a differently named person.
- Notification owner: notification enum/data/destination/navigation and safe parent schedule entry/chooser if needed; related tests. No parent session model/action edits or teacher room edits.

Owners do not edit each other's file sets. Send localization keys to root. Root serializes dependency resolution and code generation. No agent commits independently.

## Acceptance

1. Trusted session_ended packets and authenticated live_session_ended socket events affect only the matching session. Ignore malformed, oversized, participant-origin and unrelated packets.
2. Terminal state stops local AV, disconnects and ignores stale joins/snapshots/publish completions. Home/schedule live lists remove ended sessions and refresh without stale response resurrection. Dispose all new subscriptions.
3. Teacher remote end and already-ended responses exit once with correct result. Own End handles a racing terminal packet without dropping HTTP room-close warnings; child routes/dialogs do not cause the wrong route to pop.
4. Retry room opening resends the original error session_id; gone state never creates another session under Retry.
5. Parent chat label and target refer to the same person. Session instructor identity is preserved. Server conversation authorization remains enforced; denial never silently falls back to another recipient.
6. Substitution notifications have role-safe destinations. Missing parent child context never selects a child blindly.
7. Rejection requires a nonblank note inside the sheet; approval note stays optional. Form stays open on validation error.

## Verification and delivery

Add regressions that fail on the old code, including concurrent End/event, stale join/publish/list requests, child context and chat denial. Run codegen when annotated/DI changes require it, format, analyzer, focused tests and full suite. Independent reviews precede integration fixes. Attempt app reload only through available tooling and report actual outcome. Commit/push/merge follow existing session authorization after verification, with no bypass of protections and no false CI success claims.

## Completed verification

- Generated models and DI with `dart run build_runner build --delete-conflicting-outputs`; generated localization with `flutter gen-l10n`. Restored unrelated asset/font and dependency-lock drift.
- Formatted changed Dart files and passed `git diff --check`.
- `flutter analyze --no-fatal-infos`: exit 0; no errors or warnings, 918 informational lints.
- `flutter test --reporter expanded`: exit 0; 5,162 passed, 2 skipped. Full log: `/private/tmp/40study-mobile-rest-final-tests.log`.
- Final targeted teacher room/absence tests: 15 passed, including delayed connect, simultaneous End/event, room-close warning, required rejection note and small viewport with keyboard.
- Independent cross-reviews covered student terminal lifecycle, parent recipient identity and notification child scope. Resolved late SDK connect cleanup, detail child labels and keyboard overflow found during review.
- Hot reload attempted: unavailable because no running DTD/debug app exists. These results do not claim a physical-device media check.

## Security boundaries

MASVS-AUTH: parent DM still uses backend conversation authorization. A denied substitute contact never retargets the primary teacher. MASVS-NETWORK: terminal data packets require the server origin, exact topic/type, matching valid session UUID and bounded payload; authenticated socket events also require matching IDs. MASVS-PLATFORM: terminal state stops capture, invalidates late joins/publish completions and closes transports that finish connecting after teardown. Regression scenarios follow the corresponding MASTG authorization, input-validation and lifecycle checks; no claim of a full MASVS certification.

Backend source stays unchanged. Existing dirty main files and all environment values remain untouched. The release scope is the six audited gaps, not complete feature equivalence with every backend endpoint.
