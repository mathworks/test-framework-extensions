# Toolbox audit

Audited on 17 December 2026 using MATLAB R2026b Update 3 on Windows.
The review covered 50 MATLAB files, including production classes, tests,
test helpers, and the build file, plus 24 Markdown documents including
the README. Confidence in the confirmed fixes is high.

## Confirmed defects corrected

| Area | Finding and correction |
| --- | --- |
| Event diagnostics | `NotifiesEvent` referenced a nonexistent `PropertyName` when an expected event was absent. Its failure diagnostic now describes the event correctly. |
| Listener lifetime | The event constraints left listeners attached to their sources. Evaluation now owns and deletes each listener, including when the evaluated function throws. |
| Event data | `PassesEventData` could access incompatible event-data properties and overwrite a successful match with a later mismatch. It now rejects a different class without accessing its properties and accepts any matching notification. |
| Datetime tolerance | Matrix comparisons could return a nonscalar logical, and `IgnoringNaT` called `isnat` on durations. Comparisons now reduce over all elements and apply NaT handling only to datetimes. Matrix differences are flattened for diagnostics. |
| Statistical matching | Row/column comparisons could expand into matrices and count unrelated element pairs. Vectors and tolerance values now use corresponding elements; relative tolerances use element-wise multiplication. |
| Statistical inputs | Negative percentages were accepted despite the documented 0-100 range. They are rejected. Empty vectors match, and nonnumeric/nonvector actual values fail with a diagnostic. |
| Path diagnostics | `IsSamePathAs` imported the automation diagnostic class. It now uses the unit-test diagnostic API and identifies negated failures correctly. |
| String diagnostics | Negated string-length failures described the opposite condition, and character input could report only its first character. Diagnostics now use the same string conversion as qualification and explain the failing condition. |
| UI fixtures | Cleanup assertions did not prove deletion. They now check saved UI handles after fixture cleanup. Teardown actions capture the UI handle directly instead of dereferencing a potentially deleted fixture. |
| Preference fixtures | Restoring a group left preferences created during the test behind. Restoration now reproduces the complete original group. Compatibility compares requested override values rather than values captured during setup. |
| Parallel fixture tests | Tests changed the global AutoCreate setting without restoring the original setting, and the restoration assertion used the wrong reference value. Both issues are corrected. |

## Formatting and documentation

- Applied four-space indentation, spaces inside call parentheses,
  `arguments ( Input )` declarations, descriptive closing `end` comments,
  consistent blank lines, and a maximum of 75 characters per MATLAB line.
- Standardized production receivers as `obj`, test receivers as `testCase`,
  name-value structures as `namedArgs`, and calls to name, value syntax.
  Inherited method names remain unchanged.
- Renamed test classes and files to the `t<Subject>` convention using
  MATLAB project APIs. Added new scenario files and their project labels
  through those APIs. Moved the plugin test's unused-instance helper into
  a local function.
- Corrected the missing closing parenthesis in the `IsEqualVector`
  example, the impossible 66.7% partial-match example, missing imports,
  unqualified test superclasses, and failing examples that lacked negation.
- Corrected path-normalization claims, preference setup/restoration and
  compatibility descriptions, grid-layout comments, and the parallel
  fixture's description of pool deletion.
- Separated class definitions into individual sample blocks, documented
  saving them in matching files, and kept class definitions and placeholder
  snippets as display-only examples. Documented event-result caching and
  the fact that negation mutates the constraint handle.
- Corrected local Markdown links and known API link inconsistencies.
  Historical release-note entries were preserved.

## Verification

- Code Analyzer and MATLAB project/version checks pass with no errors,
  warnings, or informational findings.
- Targeted regression tests and the `DependsOn` project suite pass.
  The impacted suite contains 90 tests: 89 passed, zero failed, and one
  skipped because it tests non-Windows path case sensitivity.
- `buildtool test` produces JUnit and Cobertura XML reports in
  `.buildtool`. A full validation run of the build-plan test task also
  passed with the same 90-test result. Filtering was disabled in memory
  for that run; the build file retains impacted-test execution.
  The saved full-suite coverage is 78.8% of executable lines and 60.5%
  of branches.
- `buildtool doc` generates HTML, the table of contents, and the search
  index successfully. No generated documentation error output was found.
- MATLAB parsed all 36 documentation code blocks without syntax errors.
  All 77 local Markdown links resolve. MATLAB line lengths and whitespace
  checks pass, as does `git diff --check`.

## Remaining validation limits

- `FailOnSpecificWarningsPlugin` depends on MATLAB internal warning APIs.
  Its lifecycle tests pass on R2026b; the existing cross-release CI matrix
  must establish compatibility with the other supported releases.
- The Unix path case-sensitivity test requires a non-Windows runner.
  External documentation URLs were inspected but not comprehensively
  checked over the network.
- Class examples were syntax-checked; the documentation build does not
  execute display-only class definitions or placeholder examples.
  Coverage is partial and does not establish that every behavioral edge
  case is tested. The toolbox was not packaged or published during this
  audit.
