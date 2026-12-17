classdef tIsEquivalentText < matlab.unittest.TestCase
    %TISEQUIVALENTTEXT Tests for IsEquivalentText.

    % Copyright 2026 The MathWorks, Inc.

    methods ( Test )

        function tIdenticalStrings( testCase )

            expVal = ["foo", "bar"];
            actVal = ["foo", "bar"];
            testCase.verifyThat( actVal, IsEquivalentText( expVal ) )

        end % tIdenticalStrings

        function tDifferentStrings( testCase )

            expVal = ["foo", "bar"];
            actVal = ["foo", "baz"];
            testCase.verifyThat( actVal, ~IsEquivalentText( expVal ) )

        end % tDifferentStrings

        function tOrientationIgnored( testCase )

            expVal = ["foo", "bar"];
            actVal = ["foo"; "bar"]; % column vector
            testCase.verifyThat( actVal, IsEquivalentText( expVal ) )

        end % tOrientationIgnored

        function tCellstrInput( testCase )

            expVal = ["foo", "bar"];
            actVal = {'foo', 'bar'}; % cellstr
            testCase.verifyThat( actVal, IsEquivalentText( expVal ) )

        end % tCellstrInput

        function tCharArrayInput( testCase )

            expVal = ["foo", "bar"];
            actVal = char( 'foo', 'bar' ); % 2x3 char array
            testCase.verifyThat( actVal, IsEquivalentText( expVal ) )

        end % tCharArrayInput

        function tSizeMismatch( testCase )

            expVal = ["foo", "bar"];
            actVal = ["foo", "bar", "baz"];
            testCase.verifyThat( actVal, ~IsEquivalentText( expVal ) )

        end % tSizeMismatch

        function tOrderMatters( testCase )

            expVal = ["foo", "bar"];
            actVal = ["bar", "foo"];
            testCase.verifyThat( actVal, ~IsEquivalentText( expVal ) )

        end % tOrderMatters

        function tNegatedConstraintPasses( testCase )

            expVal = ["foo", "bar"];
            actVal = ["baz", "qux"];
            testCase.verifyThat( actVal, ~IsEquivalentText( expVal ) )

        end % tNegatedConstraintPasses

    end % methods ( Test )

end % classdef
