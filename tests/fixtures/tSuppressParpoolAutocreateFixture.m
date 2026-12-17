classdef tSuppressParpoolAutocreateFixture < matlab.unittest.TestCase
    %TSUPPRESSPARPOOLAUTOCREATEFIXTURE Tests for
    %SuppressParpoolAutocreateFixture.

    % Copyright 2026 The MathWorks, Inc.

    methods ( Test )

        function tDisablesAutoCreate( testCase )

            % Get the parallel settings
            ps = parallel.Settings();
            originalAutoCreate = ps.Pool.AutoCreate;
            testCase.addTeardown( @() restoreAutoCreate( ...
                originalAutoCreate ) )

            % Ensure it's true for testing purposes
            ps.Pool.AutoCreate = true;

            % Apply the fixture
            fixture = SuppressParpoolAutocreateFixture();
            testCase.applyFixture( fixture );

            % Check that AutoCreate is now false
            testCase.verifyFalse( ps.Pool.AutoCreate, ...
                "AutoCreate should be false after applying the fixture." )

        end % tDisablesAutoCreate

        function tRestoresAutoCreate( testCase )

            % Get the parallel settings
            ps = parallel.Settings();
            originalAutoCreate = ps.Pool.AutoCreate;
            testCase.addTeardown( @() restoreAutoCreate( ...
                originalAutoCreate ) )

            % Set to true for this test
            ps.Pool.AutoCreate = true;

            % Apply the fixture
            fixture = SuppressParpoolAutocreateFixture();
            testCase.applyFixture( fixture );

            % Simulate test end (teardown)
            fixture.teardown()

            % Check that AutoCreate is restored
            testCase.verifyTrue( ps.Pool.AutoCreate, ...
                "AutoCreate should be restored after fixture teardown." )

        end % tRestoresAutoCreate

    end % methods ( Test )

end % classdef

function restoreAutoCreate( value )

settings = parallel.Settings();
settings.Pool.AutoCreate = value;

end % restoreAutoCreate
