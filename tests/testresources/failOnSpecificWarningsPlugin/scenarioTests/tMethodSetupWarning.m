classdef tMethodSetupWarning < matlab.unittest.TestCase
    %TMETHODSETUPWARNING Issue a selected warning during method setup.

    % Copyright 2026 The MathWorks, Inc.

    methods ( TestMethodSetup )

        function issueWarning( ~ )

            warning( "FailOnSpecificWarningsPluginTest:Target", ...
                "Test method setup target warning." )

        end % issueWarning

    end % methods ( TestMethodSetup )

    methods ( Test )

        function tBody( testCase )

            testCase.verifyTrue( true )

        end % tBody

    end % methods ( Test )

end % classdef
