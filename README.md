# Test Framework Extensions Toolbox

[![View Test Framework Extensions Toolbox on File Exchange](readme/matlab-file-exchange.svg)](https://www.mathworks.com/matlabcentral/fileexchange/183681-test-framework-extensions-toolbox)
[![Open in MATLAB Online](readme/open-in-matlab-online.svg)](https://matlab.mathworks.com/open/github/v1?repo=mathworks/test-framework-extensions&project=matlab.toml)
[![Test Framework Extensions Actions](https://github.com/mathworks/test-framework-extensions/actions/workflows/testext-ci.yml/badge.svg)](https://github.com/mathworks/test-framework-extensions/actions/workflows/testext-ci.yml)

The Test Framework Extensions toolbox provides a number of custom [constraints](https://www.mathworks.com/help/matlab/ref/matlab.unittest.constraints.constraint-class.html), [fixtures](https://www.mathworks.com/help/matlab/ref/matlab.unittest.fixtures.fixture-class.html), and [plugins](https://www.mathworks.com/help/matlab/ref/matlab.unittest.plugins.testrunnerplugin-class.html) to aid the testing of MATLAB code.

### Constraints

* `DatetimeTolerance` - allow non-exact matching of datetimes and durations.
* `DoesNotIssueWarnings` - check that a function call avoids selected warnings.
* `HasStringLengthLessThan` - check that string length is less than a set value.
* `IsEqualVector` - are two vectors equal irrespective of row or column orientation.
* `IsEquivalentText` - is text equal irrespective of `string`, `char`, or `cellstr` type.
* `IsSamePathAs` - are paths equal irrespective of data type, file separator, and (Windows) capitalization.
* `MatchesStatistically` - are at least a certain percentage of elements equal within a tolerance.
* `NotifiesEvent` - check that a function or method call notifies an event.
* `NotifiesPropertyEvent` - check that a function or method call notifies a property event.
* `PassesEventData` - check that a function or method call notifies an event with custom event data.

### Fixtures

* `FigureFixture` - create a figure and close it on teardown.
* `GridLayoutFixture` - create a grid layout and delete it on teardown.
* `PreferenceFixture` - override a MATLAB preference and restore it on teardown.
* `SimulinkModelFixture` - load a Simulink model and close it on teardown.
* `SuppressParpoolAutocreateFixture` - suppress the automatic creation of parpools and restore the original setting in teardown.

### Plugins

* `FailOnSpecificWarningsPlugin` - fail tests that issue selected warnings.

### Alias

* `Testable` - alias for [`matlab.uitest.TestCase`](https://www.mathworks.com/help/matlab/ref/matlab.uitest.testcase-class.html)

The documentation provides examples of how to use these constraints, fixtures, and plugins.

See also the [database testing framework](https://www.mathworks.com/matlabcentral/fileexchange/77101-database-testing-framework).

## Installation and Getting Started

Test Framework Extensions is provided as a [MATLAB toolbox](https://www.mathworks.com/help/matlab/matlab_prog/create-and-share-custom-matlab-toolboxes.html).

1. Download the latest toolbox file ([`Test_Framework_Extensions.mltbx`](https://github.com/mathworks/test-framework-extensions/releases/latest/download/Test_Framework_Extensions.mltbx)), or an earlier version from the [Releases](https://github.com/mathworks/test-framework-extensions/releases) section on GitHub.
2. Double-click on the toolbox installer (the `Test_Framework_Extensions.mltbx` file) to install the toolbox.
3. Verify the toolbox installation by entering `>> ver testext` at the MATLAB command line.

### [MathWorks](https://www.mathworks.com) Product Requirements

The installed toolbox requires MATLAB R2023b or a later release.

- [MATLAB&reg;](https://www.mathworks.com/products/matlab.html)
- The `SimulinkModelFixture` requires [Simulink&reg;](https://www.mathworks.com/products/simulink.html).
- Usually, you will use the `SuppressParpoolAutocreateFixture` with [Parallel Computing Toolbox&trade;](https://www.mathworks.com/products/parallel-computing.html).

### Building from Source

Opening the TOML project and building from source requires MATLAB R2026b or
a later release. Install [MATLAB DocMaker](https://github.com/mathworks/docmaker)
version 0.8.0 or later before running the build tasks.
From the repository root, open the project with
`openProject("matlab.toml")`, then run `buildtool check` or `buildtool package`.
Packaging runs the tests and builds the documentation, also requiring
Simulink and Parallel Computing Toolbox.

## License
The license is available in the [LICENSE.txt](LICENSE.txt) file in this GitHub repository.

## Community Support
[MATLAB Central](https://www.mathworks.com/matlabcentral)

Copyright 2026 The MathWorks, Inc.
