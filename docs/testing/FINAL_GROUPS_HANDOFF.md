# Final mobile groups: continuation and verification

## Scope

Continue the local Claude Code handoff on `feat/final-groups`, starting from
`ed33efc`. All ten feature commits from six Claude agents are already present in
this worktree. The first continuation review explicitly covered seven commits;
the follow-up agent audit added the three A5 commits that were missing from that
review scope. The complete test run did include their code.
Backend contracts remain unchanged. After verification and the follow-up audit,
the user authorized committing, pushing, and merging this branch into `main`.

Claude's accepted final scope was groups 1, 2, and 4. Group 3 was explicitly
excluded by the user and is not treated as unfinished work in this handoff.

## Execution plan and ownership

1. Codex notice agent: add a localized, nonblocking web recommendation to student
   code exercises and the teacher code exercise editor. Keep mobile editing,
   execution, submission, and history available. Test narrow widths and large text.
2. Codex fixture agent: verify concrete screen coverage and add meaningful small
   screen coverage for the lesson submission history variant. Own only
   `test/support/` and `test/screens/`.
3. Codex reviewer: independently review all ten inherited feature commits;
   report concrete regressions before any fixes. Read-only ownership.
4. Root Codex: review agent changes, resolve supported integration issues, run
   analysis and the complete test suite, and record actual verification evidence.

## Acceptance criteria

- Student and teacher code editors show a localized web recommendation without
  blocking existing mobile functionality or reducing keyboard editing space.
- Every concrete screen remains covered by the screen fixture registry.
- Lesson submission history renders real fixture rows at 390px and 360px widths.
- Generated localization files come from `flutter gen-l10n`.
- `dart format`, `flutter analyze`, relevant tests, and the full Flutter test suite
  have observed outcomes recorded below. Do not count mock tests as live backend
  or device performance verification.
- Preserve existing unrelated work; no credentials or environment values in this
  report.

## Findings from the handoff

### Claude agent-to-commit reconciliation

The session's `Agent` calls and six final handbacks were compared with Git.
`git merge-base --is-ancestor <commit> HEAD` succeeded for every commit below.
Claude's agents shared this worktree, so their work did not require cherry-picks
from separate agent branches.

| Claude agent | Scope | Commits present in HEAD |
| --- | --- | --- |
| A1 | Student deadline extension and linked-parent permissions | `1a2b009`, `20c0d32` |
| A2 | Personal calendar events | `4830aa6` |
| A3 | Lesson code submission history | `ed33efc` |
| A4 | Teacher quiz and code exercise management | `9a2a500`, `dfd94b2` |
| A5 | Live session editing, substitutes, primary teacher role | `757b9ef`, `1a1e762`, `42217c4` |
| A6 | Live AI Q&A and host materials | `58dfe6c` |

The shared localization keys from several agents were committed together in
`757b9ef`, as their handbacks explicitly reported. Their absence from individual
feature commits does not mean the keys were lost.

### Integration findings

- The previously reported missing `LessonSubmissionDetailScreen` fixture was
  already added in `ed33efc`.
- The initial full test run reported a `pumpAndSettle` timeout in
  `student_home_it_test.dart`, in the 1001-assignment case. Its readiness check
  watched indeterminate spinners but not the repeating `AppSkeleton`, and could
  check bloc state before the next frame consumed it. The helper now pumps before
  checking readiness, waits for both loading indicators, and asserts readiness
  before settling. It retains its previous bounded wait and data assertions.
- Independent review found a stale-response race in `SubmissionHistoryCubit`:
  refreshing while the next page was pending could mix response generations.
  Generation guards now ignore stale first-page and next-page results. Five
  controlled-future tests failed against the original code and cover success and
  failure responses in both completion orders. Independent re-review confirmed
  that the fix addresses the finding.
- Three analyzer warnings in inherited test fakes were fixed by typing empty
  collection literals. No fake response values or test expectations changed.
- The follow-up A5 review found a search-only substitute candidate could crash
  the picker because its name was absent from the initial candidate cache.
  Names from searched candidates are now cached too. A regression checks a
  candidate outside the first 20, clears the search, and verifies confirmation
  name and submitted ID.
- A5 live editing discarded the calendar end date of overnight/multiday sessions.
  The form now preserves the Vietnam-calendar end-day offset when moving the
  start date, uses it for validation and the request body, and displays the end
  date when different. Regression cases cover one- and two-day offsets.

### Remaining limitations from Claude handbacks

- Extension decision notifications open the assignment list, not a specific
  assignment. The current notification mapper confirms this; it is a remaining
  navigation improvement, not a lost agent commit.
- Personal-event reminder cancellation was reported as a backend issue by A2.
  Backend update/delete code does not cancel queued reminders; deployed queue
  behavior has not been verified here. Backend remains unchanged.
- Live AI conversation history is kept only while the room is open. The handback
  also records differences from web materials handling and no material-deletion
  action because the backend provides no such operation.
- Some backend responses lack names/counts used in the wireframes (reviewer name,
  quiz lesson names, exercise submission count). These remain documented UI
  differences rather than fabricated data.

## Verification

| Check | Observed result |
| --- | --- |
| `flutter gen-l10n` | Exit 0; all five locales include the new notice. Existing unrelated untranslated-message warnings remain. |
| `dart format` on changed handwritten Dart files | Completed successfully. |
| ARB JSON validation | All five source files parse and contain the notice translation. |
| `git diff --check` | Clean. |
| Initial full `flutter test --reporter expanded` | 5072 passed, 2 skipped, 1 failed (the Home readiness timeout described above). |
| Focused history, notice, and complete Home integration test files | 61 passed, exit 0. |
| `flutter analyze --no-fatal-infos` after fixes | Exit 0; 0 errors, 0 warnings, 868 informational diagnostics. |
| Full `flutter test --reporter expanded`, before the follow-up A5 fixes | Exit 0; 5080 passed, 2 skipped, 0 failed; completed in 4m52s. Includes notice, history-race, Home integration, and all-screen fixture tests. |
| A5 regression reproduction on original source | 3 new cases failed: search-only candidate and two overnight/multiday date shifts. |
| A5 focused tests after fixes (live edit, leave review, primary role) | 30 passed, exit 0. |
| All teacher tests plus all-screen fixtures after A5 fixes | Exit 0; 773 passed, 1 skipped, 0 failed (53s). |
| A5 focused tests after final test formatting | Exit 0; 30 passed, 0 failed. |
| `flutter analyze --no-fatal-infos` after A5 fixes | Exit 0; 0 errors/warnings, 868 informational diagnostics. |
| DTD discovery | No running app/debug/DTD process found; no hot reload target available. |

No live backend, Android device, iOS device, native build, or device performance
verification has been performed in this continuation. Unit/widget and integration
test results here use the repository's test fakes and do not establish live API
parity or production performance. These checks were completed before publication;
the final Git/PR status is reported separately.

## Review outcome

The independent reviewer re-read the history generation guard and its controlled
future tests and found the reported P2 resolved. The follow-up A5 review found two
additional P2 bugs; re-review confirmed both fixes and regression coverage.
No further substantive findings were reported in these reviewed diffs. Root
reviewed and integrated agent changes and observed the checks listed above.

Local command logs for this run are in `/private/tmp/40study-mobile-rest-*.log`.
These are temporary verification artifacts, not committed project files.
