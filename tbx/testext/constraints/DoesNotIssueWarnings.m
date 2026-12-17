classdef DoesNotIssueWarnings < ...
        matlab.unittest.constraints.Constraint & handle
    %DOESNOTISSUEWARNINGS Test that selected warnings are not issued.
    %   C = DoesNotIssueWarnings(IDENTIFIERS) checks that a function handle
    %   issues none of the specified warning identifiers. Other warnings
    %   are allowed, but warnings verified inside the function still count.
    %
    %   C = DoesNotIssueWarnings(IDENTIFIERS, "WhenNargoutIs", N) calls the
    %   function with N outputs, available in C.FunctionOutputs.
    %
    %   See also FailOnSpecificWarningsPlugin, verifyWarningFree,
    %   matlab.unittest.TestCase.verifyThat

    % Copyright 2026 The MathWorks, Inc.

    properties ( SetAccess = immutable )
        % Warning identifiers that must not be issued.
        WarningIdentifiers(1, :) string
        % Number of outputs requested from the function.
        Nargout(1, 1) double {mustBeReal, mustBeFinite, ...
            mustBeInteger, mustBeNonnegative} = 0
    end % properties ( SetAccess = immutable )

    properties ( SetAccess = private )
        % Outputs from the most recent completed function call.
        FunctionOutputs(1, :) cell = cell( 1, 0 )
    end % properties ( SetAccess = private )

    properties ( Access = private )
        EvaluatedFunction(1, :) function_handle {mustBeScalarOrEmpty} = ...
            function_handle.empty( 1, 0 )
        MatchingWarnings(1, :) string = strings( 1, 0 )
        TestPassed(1, 1) logical = false
    end % properties ( Access = private )

    methods

        function obj = DoesNotIssueWarnings( identifiers, namedArgs )

            arguments ( Input )
                identifiers {mustBeText, validateWarningIdentifiers}
                namedArgs.WhenNargoutIs(1, 1) {mustBeNumeric, ...
                    mustBeReal, mustBeFinite, mustBeInteger, ...
                    mustBeNonnegative} = 0
            end % arguments ( Input )

            identifiers = string( identifiers );
            obj.WarningIdentifiers = identifiers(:).';
            obj.Nargout = namedArgs.WhenNargoutIs;

        end % DoesNotIssueWarnings

        function tf = satisfiedBy( obj, actual )

            arguments ( Output )
                tf(1, 1) logical
            end % arguments ( Output )

            obj.FunctionOutputs = cell( 1, 0 );
            obj.EvaluatedFunction = function_handle.empty( 1, 0 );
            obj.MatchingWarnings = strings( 1, 0 );
            obj.TestPassed = false;

            if ~isa( actual, "function_handle" ) || ~isscalar( actual )
                tf = false;
                return
            end % if

            logger = matlab.unittest.internal.constraints.WarningLogger;
            logger.start();
            loggingCleanup = onCleanup( @() logger.stop() );
            outputs = cell( 1, obj.Nargout );
            [outputs{:}] = actual();
            clear loggingCleanup

            warnings = logger.Warnings;
            identifiers = string( {warnings.identifier} );
            warnings = warnings( ismember( identifiers, ...
                obj.WarningIdentifiers ) );
            obj.MatchingWarnings = string( {warnings.identifier} ) + ...
                ": " + string( {warnings.message} );
            obj.FunctionOutputs = outputs;
            obj.EvaluatedFunction = actual;
            obj.TestPassed = isempty( warnings );
            tf = obj.TestPassed;

        end % satisfiedBy

        function diag = getDiagnosticFor( obj, actual )

            if ~isa( actual, "function_handle" ) || ~isscalar( actual )
                text = "DoesNotIssueWarnings failed. Actual must be " + ...
                    "a scalar function handle.";
            else
                if isempty( obj.EvaluatedFunction ) || ...
                        ~isequal( obj.EvaluatedFunction, actual )
                    obj.satisfiedBy( actual );
                end % if

                if obj.TestPassed
                    text = "DoesNotIssueWarnings passed. Function " + ...
                        func2str( actual ) + " issued none of: ";
                else
                    text = "DoesNotIssueWarnings failed. Function " + ...
                        func2str( actual ) + " must not issue: ";
                end % if
                text = text + join( obj.WarningIdentifiers, ", " ) + ".";
                if ~obj.TestPassed
                    text = text + newline + "Matching warnings:" + ...
                        newline + join( obj.MatchingWarnings, newline );
                end % if
            end % if

            diag = matlab.unittest.diagnostics.StringDiagnostic( text );

        end % getDiagnosticFor

    end % methods

end % classdef

function validateWarningIdentifiers( identifiers )
%VALIDATEWARNINGIDENTIFIERS Require a nonempty vector of warning IDs.

if isempty( identifiers )
    error( "DoesNotIssueWarnings:constructor:EmptyIdentifiers", ...
        "Specify at least one warning identifier." )
end % if

if ~isvector( identifiers )
    error( "DoesNotIssueWarnings:constructor:InvalidIdentifierShape", ...
        "Warning identifiers must be a text scalar or vector." )
end % if

identifiers = string( identifiers );
if any( ismissing( identifiers ) | strlength( identifiers ) == 0 )
    error( "DoesNotIssueWarnings:constructor:InvalidIdentifier", ...
        "Warning identifiers must not be empty or missing." )
end % if

invalid = arrayfun( @( id ) isempty( regexp( id, ...
    "^[A-Za-z]\w*(?::[A-Za-z]\w*)+$", "once" ) ), identifiers );
if any( invalid )
    error( "DoesNotIssueWarnings:constructor:InvalidIdentifier", ...
        "Invalid warning identifier: %s", identifiers( find( ...
        invalid, 1 ) ) )
end % if

end % validateWarningIdentifiers
