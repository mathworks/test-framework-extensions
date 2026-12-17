classdef tGridLayoutFixture < matlab.unittest.TestCase
    %TGRIDLAYOUTFIXTURE Tests for GridLayoutFixture.

    % Copyright 2026 The MathWorks, Inc.

    properties ( Access = private )
        % Test figure.
        Figure(:, 1) matlab.ui.Figure {mustBeScalarOrEmpty}
    end % properties ( Access = private )

    methods ( TestClassSetup )

        function applyFigureFixture( testCase )

            fixture = testCase.applyFixture( FigureFixture() );
            testCase.Figure = fixture.Figure;

        end % applyFigureFixture

    end % methods ( TestClassSetup )

    methods ( Test )

        function tCreatesAndCleansUpGridLayout( testCase )

            fixture = GridLayoutFixture( "Parent", testCase.Figure );
            testCase.addTeardown( @() delete( fixture ) )
            fixture.setup()
            testCase.verifyTrue( isscalar( fixture.GridLayout ) && ...
                isa( fixture.GridLayout, ...
                "matlab.ui.container.GridLayout" ) && ...
                isvalid( fixture.GridLayout ) )

            layout = fixture.GridLayout;
            delete( fixture )
            testCase.verifyFalse( isvalid( layout ), ...
                "Deleting the fixture must delete its grid layout." )

        end % tCreatesAndCleansUpGridLayout

        function tPassesInputArgsToGridLayout( testCase )

            fixture = GridLayoutFixture( "Parent", testCase.Figure, ...
                "RowHeight", "1x", ...
                "ColumnWidth", ["fit", "1x"], ...
                "Padding", 5 );
            testCase.applyFixture( fixture );

            testCase.verifySameHandle( fixture.GridLayout.Parent, ...
                testCase.Figure )
            testCase.verifyThat( fixture.GridLayout.RowHeight, ...
                IsEquivalentText( "1x" ) )
            testCase.verifyThat( fixture.GridLayout.ColumnWidth, ...
                IsEquivalentText( ["fit", "1x"] ) )
            testCase.verifyEqual( fixture.GridLayout.Padding, ...
                5 * ones( 1, 4 ) )

        end % tPassesInputArgsToGridLayout

    end % methods ( Test )

end % classdef
