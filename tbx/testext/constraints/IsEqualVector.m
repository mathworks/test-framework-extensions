classdef IsEqualVector < matlab.unittest.constraints.BooleanConstraint
    %ISEQUALVECTOR Boolean constraint that determines if a given vector is
    %equal to an expected vector, up to orientation.

    % Copyright 2026 The MathWorks, Inc.

    properties ( SetAccess = private )
        % Test vector with the expected value.
        VectorWithExpectedValue(:, 1)
        % Absolute tolerance value.
        AbsoluteTolerance(1, 1) ...
            matlab.unittest.constraints.AbsoluteTolerance = 0
        % Relative tolerance value.
        RelativeTolerance(1, 1) ...
            matlab.unittest.constraints.RelativeTolerance = 0
    end % properties ( SetAccess = private )

    methods

        function obj = IsEqualVector( vector, namedArgs )

            % Check and assign the constructor input arguments.
            arguments ( Input )
                % The test value (a vector).
                vector(:, 1) = NaN
                % Absolute tolerance used for comparison with the actual
                % value.
                namedArgs.AbsTol(1, 1) ...
                    matlab.unittest.constraints.AbsoluteTolerance = 0
                % Relative tolerance used for comparison with the actual
                % value.
                namedArgs.RelTol(1, 1) ...
                    matlab.unittest.constraints.RelativeTolerance = 0
            end % arguments ( Input )

            obj.VectorWithExpectedValue = vector;
            obj.AbsoluteTolerance = namedArgs.AbsTol;
            obj.RelativeTolerance = namedArgs.RelTol;

        end % IsEqualVector

        function tf = satisfiedBy( obj, actual )

            tf = obj.isVectorMatchingExpected( actual );

        end % satisfiedBy

        function diag = getDiagnosticFor( obj, actual )

            % Format a string diagnostic for the constraint.
            import matlab.unittest.diagnostics.StringDiagnostic

            if obj.isVectorMatchingExpected( actual )

                diag = StringDiagnostic( "IsEqualVector passed." );

            else

                diag = StringDiagnostic( sprintf( ...
                    "IsEqualVector failed.\nActual value: " + ...
                    "[%s]\nExpected value: [%s]", ...
                    num2str( actual(:).' ), ...
                    num2str( obj.VectorWithExpectedValue(:).' ) ) );

            end % if

        end % getDiagnosticFor

    end % methods

    methods ( Access = protected )

        function diag = getNegativeDiagnosticFor( obj, actual )

            % Format a negative string diagnostic for the constraint.
            import matlab.unittest.diagnostics.StringDiagnostic

            if obj.isVectorMatchingExpected( actual )

                diag = StringDiagnostic( sprintf( ...
                    "Negated IsEqualVector failed.\nActual and " + ...
                    "expected values were the same but should not" + ...
                    " have been." ) );

            else

                diag = StringDiagnostic( "Negated IsEqualVector passed." );

            end % if

        end % getNegativeDiagnosticFor

    end % methods ( Access = protected )

    methods ( Access = private )

        function tf = isVectorMatchingExpected( obj, actual )

            % Is the provided value a vector?
            assert( isvector( actual ) || isempty( actual ), ...
                "IsEqualVector:ActualNotVector", ...
                "The provided value is not a vector." )

            % Create an IsEqualTo constraint with the given tolerance.
            import matlab.unittest.constraints.*
            iseqto = IsEqualTo( obj.VectorWithExpectedValue, ...
                "Within", obj.AbsoluteTolerance | ...
                obj.RelativeTolerance );

            % Does the actual value satisfy the constraint, when converted
            % to a column?
            tf = iseqto.satisfiedBy( actual(:) );

        end % isVectorMatchingExpected

    end % methods ( Access = private )

end % classdef
