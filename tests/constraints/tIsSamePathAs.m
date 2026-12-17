classdef tIsSamePathAs < matlab.unittest.TestCase
    %TISSAMEPATHAS Tests for IsSamePathAs.

    % Copyright 2026 The MathWorks, Inc.

    methods ( Test )

        function tEqualStringsPass( testCase )

            p = "C:\Users";
            c = IsSamePathAs( p );

            testCase.verifyThat( p, c )

        end % tEqualStringsPass

        function tCharAndStringComparisonPasses( testCase )

            p = "C:\Users";
            c = IsSamePathAs( p );

            testCase.verifyThat( char( p ), c )

        end % tCharAndStringComparisonPasses

        function tTrailingSlashIgnored( testCase )

            p = "C:\Users";
            c = IsSamePathAs( p );

            testCase.verifyThat( "C:\Users\", c )

        end % tTrailingSlashIgnored

        function tInvariantToFolderSeparators( testCase )

            p = "C:\Users";
            c = IsSamePathAs( p );

            testCase.verifyThat( "C:/Users", c )

        end % tInvariantToFolderSeparators

        function tDifferentPathsFail( testCase )

            p = "C:\Users";
            c = IsSamePathAs( p );

            testCase.verifyThat( "C:\Foo", ~c )

        end % tDifferentPathsFail

        function tWindowsIsCaseInsensitive( testCase )

            testCase.assumeTrue( ispc )

            p = "C:\Users";
            c = IsSamePathAs( p );

            testCase.verifyThat( "C:\USERS", c )

        end % tWindowsIsCaseInsensitive

        function tNonWindowsIsCaseSensitive( testCase )

            testCase.assumeFalse( ispc )

            p = "C:\Users";
            c = IsSamePathAs( p );

            testCase.verifyThat( "C:\USERS", ~c )

        end % tNonWindowsIsCaseSensitive

        function tFailureDiagnosticUsesUnitTestDiagnostic( testCase )

            constraint = IsSamePathAs( "expected/folder" );
            diagnostic = constraint.getDiagnosticFor( "actual/folder" );
            testCase.verifyClass( diagnostic, ...
                "matlab.unittest.diagnostics.StringDiagnostic" )
            diagnostic.diagnose()
            testCase.verifyTrue( contains( diagnostic.DiagnosticText, ...
                "Expected value: expected/folder" ) )

        end % tFailureDiagnosticUsesUnitTestDiagnostic

    end % methods ( Test )

    methods ( Test )

        function tEqualFilePathsPass( testCase )

            p = "C:\Users\file.txt";
            c = IsSamePathAs( p );

            testCase.verifyThat( p, c )

        end % tEqualFilePathsPass

        function tInvariantToSeparatorsInFilePath( testCase )

            p = "C:\Users\file.txt";
            c = IsSamePathAs( p );

            testCase.verifyThat( "C:/Users/file.txt", c )

        end % tInvariantToSeparatorsInFilePath

    end % methods ( Test )

end % classdef
