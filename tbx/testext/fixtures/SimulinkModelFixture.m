classdef SimulinkModelFixture < matlab.unittest.fixtures.Fixture
    %SIMULINKMODELFIXTURE Load a model and close it if loaded by the
    %fixture.

    % Copyright 2026 The MathWorks, Inc.

    properties ( SetAccess = private )
        ModelName(1, 1) string
    end % properties ( SetAccess = private )

    methods

        function obj = SimulinkModelFixture( modelName )

            arguments ( Input )
                modelName(1, 1) string
            end % arguments ( Input )

            obj.ModelName = modelName;

        end % SimulinkModelFixture

        function setup( obj )

            if ~bdIsLoaded( obj.ModelName )
                load_system( obj.ModelName )
                obj.addTeardown( @close_system, obj.ModelName )
            end % if

        end % setup

    end % methods

    methods ( Access = protected )

        function tf = isCompatible( obj, otherObj )

            tf = obj.ModelName == otherObj.ModelName;

        end % isCompatible

    end % methods ( Access = protected )

end % classdef
