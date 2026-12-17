classdef IsEquivalentText < matlab.unittest.constraints.BooleanConstraint
    %ISEQUIVALENTTEXT Boolean constraint that determines if a text array
    %(string or cellstr) is equal to an expected text array. Size and/or
    %orientation is also ignored: the two arrays are compared as column
    %vectors.

    % Copyright 2026 The MathWorks, Inc.

    properties ( SetAccess = private )
        % Test array with the expected value.
        ArrayWithExpectedValue(:, 1) string
    end % properties ( SetAccess = private )

    methods

        function obj = IsEquivalentText( txt )

            % Check and assign the constructor input arguments.
            arguments ( Input )
                % The test array (convertible to string).
                txt(:, :) string
            end % arguments ( Input )

            obj.ArrayWithExpectedValue = txt(:);

        end % IsEquivalentText

        function tf = satisfiedBy( obj, actual )

            tf = obj.isArrayMatchingExpected( actual );

        end % satisfiedBy

        function diag = getDiagnosticFor( obj, actual )

            % Format a string diagnostic for the constraint.
            if obj.isArrayMatchingExpected( actual )
                status = "passed.";
            else
                status = "failed.";
            end % if

            diag = matlab.unittest.diagnostics.StringDiagnostic( ...
                "IsEquivalentText " + status );

        end % getDiagnosticFor

    end % methods

    methods ( Access = protected )

        function diag = getNegativeDiagnosticFor( obj, actual )

            % Format a negative string diagnostic for the constraint.
            import matlab.unittest.diagnostics.StringDiagnostic

            if obj.isArrayMatchingExpected( actual )
                diag = StringDiagnostic( sprintf( ...
                    "Negated IsEquivalentText failed.\nActual and " + ...
                    "expected values were the same but should not" + ...
                    " have been." ) );
            else
                diag = ...
                    StringDiagnostic( "Negated IsEquivalentText passed." );
            end % if

        end % getNegativeDiagnosticFor

    end % methods ( Access = protected )

    methods ( Access = private )

        function tf = isArrayMatchingExpected( obj, actual )

            % Convert the actual value to a column vector of strings. Deal
            % with char matrices separately.
            if ischar( actual ) && ~isrow( actual )
                actual = string( actual );
            else
                actual = convertCharsToStrings( actual );
            end % if

            actual = actual(:);

            % Create an IsEqualTo constraint.
            iseqto = matlab.unittest.constraints.IsEqualTo( ...
                obj.ArrayWithExpectedValue );

            % Does the actual value satisfy the constraint, when converted
            % to a string column?
            tf = iseqto.satisfiedBy( actual(:) );

        end % isArrayMatchingExpected

    end % methods ( Access = private )

end % classdef
