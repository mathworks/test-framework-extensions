classdef tTestClassSetupWarningScenarioTest < matlab.unittest.TestCase
    %TTESTCLASSSETUPWARNINGSCENARIOTEST Warning scenario test.

    % Copyright 2026 The MathWorks, Inc.

    methods ( TestClassSetup )

        function issueSetupWarning( ~ )

            warning( "FailOnSpecificWarningsPluginTest:Target", ...
                "Test class setup target warning." );

        end % issueSetupWarning

    end % methods ( TestClassSetup )

    methods ( Test )

        function tTestBody( testCase )

            testCase.verifyTrue( true );

        end % tTestBody

    end % methods ( Test )

end % classdef
