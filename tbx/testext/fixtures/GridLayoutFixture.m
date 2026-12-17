classdef GridLayoutFixture < matlab.unittest.fixtures.Fixture
    %GRIDLAYOUTFIXTURE Custom test fixture for creating a grid layout.

    % Copyright 2026 The MathWorks, Inc.

    properties ( SetAccess = private )
        % Test grid layout.
        GridLayout(:, 1) matlab.ui.container.GridLayout ...
            {mustBeScalarOrEmpty}
        % Grid layout creation arguments.
        GridLayoutArguments(1, 1) struct
    end % properties ( SetAccess = private )

    methods

        function obj = GridLayoutFixture( namedArgs )
            %GRIDLAYOUTFIXTURE Construct the GridLayoutFixture, given
            %optional grid layout name-value pair arguments.

            arguments ( Input )
                namedArgs.?matlab.ui.container.GridLayout
            end % arguments ( Input )

            % Record the grid layout creation arguments.
            obj.GridLayoutArguments = namedArgs;

            % Add descriptions.
            obj.SetupDescription = "Create a new uigridlayout.";
            obj.TeardownDescription = "Delete the uigridlayout.";

        end % GridLayoutFixture

        function setup( obj )

            % Create a new grid layout.
            obj.GridLayout = ...
                uigridlayout( obj.GridLayoutArguments );

            % Define the teardown action.
            obj.addTeardown( @delete, obj.GridLayout )

        end % setup

    end % methods

    methods ( Access = protected )

        function tf = isCompatible( obj, otherObj )

            tf = obj.GridLayout == otherObj.GridLayout;

        end % isCompatible

    end % methods ( Access = protected )

end % classdef
