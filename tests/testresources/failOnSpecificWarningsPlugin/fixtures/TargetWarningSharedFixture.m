classdef TargetWarningSharedFixture < matlab.unittest.fixtures.Fixture
    %TARGETWARNINGSHAREDFIXTURE Test helper class.

    % Copyright 2026 The MathWorks, Inc.

    methods

        function setup( ~ )

            warning( "FailOnSpecificWarningsPluginTest:Target", ...
                "Shared fixture target warning." );

        end % setup

    end % methods

end % classdef
