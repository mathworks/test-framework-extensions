classdef ( SharedTestFixtures = {TargetWarningSharedFixture} ) ...
        tSharedFixtureWarningScenarioTest < matlab.unittest.TestCase
    %TSHAREDFIXTUREWARNINGSCENARIOTEST Test shared-fixture setup warnings.

    % Copyright 2026 The MathWorks, Inc.

    methods ( Test )

        function tTestBody( testCase )

            testCase.verifyTrue( true );

        end % tTestBody

    end % methods ( Test )

end % classdef
