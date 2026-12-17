classdef IsSamePathAs < matlab.unittest.constraints.BooleanConstraint
    %ISSAMEPATHAS Compare paths with normalized separators and case.

    % Copyright 2026 The MathWorks, Inc.

    properties ( SetAccess = immutable )
        ExpectedPath(1, 1) string
    end % properties ( SetAccess = immutable )

    methods

        function obj = IsSamePathAs( expected )

            arguments ( Input )
                expected(1, 1) string
            end % arguments ( Input )

            obj.ExpectedPath = expected;

        end % IsSamePathAs

        function tf = satisfiedBy( obj, actual )

            actual = normalizePath( actual );
            expected = normalizePath( obj.ExpectedPath );

            % Windows is case insensitive, other platforms are not
            if ispc
                tf = strcmpi( actual, expected );
            else
                tf = strcmp( actual, expected );
            end % if

        end % satisfiedBy

        function s = getDiagnosticFor( obj, actual )

            import matlab.unittest.diagnostics.StringDiagnostic

            if obj.satisfiedBy( actual )
                s = StringDiagnostic( "IsSamePathAs passed." );
            else
                s = StringDiagnostic( "IsSamePathAs failed." + ...
                    newline() + "Actual value: " + string( actual ) + ...
                    newline() + "Expected value: " + obj.ExpectedPath );
            end % if

        end % getDiagnosticFor

    end % methods

    methods ( Access = protected )

        function s = getNegativeDiagnosticFor( obj, actual )

            import matlab.unittest.diagnostics.StringDiagnostic

            if obj.satisfiedBy( actual )
                s = StringDiagnostic( "Negated IsSamePathAs failed. " + ...
                    "Both values were equivalent to " + string( actual ) );
            else
                s = StringDiagnostic( "Negated IsSamePathAs passed." );
            end % if

        end % getNegativeDiagnosticFor

    end % methods ( Access = protected )

end % classdef

function p = normalizePath( p )
%NORMALIZEPATH Normalize separators and strip trailing separators.

arguments ( Input )
    p(1, 1) string
end % arguments ( Input )

p = string( p );
p = replace( p, "\", "/" );
p = strip( p, "right", "/" );

end % normalizePath
