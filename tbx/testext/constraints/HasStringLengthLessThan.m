classdef HasStringLengthLessThan < ...
        matlab.unittest.constraints.BooleanConstraint
    %HASSTRINGLENGTHLESSTHAN Check an exclusive string-length limit.

    % Copyright 2026 The MathWorks, Inc.

    properties ( SetAccess = private )
        MaximumStringLength(1, 1) double = namelengthmax()
    end % properties ( SetAccess = private )

    methods

        function obj = HasStringLengthLessThan( maxVal )

            arguments ( Input )
                maxVal(1, 1) double = namelengthmax()
            end % arguments ( Input )

            obj = obj@matlab.unittest.constraints.BooleanConstraint;
            obj.MaximumStringLength = maxVal;

        end % HasStringLengthLessThan

        function tf = satisfiedBy( obj, actVal )

            arguments ( Input )
                obj(1, 1) HasStringLengthLessThan
                actVal string
            end % arguments ( Input )

            tf = all( obj.isWithinLimit( actVal ), "all" );

        end % satisfiedBy

        function diag = getDiagnosticFor( obj, actVal )

            arguments ( Input )
                obj(1, 1) HasStringLengthLessThan
                actVal string
            end % arguments ( Input )

            import matlab.unittest.diagnostics.StringDiagnostic

            if obj.satisfiedBy( actVal )
                diag = StringDiagnostic( "Constraint satisfied" );
            else
                failedSubset = actVal( ~obj.isWithinLimit( actVal ) );
                failedSubsetStrList = strjoin( failedSubset(:), ...
                    newline() );
                diag = StringDiagnostic( ...
                    "The following strings have lengths " + ...
                    "greater than " + ...
                    "or equal to " + obj.MaximumStringLength + ":" + ...
                    newline() + failedSubsetStrList );
            end % if

        end % getDiagnosticFor

    end % methods

    methods ( Access = protected )

        function diag = getNegativeDiagnosticFor( obj, actVal )

            arguments ( Input )
                obj(1, 1) HasStringLengthLessThan
                actVal string
            end % arguments ( Input )

            import matlab.unittest.diagnostics.StringDiagnostic

            if ~obj.satisfiedBy( actVal )
                diag = StringDiagnostic( "Constraint satisfied" );
            else
                failedSubset = actVal( obj.isWithinLimit( actVal ) );
                failedSubsetStrList = strjoin( failedSubset(:), ...
                    newline() );
                diag = StringDiagnostic( ...
                    "Negated HasStringLengthLessThan failed. " + ...
                    "All strings have lengths less than " + ...
                    obj.MaximumStringLength + ":" + newline() + ...
                    failedSubsetStrList );
            end % if

        end % getNegativeDiagnosticFor

    end % methods ( Access = protected )

    methods ( Access = private )

        function tfArray = isWithinLimit( obj, actVal )

            tfArray = strlength( actVal ) < obj.MaximumStringLength;

        end % isWithinLimit

    end % methods ( Access = private )

end % classdef
