# `FailOnSpecificWarningsPlugin`

A custom MATLAB unit test plugin that fails tests when selected warning identifiers are issued.

## Overview

`FailOnSpecificWarningsPlugin` is a subclass of [`matlab.unittest.plugins.QualifyingPlugin`](https://www.mathworks.com/help/matlab/ref/matlab.unittest.plugins.qualifyingplugin-class.html) that records warnings during test execution and fails tests only for warning identifiers that you specify. Warnings verified with [`verifyWarning`](https://www.mathworks.com/help/matlab/ref/matlab.unittest.qualifications.verifiable.verifywarning.html) are treated as expected and do not fail the test.

## Choosing a Warning Check

Use `FailOnSpecificWarningsPlugin` when selected warnings must cause
failure throughout the suite run by a test runner, including test and
fixture setup and teardown. Adding the plugin once applies that policy
to every test in the suite.

Use `verifyWarningFree` within a test to check one function call. It
produces a qualification failure if that call issues **any** warning.
The built-in `FailOnWarningsPlugin` applies a similar all-warning policy
across a suite, with support for ignoring selected identifiers and
excluding warnings verified as expected.

Use [`DoesNotIssueWarnings`](DoesNotIssueWarnings.md) with `verifyThat`
when one function call must avoid **specific** warning identifiers but
other warnings are allowed.

| Check | Scope | Warnings that cause failure |
|-------|-------|-----------------------------|
| [`verifyWarningFree`](https://www.mathworks.com/help/matlab/ref/matlab.unittest.qualifications.verifiable.verifywarningfree.html) | One function call at a test point | Any issued warning. |
| [`FailOnWarningsPlugin`](https://www.mathworks.com/help/matlab/ref/matlab.unittest.plugins.failonwarningsplugin-class.html) | Suite run by its runner, including setup and teardown | Issued warnings, except ignored identifiers and warnings verified as expected. |
| `FailOnSpecificWarningsPlugin` | Suite run by its runner, including setup and teardown | Configured identifiers, except warnings verified as expected. |
| [`DoesNotIssueWarnings`](DoesNotIssueWarnings.md) | One function call at a test point | Configured identifiers, including warnings verified inside the call. |

For example, use the plugin to reject `myCode:UnexpectedWarning` anywhere
in the suite. Use `testCase.verifyWarningFree( @() myOperation() )` when
one operation must issue no warnings. To allow unrelated warnings for
that operation, use:

```text
testCase.verifyThat( @() myOperation(), ...
    DoesNotIssueWarnings( "myCode:UnexpectedWarning" ) )
```

## Properties

| Property             | Access    | Description                                  |
|----------------------|-----------|----------------------------------------------|
| `WarningIdentifiers` | Read-only | Warning identifiers that cause test failure. |

## Constructor

### `FailOnSpecificWarningsPlugin(identifiers)`

- **Description**: Constructs a plugin that fails tests when any warning identifier in `identifiers` is issued.
- **Inputs**:
  - `identifiers` (text): Warning identifier or vector of warning identifiers to fail on.

```matlab
plugin = FailOnSpecificWarningsPlugin( "myComponent:DeprecatedWorkflow" );
plugin = FailOnSpecificWarningsPlugin( [
"myComponent:DeprecatedWorkflow"
"myComponent:SlowFallback"
] );
```

## Example

```text
import matlab.unittest.TestRunner

suite = testsuite( "myTestClass" );
runner = TestRunner.withTextOutput;
runner.addPlugin( FailOnSpecificWarningsPlugin( ...
    "myCode:UnexpectedWarning" ) );

results = runner.run( suite );
```

## Plugin Behavior

- **Fails a test if**:
  A warning with one of the configured identifiers is issued during test method setup, test method execution, test method teardown, test class setup, test class teardown, shared fixture setup, or shared fixture teardown.
- **Does not fail a test for warnings if**:
  No configured warning is issued, a warning has a different identifier, or the configured warning is expected with `verifyWarning`.

## See Also

- [`matlab.unittest.plugins.QualifyingPlugin`](https://www.mathworks.com/help/matlab/ref/matlab.unittest.plugins.qualifyingplugin-class.html)
- [`matlab.unittest.TestRunner`](https://www.mathworks.com/help/matlab/ref/matlab.unittest.testrunner-class.html)
- [`verifyWarning`](https://www.mathworks.com/help/matlab/ref/matlab.unittest.qualifications.verifiable.verifywarning.html)
- [`verifyWarningFree`](https://www.mathworks.com/help/matlab/ref/matlab.unittest.qualifications.verifiable.verifywarningfree.html)
- [`matlab.unittest.plugins.FailOnWarningsPlugin`](https://www.mathworks.com/help/matlab/ref/matlab.unittest.plugins.failonwarningsplugin-class.html)
- [`DoesNotIssueWarnings`](DoesNotIssueWarnings.md)
