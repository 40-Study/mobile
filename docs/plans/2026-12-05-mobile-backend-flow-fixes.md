# Mobile/backend flow fixes

Scope: mobile client against backend origin/main 8e184a4. Worktree: mobile-flow-fixes, branch fix/mobile-backend-flows. Preserve existing dirty main worktree.

## Approach

Reuse current BLoC/Cubit, Dio and backend endpoints. Prefer compatible mobile fixes over backend redesign. Keep authorization on server; UI capabilities must use exposed permission contracts. No new dependencies.

Parent assignment effective deadlines require backend list/detail changes (P01). Do not fabricate deadlines or call student endpoints as parent. Record this dependency explicitly.

## Ownership

- Whiteboard agent: shared whiteboard widgets, student snapshot/collab data and board presentation, teacher_live_tools.dart whiteboard state, related tests (W01).
- State/navigation agent: notifications, student assignment effective state/editor handoff, parent live evaluation lookup, related tests (N01, S01, P02).
- Teacher agent: teacher class membership UI, schedule capability, partial generation, class/session room selection and related models/tests (T01, T02, T03, F01). Excludes teacher_live_tools.dart.
- Root: live assignment discovery/event integration with new repository/cubit/panel and live room screen (F02), localization files/generated outputs, integration and independent review.

Agents must not edit another owner's files. Localization keys are sent to root for a serial update. Root serializes code generation. Backend source remains read-only. External payment task owns backend payment files and does not overlap these edits.

## Acceptance

1. Whiteboard save preserves image files and unsupported elements; remote image rendering handles safe URLs without weakening network controls.
2. Published assignments, grades and extension requests parse and route by role and child context.
3. Approved extension controls detail status, actions and editor deadline consistently.
4. Teacher cannot invoke forbidden student removal. Schedule access follows actual schedule permission rather than class edit permission.
5. Partial generation reports created and skipped sessions; booking room selection supports changing and clearing scoped rooms.
6. Parent evaluation links do not assume live/evaluation pages align; stale child requests cannot overwrite state.
7. Live room assignments load initially and refresh on publication/reconnect, open existing solve flow, and preserve room state.

## Validation

Use regression tests for each reachable failure and repository contract tests where useful. Run codegen for annotated changes, dart format, flutter analyze --no-fatal-infos, focused tests, then full unit suite. Review authorization, child switching, untrusted event payloads, remote image URLs and async lifecycle. Hot reload only when a connected app exists. Record actual results and any remaining backend dependency. Existing native integration baseline has five distinct failures; do not claim it green without rerunning successfully.
