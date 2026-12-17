classdef tUnrelatedWarningScenarioTest < matlab.unittest.TestCase
    %TUNRELATEDWARNINGSCENARIOTEST Warning scenario test.

    % Copyright 2026 The MathWorks, Inc.

    methods ( Test )

        function tTestUnrelatedWarning( testCase )

            warning( "FailOnSpecificWarningsPluginTest:Other", ...
                "Other warning." );

            testCase.verifyTrue( true );

        end % tTestUnrelatedWarning

    end % methods ( Test )

end % classdef
