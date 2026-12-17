classdef TeardownWarningFixture < matlab.unittest.fixtures.Fixture
    %TEARDOWNWARNINGFIXTURE Issue a selected warning during teardown.

    % Copyright 2026 The MathWorks, Inc.

    methods

        function setup( ~ )

            % No setup action is needed for this teardown scenario.

        end % setup

        function teardown( ~ )

            warning( "FailOnSpecificWarningsPluginTest:Target", ...
                "Shared fixture teardown target warning." )

        end % teardown

    end % methods

end % classdef
