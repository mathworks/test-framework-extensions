classdef tExpectedTargetWarningScenarioTest < matlab.unittest.TestCase
    %TEXPECTEDTARGETWARNINGSCENARIOTEST Warning scenario test.

    % Copyright 2026 The MathWorks, Inc.

    methods ( Test )

        function tTestExpectedTargetWarning( testCase )

            testCase.verifyWarning( @() issueTargetWarning, ...
                "FailOnSpecificWarningsPluginTest:Target" );

        end % tTestExpectedTargetWarning

    end % methods ( Test )

end % classdef

function issueTargetWarning()

warning( "FailOnSpecificWarningsPluginTest:Target", ...
    "Expected target warning." );

end % issueTargetWarning
