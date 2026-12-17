classdef tTestClassTeardownWarningScenarioTest < matlab.unittest.TestCase
    %TTESTCLASSTEARDOWNWARNINGSCENARIOTEST Warning scenario test.

    % Copyright 2026 The MathWorks, Inc.

    methods ( TestClassTeardown )

        function issueTeardownWarning( ~ )

            warning( "FailOnSpecificWarningsPluginTest:Target", ...
                "Test class teardown target warning." );

        end % issueTeardownWarning

    end % methods ( TestClassTeardown )

    methods ( Test )

        function tTestBody( testCase )

            testCase.verifyTrue( true );

        end % tTestBody

    end % methods ( Test )

end % classdef
