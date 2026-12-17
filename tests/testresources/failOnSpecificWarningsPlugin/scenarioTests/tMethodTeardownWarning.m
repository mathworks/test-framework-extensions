classdef tMethodTeardownWarning < matlab.unittest.TestCase
    %TMETHODTEARDOWNWARNING Issue a warning during method teardown.

    % Copyright 2026 The MathWorks, Inc.

    methods ( TestMethodTeardown )

        function issueWarning( ~ )

            warning( "FailOnSpecificWarningsPluginTest:Target", ...
                "Test method teardown target warning." )

        end % issueWarning

    end % methods ( TestMethodTeardown )

    methods ( Test )

        function tBody( testCase )

            testCase.verifyTrue( true )

        end % tBody

    end % methods ( Test )

end % classdef
