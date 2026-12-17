classdef DatetimeTolerance < matlab.unittest.constraints.Tolerance
    %DATETIMETOLERANCE Compare datetimes and durations within a tolerance.

    % Copyright 2026 The MathWorks, Inc.

    properties ( SetAccess = private )
        Tolerance(1, 1) duration = seconds( eps )
        IgnoreNaT(1, 1) logical = false
    end % properties ( SetAccess = private )

    methods

        function obj = DatetimeTolerance( value, namedArgs )

            arguments ( Input )
                value(1, 1) duration = seconds( eps )
                namedArgs.IgnoringNaT(1, 1) logical = false
            end % arguments ( Input )

            obj.Tolerance = value;
            obj.IgnoreNaT = namedArgs.IgnoringNaT;

        end % DatetimeTolerance

        function tf = supports( ~, value )

            tf = isa( value, "datetime" ) || isa( value, "duration" );

        end % supports

        function tf = satisfiedBy( obj, actual, expected )

            withinTol = abs( actual - expected ) <= obj.Tolerance;

            if obj.IgnoreNaT && isa( actual, "datetime" )
                ignore = isnat( actual ) & isnat( expected );
                withinTol( ignore ) = true;
            end % if

            tf = all( withinTol, "all" );

        end % satisfiedBy

        function diag = getDiagnosticFor( obj, actual, expected )

            actualDifference = string( actual - expected );
            actualDifference( ismissing( actualDifference ) ) = "NaT";
            actualDifference = strjoin( actualDifference(:), "," );

            str = "The datetimes have a difference of " + ...
                actualDifference + ". The allowable tolerance is " + ...
                string( obj.Tolerance );

            diag = matlab.unittest.diagnostics.StringDiagnostic( str );

        end % getDiagnosticFor

    end % methods

end % classdef
