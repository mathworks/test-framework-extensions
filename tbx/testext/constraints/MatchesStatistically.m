classdef MatchesStatistically < matlab.unittest.constraints.Constraint
    %MATCHESSTATISTICALLY Compare a percentage of vector elements.

    % Copyright 2026 The MathWorks, Inc.

    properties ( SetAccess = private )
        Expected(1, :) double
        AbsTol(1, 1) matlab.unittest.constraints.AbsoluteTolerance = 0
        RelTol(1, 1) matlab.unittest.constraints.RelativeTolerance = 0
        Percentage(1, 1) double {mustBeReal, mustBeNonnegative, ...
            mustBeLessThanOrEqual( Percentage, 100 )} = 100
    end % properties ( SetAccess = private )

    methods

        function obj = MatchesStatistically( value, namedArgs )

            arguments ( Input )
                value(1, :) double
                namedArgs.AbsTol(1, 1) ...
                    matlab.unittest.constraints.AbsoluteTolerance = 0
                namedArgs.RelTol(1, 1) ...
                    matlab.unittest.constraints.RelativeTolerance = 0
                namedArgs.Percentage(1, 1) double ...
                    {mustBeReal, mustBeNonnegative, ...
                    mustBeLessThanOrEqual( namedArgs.Percentage, ...
                    100 )} = 100
            end % arguments ( Input )

            obj.Expected = value;
            obj.AbsTol = namedArgs.AbsTol;
            obj.RelTol = namedArgs.RelTol;
            obj.Percentage = namedArgs.Percentage;

        end % MatchesStatistically

        function tf = satisfiedBy( obj, actual )

            [tf, ~] = obj.isArrayMatchingExpected( actual );

        end % satisfiedBy

        function diag = getDiagnosticFor( obj, actual )

            [~, diag] = obj.isArrayMatchingExpected( actual );

        end % getDiagnosticFor

    end % methods

    methods ( Access = private )

        function [tf, diag] = isArrayMatchingExpected( obj, actual )

            import matlab.unittest.constraints.*
            import matlab.unittest.diagnostics.StringDiagnostic

            if ~isnumeric( actual ) || ...
                ~( isvector( actual ) || isempty( actual ) )
                tf = false;
                diag = StringDiagnostic( ...
                    "MatchesStatistically requires a numeric vector." );
                return
            end % if

            % Reuse the built-in diagnostic for a length mismatch.
            hasLength = HasLength( numel( obj.Expected ) );
            if ~hasLength.satisfiedBy( actual )
                tf = false;
                diag = hasLength.getDiagnosticFor( actual );
                return
            end % if

            % Compare corresponding elements regardless of orientation.
            expected = obj.Expected(:);
            actual = actual(:);
            difference = abs( actual - expected );
            absTol = obj.AbsTol.Values{1};
            relTol = obj.RelTol.Values{1};
            if ~isscalar( absTol )
                absTol = absTol(:);
            end % if
            if ~isscalar( relTol )
                relTol = relTol(:);
            end % if
            isWithinAbsTol = difference <= absTol;
            isWithinRelTol = difference <= relTol .* abs( expected );

            if isempty( actual )
                actualPercentage = 1;
            else
                actualPercentage = ...
                    nnz( isWithinAbsTol | isWithinRelTol )/numel( actual );
            end % if
            tf = actualPercentage >= obj.Percentage/100;

            if tf
                diag = StringDiagnostic( "MatchesStatistically passed." );
            else
                diag = StringDiagnostic( sprintf( ...
                    "MatchesStatistically failed.\n" + ...
                    "Percentage of elements matching: %s%% " + ...
                    "\nRequired percentage: %s%%", ...
                    num2str( actualPercentage*100 ), ...
                    num2str( obj.Percentage ) ) );
            end % if

        end % isArrayMatchingExpected

    end % methods ( Access = private )

end % classdef
