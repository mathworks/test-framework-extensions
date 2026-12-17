classdef tFigureFixture < matlab.unittest.TestCase
    %TFIGUREFIXTURE Tests for FigureFixture.

    % Copyright 2026 The MathWorks, Inc.

    methods ( Test )

        function tCreatesAndCleansUpFigure( testCase )

            fx = FigureFixture();
            testCase.addTeardown( @() delete( fx ) )
            fx.setup()
            fig = fx.Figure;
            testCase.assertClass( fig, "matlab.ui.Figure" )
            testCase.assertTrue( isscalar( fig ) && isvalid( fig ) )

            delete( fx )
            testCase.verifyFalse( isvalid( fig ), ...
                "Deleting the fixture must delete its figure." )

        end % tCreatesAndCleansUpFigure

        function tPassesInputArgsToFigure( testCase )

            fx = FigureFixture( "Color", "blue" );
            testCase.applyFixture( fx );

            testCase.verifyEqual( fx.Figure.Color, [0 0 1] )

        end % tPassesInputArgsToFigure

    end % methods ( Test )

end % classdef
