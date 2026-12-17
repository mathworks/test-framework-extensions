classdef tDoesNotIssueWarnings < matlab.unittest.TestCase
    %TDOESNOTISSUEWARNINGS Tests for DoesNotIssueWarnings.

    % Copyright 2026 The MathWorks, Inc.

    properties ( Constant )
        TargetID(1, 1) string = "DoesNotIssueWarningsTest:Target"
        OtherID(1, 1) string = "DoesNotIssueWarningsTest:Other"
        SecondID(1, 1) string = "DoesNotIssueWarningsTest:Second"
    end % properties ( Constant )

    properties ( TestParameter )
        Identifiers = {"DoesNotIssueWarningsTest:Target", ...
            'DoesNotIssueWarningsTest:Target', ...
            {'DoesNotIssueWarningsTest:Target'}, ...
            ["DoesNotIssueWarningsTest:Target", ...
            "DoesNotIssueWarningsTest:Second"], ...
            ["DoesNotIssueWarningsTest:Target"; ...
            "DoesNotIssueWarningsTest:Second"], ...
            {'DoesNotIssueWarningsTest:Target'; ...
            'DoesNotIssueWarningsTest:Second'}}
        EmptyIdentifiers = {string.empty, '', {}}
        InvalidIdentifiers = {"", string( missing ), ...
            "invalid identifier", "IdentifierWithoutColon", ...
            "component:1invalid", "component:", ...
            ["component:Valid", ""]}
        InvalidShapes = {repmat( "component:Warning", 2, 2 ), ...
            repmat( {'component:Warning'}, 2, 2 )}
        InvalidOutputCounts = { ...
            {-1, "MATLAB:validators:mustBeNonnegative"}, ...
            {0.5, "MATLAB:validators:mustBeInteger"}, ...
            {NaN, "MATLAB:validators:mustBeFinite"}, ...
            {Inf, "MATLAB:validators:mustBeFinite"}, ...
            {1+1i, "MATLAB:validators:mustBeReal"}, ...
            {[1 2], "MATLAB:validation:IncompatibleSize"}, ...
            {"1", "MATLAB:validators:mustBeNumeric"}, ...
            {'1', "MATLAB:validators:mustBeNumeric"}, ...
            {true, "MATLAB:validators:mustBeNumeric"}}
        OutputCount = {0, 1, 2}
        InvalidActuals = {42, "function", [], {@() [], @() []}}
    end % properties ( TestParameter )

    methods ( TestClassSetup )

        function tConstructionIsWarningFree( testCase )

            testCase.verifyWarningFree( @() DoesNotIssueWarnings( ...
                testCase.TargetID ) )

        end % tConstructionIsWarningFree

    end % methods ( TestClassSetup )

    methods ( TestMethodSetup )

        function restoreWarningState( testCase )

            state = warning;
            testCase.addTeardown( @() warning( state ) );
            [message, identifier] = lastwarn;
            testCase.addTeardown( @() lastwarn( message, identifier ) );
            warning( "on", testCase.TargetID )
            warning( "on", testCase.OtherID )
            warning( "on", testCase.SecondID )

        end % restoreWarningState

    end % methods ( TestMethodSetup )

    methods ( Test )

        function tIdentifierRepresentations( testCase, Identifiers )

            constraint = DoesNotIssueWarnings( Identifiers );
            expected = string( Identifiers );
            testCase.verifyEqual( constraint.WarningIdentifiers, ...
                expected(:).' )
            testCase.verifyEqual( constraint.Nargout, 0 )
            testCase.verifyEmpty( constraint.FunctionOutputs )

        end % tIdentifierRepresentations

        function tEmptyIdentifiersRejected( testCase, EmptyIdentifiers )

            testCase.verifyError( @() DoesNotIssueWarnings( ...
                EmptyIdentifiers ), ...
                "DoesNotIssueWarnings:constructor:EmptyIdentifiers" )

        end % tEmptyIdentifiersRejected

        function tInvalidIdentifiersRejected( testCase, ...
                InvalidIdentifiers )

            testCase.verifyError( @() DoesNotIssueWarnings( ...
                InvalidIdentifiers ), ...
                "DoesNotIssueWarnings:constructor:InvalidIdentifier" )

        end % tInvalidIdentifiersRejected

        function tIdentifierMatricesRejected( testCase, InvalidShapes )

            testCase.verifyError( @() DoesNotIssueWarnings( ...
                InvalidShapes ), ...
                "DoesNotIssueWarnings:constructor:InvalidIdentifierShape" )

        end % tIdentifierMatricesRejected

        function tNumericIdentifiersRejected( testCase )

            testCase.verifyError( @() DoesNotIssueWarnings( 42 ), ...
                "MATLAB:validators:mustBeText" )

        end % tNumericIdentifiersRejected

        function tCharacterMatrixRejected( testCase )

            testCase.verifyError( @() DoesNotIssueWarnings( ...
                ['component:One'; 'component:Two'] ), ...
                "MATLAB:validators:mustBeText" )

        end % tCharacterMatrixRejected

        function tInvalidOutputCountsRejected( testCase, ...
                InvalidOutputCounts )

            testCase.verifyError( @() DoesNotIssueWarnings( ...
                testCase.TargetID, "WhenNargoutIs", ...
                InvalidOutputCounts{1} ), InvalidOutputCounts{2} )

        end % tInvalidOutputCountsRejected

        function tWarningFreeCallPasses( testCase )

            constraint = DoesNotIssueWarnings( testCase.TargetID );
            testCase.verifyThat( @() [], constraint )

        end % tWarningFreeCallPasses

        function tUnrelatedWarningPasses( testCase )

            constraint = DoesNotIssueWarnings( testCase.TargetID );
            testCase.verifyThat( @() issueWarnings( testCase.OtherID ), ...
                constraint )

        end % tUnrelatedWarningPasses

        function tEachForbiddenIdentifierFails( testCase )

            identifiers = [testCase.TargetID, testCase.SecondID];
            constraint = DoesNotIssueWarnings( identifiers );
            for identifier = identifiers
                testCase.verifyFalse( constraint.satisfiedBy( ...
                    @() issueWarnings( identifier ) ), ...
                    "Each configured identifier must fail independently." )
            end % for

        end % tEachForbiddenIdentifierFails

        function tMixedAndRepeatedWarningsFail( testCase )

            constraint = DoesNotIssueWarnings( ...
                [testCase.TargetID, testCase.SecondID] );
            fcn = @() issueWarnings( [testCase.OtherID, ...
                testCase.SecondID, testCase.TargetID, testCase.TargetID] );
            testCase.verifyFalse( constraint.satisfiedBy( fcn ) )
            diagnostic = constraint.getDiagnosticFor( fcn );
            text = diagnostic.DiagnosticText;
            testCase.verifyTrue( contains( text, testCase.TargetID ) )
            testCase.verifyTrue( contains( text, testCase.SecondID ) )
            testCase.verifyFalse( contains( text, testCase.OtherID ) )
            testCase.verifyTrue( contains( text, "Probe warning" ) )
            testCase.verifyTrue( contains( text, func2str( fcn ) ) )

        end % tMixedAndRepeatedWarningsFail

        function tInternallyVerifiedWarningStillFails( testCase )

            constraint = DoesNotIssueWarnings( testCase.TargetID );
            fcn = @() testCase.verifyWarning( @() issueWarnings( ...
                testCase.TargetID ), testCase.TargetID );
            testCase.verifyFalse( constraint.satisfiedBy( fcn ) )

        end % tInternallyVerifiedWarningStillFails

        function tFunctionOutputsRetained( testCase, OutputCount )

            constraint = DoesNotIssueWarnings( testCase.TargetID, ...
                "WhenNargoutIs", OutputCount );
            testCase.verifyThat( @() issueWarnings( testCase.OtherID ), ...
                constraint )
            testCase.verifyEqual( constraint.FunctionOutputs, ...
                num2cell( 1:OutputCount ) )

        end % tFunctionOutputsRetained

        function tOutputsRetainedAfterWarningFailure( testCase )

            constraint = DoesNotIssueWarnings( testCase.TargetID, ...
                "WhenNargoutIs", 2 );
            testCase.verifyFalse( constraint.satisfiedBy( ...
                @() issueWarnings( testCase.TargetID ) ) )
            testCase.verifyEqual( constraint.FunctionOutputs, {1, 2} )

        end % tOutputsRetainedAfterWarningFailure

        function tOutputCountAffectsWarnings( testCase )

            noOutputs = DoesNotIssueWarnings( testCase.TargetID );
            oneOutput = DoesNotIssueWarnings( testCase.TargetID, ...
                "WhenNargoutIs", 1 );
            testCase.verifyTrue( noOutputs.satisfiedBy( ...
                @outputDependentWarning ) )
            testCase.verifyFalse( oneOutput.satisfiedBy( ...
                @outputDependentWarning ) )
            testCase.verifyEqual( oneOutput.FunctionOutputs, {1} )

        end % tOutputCountAffectsWarnings

        function tInvalidActualFails( testCase, InvalidActuals )

            constraint = DoesNotIssueWarnings( testCase.TargetID );
            testCase.verifyFalse( constraint.satisfiedBy( ...
                InvalidActuals ) )
            diagnostic = constraint.getDiagnosticFor( InvalidActuals );
            testCase.verifyTrue( contains( diagnostic.DiagnosticText, ...
                "scalar function handle" ) )

        end % tInvalidActualFails

        function tDiagnosticsDoNotRepeatExecution( testCase )

            count = 0;
            constraint = DoesNotIssueWarnings( testCase.TargetID );
            fcn = @countCalls;
            testCase.verifyTrue( constraint.satisfiedBy( fcn ) )
            constraint.getDiagnosticFor( fcn );
            constraint.getDiagnosticFor( fcn );
            testCase.verifyEqual( count, 1 )

            function countCalls()
                count = count + 1;
            end % countCalls

        end % tDiagnosticsDoNotRepeatExecution

        function tDiagnosticFirstEvaluatesOnce( testCase )

            count = 0;
            constraint = DoesNotIssueWarnings( testCase.TargetID );
            fcn = @countCalls;
            diagnostic = constraint.getDiagnosticFor( fcn );
            constraint.getDiagnosticFor( fcn );
            testCase.verifyEqual( count, 1 )
            testCase.verifyTrue( contains( diagnostic.DiagnosticText, ...
                "DoesNotIssueWarnings passed" ) )

            function countCalls()
                count = count + 1;
            end % countCalls

        end % tDiagnosticFirstEvaluatesOnce

        function tRepeatedEvaluationRefreshesResult( testCase )

            count = 0;
            constraint = DoesNotIssueWarnings( testCase.TargetID );
            fcn = @countCalls;
            testCase.verifyTrue( constraint.satisfiedBy( fcn ) )
            testCase.verifyFalse( constraint.satisfiedBy( fcn ) )
            constraint.getDiagnosticFor( fcn );
            testCase.verifyEqual( count, 2 )

            function countCalls()
                count = count + 1;
                if count > 1
                    issueWarnings( testCase.TargetID );
                end % if
            end % countCalls

        end % tRepeatedEvaluationRefreshesResult

        function tDifferentDiagnosticFunctionIsEvaluated( testCase )

            constraint = DoesNotIssueWarnings( testCase.TargetID );
            testCase.verifyTrue( constraint.satisfiedBy( @() [] ) )
            diagnostic = constraint.getDiagnosticFor( ...
                @() issueWarnings( testCase.TargetID ) );
            testCase.verifyTrue( contains( diagnostic.DiagnosticText, ...
                "DoesNotIssueWarnings failed" ) )

        end % tDifferentDiagnosticFunctionIsEvaluated

        function tExceptionClearsOutputsAndAllowsRecovery( testCase )

            constraint = DoesNotIssueWarnings( testCase.TargetID, ...
                "WhenNargoutIs", 1 );
            testCase.verifyTrue( constraint.satisfiedBy( ...
                @() issueWarnings( testCase.OtherID ) ) )
            testCase.verifyError( @() constraint.satisfiedBy( ...
                @() issueWarnings( testCase.TargetID, ...
                "DoesNotIssueWarningsTest:Error" ) ), ...
                "DoesNotIssueWarningsTest:Error" )
            testCase.verifyEmpty( constraint.FunctionOutputs )
            testCase.verifyTrue( constraint.satisfiedBy( ...
                @() issueWarnings( testCase.OtherID ) ) )
            testCase.verifyEqual( constraint.FunctionOutputs, {1} )

        end % tExceptionClearsOutputsAndAllowsRecovery

        function tLoggingIsScopedToEachCall( testCase )

            constraint = DoesNotIssueWarnings( testCase.TargetID );
            testCase.verifyTrue( constraint.satisfiedBy( @() [] ) )
            issueWarnings( testCase.TargetID );
            testCase.verifyTrue( constraint.satisfiedBy( @() [] ) )
            testCase.verifyError( @() constraint.satisfiedBy( ...
                @() issueWarnings( testCase.TargetID, ...
                "DoesNotIssueWarningsTest:Error" ) ), ...
                "DoesNotIssueWarningsTest:Error" )
            testCase.verifyWarning( @() issueWarnings( ...
                testCase.TargetID ), ...
                testCase.TargetID )
            testCase.verifyTrue( constraint.satisfiedBy( @() [] ) )

        end % tLoggingIsScopedToEachCall

        function tSuppressedWarningsStaySuppressed( testCase )

            warning( "off", testCase.TargetID )
            before = warning( "query", testCase.TargetID );
            constraint = DoesNotIssueWarnings( testCase.TargetID );
            testCase.verifyThat( @() issueWarnings( ...
                testCase.TargetID ), constraint )
            after = warning( "query", testCase.TargetID );
            testCase.verifyEqual( after, before, ...
                "Qualification must preserve warning settings." )

        end % tSuppressedWarningsStaySuppressed

        function tInvalidActualClearsOutputs( testCase )

            constraint = DoesNotIssueWarnings( testCase.TargetID, ...
                "WhenNargoutIs", 1 );
            testCase.verifyTrue( constraint.satisfiedBy( ...
                @() issueWarnings( testCase.OtherID ) ) )
            testCase.verifyFalse( constraint.satisfiedBy( 42 ) )
            testCase.verifyEmpty( constraint.FunctionOutputs )

        end % tInvalidActualClearsOutputs

        function tVerifyThatFailureExecutesOnce( testCase )

            count = 0;
            failureEvent = [];
            scenario = matlab.unittest.FunctionTestCase.fromFunction( ...
                @verifyForbiddenWarning );
            [scenarioLog, results] = evalc( 'runScenario()' );
            testCase.verifyTrue( results.Failed, scenarioLog )
            testCase.verifyFalse( results.Incomplete, scenarioLog )
            testCase.verifyEqual( count, 1, scenarioLog )
            testCase.assertNotEmpty( failureEvent, scenarioLog )
            testResults = failureEvent.TestDiagnosticResults;
            frameworkResults = failureEvent.FrameworkDiagnosticResults;
            diagnostics = join( string( {testResults.DiagnosticText, ...
                frameworkResults.DiagnosticText} ), newline );
            testCase.verifyTrue( contains( diagnostics, ...
                "Forbidden warning must be absent." ) )
            testCase.verifyTrue( contains( diagnostics, ...
                testCase.TargetID ) )

            function results = runScenario()
                results = scenario.run();
            end % runScenario

            function verifyForbiddenWarning( scenarioTestCase )
                eventListener = listener( scenarioTestCase, ...
                    "VerificationFailed", @recordDiagnostics );
                scenarioTestCase.addTeardown( ...
                    @() delete( eventListener ) );
                scenarioTestCase.verifyThat( @countCalls, ...
                    DoesNotIssueWarnings( testCase.TargetID ), ...
                    "Forbidden warning must be absent." )
            end % verifyForbiddenWarning

            function countCalls()
                count = count + 1;
                issueWarnings( testCase.TargetID );
            end % countCalls

            function recordDiagnostics( ~, eventData )
                failureEvent = eventData;
            end % recordDiagnostics

        end % tVerifyThatFailureExecutesOnce

    end % methods ( Test )

end % classdef

function varargout = issueWarnings( identifiers, errorIdentifier )

arguments ( Input )
    identifiers(1, :) string
    errorIdentifier(1, 1) string = ""
end % arguments ( Input )

for identifier = identifiers
    warning( identifier, "Probe warning" )
end % for
if errorIdentifier ~= ""
    error( errorIdentifier, "Probe error" )
end % if
varargout = num2cell( 1:nargout );

end % issueWarnings

function varargout = outputDependentWarning()

if nargout > 0
    issueWarnings( "DoesNotIssueWarningsTest:Target" );
end % if
varargout = num2cell( 1:nargout );

end % outputDependentWarning
