classdef tSimulinkModelFixture < matlab.unittest.TestCase
    %TSIMULINKMODELFIXTURE Tests for SimulinkModelFixture.

    % Copyright 2026 The MathWorks, Inc.

    properties ( Access = private )
        ModelName(1, 1) string = "testModel"
    end % properties ( Access = private )

    methods ( Test )

        function tFixtureWorks( testCase )

            p = fullfile( testroot(), "testresources", "slmodelfixture" );
            pfx = matlab.unittest.fixtures.PathFixture( p );
            testCase.applyFixture( pfx );

            testCase.assertFalse( bdIsLoaded( testCase.ModelName ) )

            fx = SimulinkModelFixture( testCase.ModelName );
            testCase.applyFixture( fx );

            testCase.verifyTrue( bdIsLoaded( testCase.ModelName ) )

        end % tFixtureWorks

    end % methods ( Test )

    methods ( TestClassTeardown )

        function verifyModelNotLoaded( testCase )

            % Do verification here as fixture teardown doesn't get
            % triggered until test method exit.
            testCase.verifyFalse( bdIsLoaded( testCase.ModelName ) )

        end % verifyModelNotLoaded

    end % methods ( TestClassTeardown )

end % classdef
