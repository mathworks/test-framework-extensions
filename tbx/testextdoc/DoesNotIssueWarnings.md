# `DoesNotIssueWarnings`

A custom MATLAB unit test constraint that checks that a function call
issues none of the warning identifiers you specify. Other warnings are
allowed.

## Overview

Use `DoesNotIssueWarnings` with `testCase.verifyThat` to check selected
warnings at one test point. Use
[`FailOnSpecificWarningsPlugin`](FailOnSpecificWarningsPlugin.md) to apply
a warning policy across the suite run by a test runner, including setup
and teardown. Use
[`verifyWarningFree`](https://www.mathworks.com/help/matlab/ref/matlab.unittest.qualifications.verifiable.verifywarningfree.html)
when a particular call must issue no warnings at all.

## Constructor

```matlab
constraint = DoesNotIssueWarnings( "myComponent:DeprecatedWorkflow" );
constraint = DoesNotIssueWarnings( [
    "myComponent:DeprecatedWorkflow"
    "myComponent:SlowFallback"
] );
constraint = DoesNotIssueWarnings( "myComponent:DeprecatedWorkflow", ...
    "WhenNargoutIs", 2 );
```

`identifiers` must be a nonempty text scalar or vector, specified as
character text, a string array, or a cell array of character vectors.
Missing, empty, and malformed identifiers are rejected. Each identifier
must contain colon-separated components, each beginning with a letter
and containing only letters, digits, or underscores.

`WhenNargoutIs` specifies how many outputs to request from the checked
function. It defaults to zero and must be a finite, real, nonnegative
integer scalar.

## Properties

| Property | Access | Description |
|----------|--------|-------------|
| `WarningIdentifiers` | Read-only | Warning identifiers that must not be issued, stored as a string row vector. |
| `Nargout` | Read-only | Number of outputs requested from the function. |
| `FunctionOutputs` | Read-only | Cell row vector of outputs from the latest completed function call; initially empty. |

## Usage Examples

### Allow unrelated warnings

```matlab
testCase = matlab.unittest.TestCase.forInteractiveUse;
constraint = DoesNotIssueWarnings( "myComponent:DeprecatedWorkflow" );
testCase.verifyThat( @() warning( "myComponent:SlowFallback", ...
    "Using a slower fallback." ), constraint )
```

This verification passes because the issued warning has a different
identifier.

### Fail for a configured warning

The following verification fails. It is shown as a display-only example.

```text
testCase.verifyThat( @() warning( "myComponent:DeprecatedWorkflow", ...
    "Using a deprecated workflow." ), constraint, ...
    "The operation must avoid the deprecated workflow." )
```

### Retrieve function outputs

```matlab
constraint = DoesNotIssueWarnings( "myComponent:DeprecatedWorkflow", ...
    "WhenNargoutIs", 2 );
testCase.verifyThat( @() size( zeros( 2, 3 ) ), constraint )
outputs = constraint.FunctionOutputs;
rows = outputs{1}
columns = outputs{2}
```

The function is called with two outputs, and `FunctionOutputs` contains
`{2, 3}`. Outputs are retained even when a configured warning causes the
qualification to fail, provided the function returns normally.

## Constraint Behavior

- **Satisfied if** the actual value is a scalar function handle and its
  invocation issues none of the configured warning identifiers.
- **Fails if** any configured identifier is issued, including repeated
  occurrences or warnings mixed with unrelated warnings.
- **Expected warnings still count**: a configured warning verified with
  `verifyWarning` inside the checked call causes this constraint to fail.
  This differs from `FailOnSpecificWarningsPlugin`, which excludes
  warnings verified as expected.
- Each qualification executes the function once. Diagnostics reuse the
  latest evaluation of the same handle. Reusing the constraint in a new
  qualification executes the function again; requesting diagnostics for
  an uncached handle executes that handle once.
- Function exceptions propagate. New evaluations clear previous results
  and outputs, and warning capture stops even when the function throws.
- The constraint does not change warning settings. It checks warnings
  issued during the call; it does not enable suppressed warnings.

## See Also

- [`FailOnSpecificWarningsPlugin`](FailOnSpecificWarningsPlugin.md)
- [`verifyThat`](https://www.mathworks.com/help/matlab/ref/matlab.unittest.qualifications.verifiable.verifythat.html)
- [`verifyWarningFree`](https://www.mathworks.com/help/matlab/ref/matlab.unittest.qualifications.verifiable.verifywarningfree.html)
- [`verifyWarning`](https://www.mathworks.com/help/matlab/ref/matlab.unittest.qualifications.verifiable.verifywarning.html)
