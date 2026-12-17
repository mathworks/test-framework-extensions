classdef FigureFixture < matlab.unittest.fixtures.Fixture
    %FIGUREFIXTURE Custom test fixture.

    % Copyright 2026 The MathWorks, Inc.

    properties ( SetAccess = private )
        % Test figure.
        Figure(:, 1) matlab.ui.Figure {mustBeScalarOrEmpty}
        % Figure creation arguments.
        FigureArguments(1, 1) struct
    end % properties ( SetAccess = private )

    methods

        function obj = FigureFixture( namedArgs )
            %FIGUREFIXTURE Construct the FigureFixture, given optional
            %figure name-value pair arguments.

            arguments ( Input )
                namedArgs.?matlab.ui.Figure
            end % arguments ( Input )

            % Record the figure creation arguments.
            obj.FigureArguments = namedArgs;

            % Add descriptions.
            obj.SetupDescription = "Create a new uifigure.";
            obj.TeardownDescription = "Delete the uifigure.";

        end % FigureFixture

        function setup( obj )

            % Create a new figure.
            obj.Figure = uifigure( obj.FigureArguments );

            % Define the teardown action.
            obj.addTeardown( @delete, obj.Figure )

        end % setup

    end % methods

    methods ( Access = protected )

        function tf = isCompatible( obj, otherObj )

            tf = obj.Figure == otherObj.Figure;

        end % isCompatible

    end % methods ( Access = protected )

end % classdef
