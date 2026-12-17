classdef tHasStringLengthLessThan < matlab.unittest.TestCase
    %THASSTRINGLENGTHLESSTHAN Tests for HasStringLengthLessThan.

    % Copyright 2026 The MathWorks, Inc.

    methods ( Test )

        function tShortScalarPasses( testCase )

            isShort = HasStringLengthLessThan( 50 );

            testCase.verifyThat( "Hello World", isShort )

        end % tShortScalarPasses

        function tLongScalarFails( testCase )

            isShort = HasStringLengthLessThan( 4 );

            testCase.verifyThat( "Hello World", ~isShort )

        end % tLongScalarFails

        function tArrayOfShortStringsPass( testCase )

            isShort = HasStringLengthLessThan( 50 );

            testCase.verifyThat( ["Hello" "World" "Foo" "Bah"], isShort )

        end % tArrayOfShortStringsPass

        function tAnyElementOfArrayThatFailsCausesOverallFailure( ...
                testCase )

            isShort = HasStringLengthLessThan( 4 );

            testCase.verifyThat( ["Hello" "World" "Foo" "Bah"], ~isShort )

        end % tAnyElementOfArrayThatFailsCausesOverallFailure

        function tDefaultStringLengthSet( testCase )

            c = HasStringLengthLessThan();

            testCase.verifyEqual( c.MaximumStringLength, namelengthmax() )

        end % tDefaultStringLengthSet

        function tExclusiveLimitRejectsEqualLength( testCase )

            testCase.verifyThat( "abcd", ~HasStringLengthLessThan( 4 ) )

        end % tExclusiveLimitRejectsEqualLength

        function tNegatedDiagnosticExplainsFailure( testCase )

            constraint = ~HasStringLengthLessThan( 10 );
            diagnostic = constraint.getDiagnosticFor( "abc" );
            diagnostic.diagnose()
            testCase.verifyTrue( contains( diagnostic.DiagnosticText, ...
                "All strings have lengths less than 10" ) )

        end % tNegatedDiagnosticExplainsFailure

        function tCharacterInputDiagnosticIncludesWholeString( testCase )

            constraint = HasStringLengthLessThan( 4 );
            diagnostic = constraint.getDiagnosticFor( char( "longName" ) );
            diagnostic.diagnose()
            testCase.verifyTrue( contains( diagnostic.DiagnosticText, ...
                "longName" ) )

        end % tCharacterInputDiagnosticIncludesWholeString

    end % methods ( Test )

end % classdef
