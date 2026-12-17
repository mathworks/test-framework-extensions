classdef tMatchesStatistically < matlab.unittest.TestCase
    %TMATCHESSTATISTICALLY Tests for MatchesStatistically.

    % Copyright 2026 The MathWorks, Inc.

    methods ( Test )

        function tVerifyArraysMatch( testCase )
            % By default, the Percentage input is 100% and
            % MatchesStatistically is equivalent to IsEqualTo.
            A = 1:10;
            B = ( 1:10 ) + 0.5;

            testCase.verifyThat( A, MatchesStatistically( B, "AbsTol", ...
                1 ) );

        end % tVerifyArraysMatch

        function tArraysMatchWithZeroTolerance( testCase )
            % 90% of the elements are required to be perfectly equal.
            A = [1 2 3 4 1000 6 7 8 9 10];
            B = 1:10;

            testCase.verifyThat( A, MatchesStatistically( B, ...
                "Percentage", 90 ) );

        end % tArraysMatchWithZeroTolerance

        function tArraysDoNotMatch( testCase )

            A = 1:10;
            B = [100 100 100 4:10];

            constr = MatchesStatistically( B, "AbsTol", 1 );
            diag = constr.getDiagnosticFor( A );

            expectedText = "MatchesStatistically failed." + newline() + ...
                "Percentage of elements matching: 70% " + newline() + ...
                "Required percentage: 100%";
            testCase.verifyThat( diag.DiagnosticText, ...
                IsEquivalentText( expectedText ) );

        end % tArraysDoNotMatch

        function tOrientationDoesNotChangeMatchingPercentage( testCase )

            constraint = MatchesStatistically( [1 1 2], ...
                "Percentage", 90 );
            testCase.verifyFalse( constraint.satisfiedBy( [1; 2; 2] ) )
            testCase.verifyTrue( constraint.satisfiedBy( [1; 1; 2] ) )

        end % tOrientationDoesNotChangeMatchingPercentage

        function tRelativeToleranceSupportsElementValues( testCase )

            constraint = MatchesStatistically( [100 200 300], ...
                "RelTol", [0.02 0.01 0.01] );
            testCase.verifyTrue( constraint.satisfiedBy( ...
                [101; 201; 301] ) )

        end % tRelativeToleranceSupportsElementValues

        function tNegativePercentageIsRejected( testCase )

            testCase.verifyError( @() MatchesStatistically( [1 2], ...
                "Percentage", -1 ), "MATLAB:validators:mustBeNonnegative" )

        end % tNegativePercentageIsRejected

        function tEmptyVectorsMatch( testCase )

            testCase.verifyTrue( MatchesStatistically( ...
                [] ).satisfiedBy( ...
                [] ) )

        end % tEmptyVectorsMatch

        function tLengthMismatchAndMatrixFail( testCase )

            constraint = MatchesStatistically( [1 2] );
            testCase.verifyFalse( constraint.satisfiedBy( [1 2 3] ) )
            testCase.verifyFalse( constraint.satisfiedBy( [1 2; 1 2] ) )

        end % tLengthMismatchAndMatrixFail

    end % methods ( Test )

end % classdef
