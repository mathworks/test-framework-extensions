classdef tTargetWarningScenarioTest < matlab.unittest.TestCase
    %TTARGETWARNINGSCENARIOTEST Warning scenario test.

    % Copyright 2026 The MathWorks, Inc.

    methods ( Test )

        function tTestTargetWarning( testCase )

            warning( "FailOnSpecificWarningsPluginTest:Target", ...
                "Target warning." );

            testCase.verifyTrue( true );

        end % tTestTargetWarning

    end % methods ( Test )

end % classdef
