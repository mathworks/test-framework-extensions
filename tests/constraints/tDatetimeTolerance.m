classdef tDatetimeTolerance < matlab.unittest.TestCase
    %TDATETIMETOLERANCE Tests for DatetimeTolerance.

    % Copyright 2026 The MathWorks, Inc.

    methods ( Test )

        function tWithinToleranceReportsEqual( testCase )

            dt1 = datetime( "2020-12-04 09:00:00" );
            dt2 = datetime( "2020-12-04 09:00:10" );

            tol = DatetimeTolerance( seconds( 11 ) );
            isEqWithTol = matlab.unittest.constraints.IsEqualTo( dt2, ...
                "Within", tol );

            testCase.verifyThat( dt1, isEqWithTol )

        end % tWithinToleranceReportsEqual

        function tOutsideToleranceReportsNotEqual( testCase )

            dt1 = datetime( "2020-12-04 09:00:00" );
            dt2 = datetime( "2020-12-04 09:00:10" );

            tol = DatetimeTolerance( seconds( 9 ) );
            isEqWithTol = matlab.unittest.constraints.IsEqualTo( dt2, ...
                "Within", tol );

            testCase.verifyThat( dt1, ~isEqWithTol )

        end % tOutsideToleranceReportsNotEqual

        function tDurationWithinToleranceReportsEqual( testCase )

            d = seconds( [1 3] );

            tol = DatetimeTolerance( seconds( 3 ) );
            isEqWithTol = matlab.unittest.constraints.IsEqualTo( d( ...
                1 ), "Within", tol );

            testCase.verifyThat( d( 2 ), isEqWithTol )

        end % tDurationWithinToleranceReportsEqual

        function tDurationOutsideToleranceReportsNotEqual( testCase )

            d = seconds( [1 3] );

            tol = DatetimeTolerance( seconds( 1 ) );
            isEqWithTol = matlab.unittest.constraints.IsEqualTo( d( ...
                1 ), "Within", tol );

            testCase.verifyThat( d( 2 ), ~isEqWithTol )

        end % tDurationOutsideToleranceReportsNotEqual

        function tNatCausesFailWithDefaultOptions( testCase )

            d = seconds( 1 );
            tol = DatetimeTolerance( seconds( 1 ) );
            isEqWithTol = matlab.unittest.constraints.IsEqualTo( d, ...
                "Within", tol );

            testCase.verifyThat( NaT, ~isEqWithTol )

        end % tNatCausesFailWithDefaultOptions

        function tDiagnosticWorksWithMultipleFailures( testCase )

            dt1 = datetime( "2020-12-04 09:00:00" );
            dt2 = datetime( "2020-12-04 09:00:10" );
            dt3 = datetime( "2020-12-04 09:00:11" );

            tol = DatetimeTolerance( seconds( 1 ) );
            diag = tol.getDiagnosticFor( [dt2 dt3], dt1 );

            expectedTxt = "The datetimes have a difference of " + ...
                "00:00:10,00:00:11. The allowable tolerance is 1 sec";
            testCase.verifyThat( diag.DiagnosticText, ...
                IsEquivalentText( expectedTxt ) )

        end % tDiagnosticWorksWithMultipleFailures

        function tMatrixComparisonReturnsScalar( testCase )

            tol = DatetimeTolerance( seconds( 1 ) );
            actual = seconds( [1 2; 3 4] );
            testCase.verifyTrue( tol.satisfiedBy( actual, actual ) )
            testCase.verifyFalse( tol.satisfiedBy( ...
                actual, seconds( [1 2; 3 6] ) ) )

        end % tMatrixComparisonReturnsScalar

        function tIgnoresMatchingNaTPairs( testCase )

            tol = DatetimeTolerance( seconds( 0 ), "IgnoringNaT", true );
            actual = [datetime( 2026, 1, 1 ), NaT];
            testCase.verifyTrue( tol.satisfiedBy( actual, actual ) )
            testCase.verifyFalse( tol.satisfiedBy( actual, ...
                [datetime( 2026, 1, 1 ), datetime( 2026, 1, 2 )] ) )

        end % tIgnoresMatchingNaTPairs

        function tIgnoringNaTSupportsDurationInputs( testCase )

            tol = DatetimeTolerance( seconds( 1 ), "IgnoringNaT", true );
            testCase.verifyTrue( tol.satisfiedBy( seconds( 1 ), ...
                seconds( 2 ) ) )

        end % tIgnoringNaTSupportsDurationInputs

    end % methods ( Test )

end % classdef
