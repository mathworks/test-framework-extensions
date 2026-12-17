classdef tSecondWarningScenarioTest < matlab.unittest.TestCase
    %TSECONDWARNINGSCENARIOTEST Warning scenario test.

    % Copyright 2026 The MathWorks, Inc.

    methods ( Test )

        function tTestSecondWarning( testCase )

            warning( "FailOnSpecificWarningsPluginTest:Second", ...
                "Second warning." );

            testCase.verifyTrue( true );

        end % tTestSecondWarning

    end % methods ( Test )

end % classdef
