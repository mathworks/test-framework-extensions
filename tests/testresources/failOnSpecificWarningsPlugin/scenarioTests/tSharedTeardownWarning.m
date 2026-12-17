classdef ( SharedTestFixtures = {TeardownWarningFixture()} ) ...
        tSharedTeardownWarning < matlab.unittest.TestCase
    %TSHAREDTEARDOWNWARNING Run with a warning from shared teardown.

    % Copyright 2026 The MathWorks, Inc.

    methods ( Test )

        function tBody( testCase )

            testCase.verifyTrue( true )

        end % tBody

    end % methods ( Test )

end % classdef
