# Mobile backend flow verification

Branch: `fix/mobile-backend-flows`. Worktree: `40Study/mobile-flow-fixes`.

## Scope and behavior

Mobile follows existing backend APIs and authorization. Backend source, database contracts and dependencies were not changed.

- Whiteboard snapshot/save/event preserves file maps and unsupported raw elements. Shared renderer displays supported remote raster images in scene order and applies existing server-file URL policy, without authentication headers. Loading limits image references and decoded pixels.
- Notification parsing and role-specific destinations cover assignment publication, student/child grade publication and teacher extension requests. Parent navigation validates child context before switching.
- Approved extension updates the same assignment snapshot used by status, late-submission rules and editor handoff. Assignment lists refresh after returning from detail.
- Early closure uses `closed_at` and the backend's active approved-extension exception. Closed work remains readable through history; submission actions respect the window.
- Teacher roster no longer offers forbidden student removal. Schedule capability uses backend permission data for the selected organization, independently of class management.
- Session generation reports created/skipped results, including all-skipped HTTP409. Class/session room selection sends existing `room_id` and `clear_room` fields, preserving assignment unless explicitly edited.
- Parent evaluation links paginate independently of live sessions. Bounded batches expose remaining work/retry, guard repeated pages and ignore stale requests.
- Live room assignment tab loads session assignments using REST, refreshes after trusted publication events and reconnect, and opens existing assignment detail/editor while keeping the room scope alive.

Parent assignment dates continue to use the parent API response exactly. No student endpoint workaround or invented effective deadline was added.

## Review

Implementation owners used disjoint file sets. Independent cross-review checked teacher permissions/room inheritance, whiteboard snapshots/image loading, notification role/child routing, submission-window actions and live assignment lifecycle. Review found stale whiteboard file overwrite and a parent refresh/evaluation lookup race; regressions cover the fixes.

Security review maps to MASVS-AUTH (server authorization, organization and child scope), MASVS-NETWORK (authenticated Dio and existing URL policy), MASVS-PLATFORM (untrusted data-channel packets trigger REST reload only) and MASVS-RESILIENCE (bounded image loading and pagination). No TLS/authentication controls were weakened. No secrets or personal production data were read or copied.

## Validation

- Code generation completed successfully using build_runner; localization generated using flutter gen-l10n.
- Focused tests: whiteboard30, teacher30, state/routes108 and parent navigation6 passed. Live assignment Cubit5, live screen/layout26 and HTTP navigation2 passed. Later closure regressions are covered by the final full suite.
- Final analyzer: exit0, zero errors/warnings, 893 info diagnostics. `git diff --check` passed.
- Final full suite: `flutter test --reporter expanded` exited0: **5123 passed, 2 skipped**, in10m43s. Includes the latest closure and stale-file regressions and the whiteboard snapshot HTTP contract. Log: `/private/tmp/40study-mobile-rest-final-tests.log`.
- The first run exposed a missing new provider in an existing live-room fixture; the fixture was corrected and the complete suite restarted.

Tests use fake HTTP/backend responses; they do not establish native device or production API behavior. The connected simulator currently belongs to the separate `mobile` worktree, so reloading it would not validate these changes.

Known rendering boundary: unsupported image codecs may not display, but their raw elements and file records remain preserved for compatible clients.
