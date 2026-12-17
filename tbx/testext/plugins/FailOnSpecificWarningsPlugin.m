classdef FailOnSpecificWarningsPlugin < ...
        matlab.unittest.plugins.QualifyingPlugin & ...
        matlab.unittest.plugins.Parallelizable
    %FAILONSPECIFICWARNINGSPLUGIN Fail tests that issue selected warnings.
    %   PLUGIN = FailOnSpecificWarningsPlugin(IDENTIFIERS) creates a
    %   plugin that fails tests when code issues a warning whose identifier
    %   is listed in IDENTIFIERS. Warnings verified with VERIFYWARNING are
    %   ignored.
    %
    %   FailOnSpecificWarningsPlugin functions:
    %       FailOnSpecificWarningsPlugin - Create plugin that fails on
    %       warnings
    %
    %   FailOnSpecificWarningsPlugin properties:
    %       WarningIdentifiers - Warning identifiers that fail tests
    %
    %   See also matlab.unittest.TestRunner, verifyWarning

    % Copyright 2026 The MathWorks, Inc.

    properties ( SetAccess = immutable )
        WarningIdentifiers(1, :) string
    end % properties ( SetAccess = immutable )

    properties ( Access = private )
        Logger(:, 1) matlab.unittest.internal.constraints.WarningLogger
        LocalWarnings(1, :) matlab.internal.diagnostic.Warning
        TestClassSetupWarnings(1, :) matlab.internal.diagnostic.Warning
        SharedTestFixtureWarningsStack(1, :) cell = {}
    end % properties ( Access = private )

    methods

        function obj = FailOnSpecificWarningsPlugin( identifiers )

            arguments ( Input )
                identifiers {mustBeText}
            end % arguments ( Input )

            identifiers = string( identifiers );
            identifiers = identifiers(:).';
            validateWarningIdentifiers( identifiers );

            obj.WarningIdentifiers = identifiers;

        end % FailOnSpecificWarningsPlugin

    end % methods

    methods ( Hidden, Sealed )

        function tf = supportsParallelThreadPool_( ~ )

            tf = true;

        end % supportsParallelThreadPool_

    end % methods ( Hidden, Sealed )

    methods ( Hidden, Access = protected )

        function runTestSuite( obj, pluginData )

            import matlab.unittest.internal.ExpectedWarningsNotifier
            import matlab.unittest.internal.constraints.WarningLogger

            obj.Logger = WarningLogger;
            obj.resetSharedFixtureWarnings();

            createListener = ...
                @ExpectedWarningsNotifier.createExpectedWarningsListener;

            expectedWarningsListener = createListener( ...
                @obj.recordExpectedWarning ); %#ok<NASGU>
            runTestSuite@ ...
                matlab.unittest.plugins.QualifyingPlugin( obj, ...
                pluginData );

        end % runTestSuite

        function fixture = createSharedTestFixture( obj, pluginData )

            fixture = createSharedTestFixture@ ...
                matlab.unittest.plugins.QualifyingPlugin( obj, ...
                pluginData );
            obj.initializeSharedFixtureWarnings();

        end % createSharedTestFixture

        function setupSharedTestFixture( obj, pluginData )

            obj.startLoggingWarnings();
            cleanup = matlab.unittest.internal.Teardownable;
            cleanup.addTeardown( ...
                @() obj.recordSharedFixtureSetupWarnings() );
            setupSharedTestFixture@ ...
                matlab.unittest.plugins.QualifyingPlugin( obj, ...
                pluginData );

        end % setupSharedTestFixture

        function teardownSharedTestFixture( obj, pluginData )

            setupWarnings = obj.peekSharedFixtureWarnings();
            obj.popSharedFixtureWarnings();

            obj.startLoggingWarnings();
            teardownSharedTestFixture@ ...
                matlab.unittest.plugins.QualifyingPlugin( obj, ...
                pluginData );
            teardownWarnings = obj.stopLoggingWarnings();

            obj.assertWarningFree( pluginData, [setupWarnings, ...
                teardownWarnings] );

        end % teardownSharedTestFixture

        function setupTestClass( obj, pluginData )

            obj.startLoggingWarnings();
            cleanup = matlab.unittest.internal.Teardownable;
            cleanup.addTeardown( ...
                @() obj.stopLoggingWarningsInTestClassSetup() );
            setupTestClass@ ...
                matlab.unittest.plugins.QualifyingPlugin( obj, ...
                pluginData );

        end % setupTestClass

        function teardownTestClass( obj, pluginData )

            obj.startLoggingWarnings();
            teardownTestClass@ ...
                matlab.unittest.plugins.QualifyingPlugin( obj, ...
                pluginData );
            teardownWarnings = obj.stopLoggingWarnings();

            warnings = [obj.TestClassSetupWarnings, teardownWarnings];
            obj.verifyWarningFree( pluginData, warnings );

        end % teardownTestClass

        function setupTestMethod( obj, pluginData )

            obj.startLoggingWarnings();
            setupTestMethod@ ...
                matlab.unittest.plugins.QualifyingPlugin( obj, ...
                pluginData );

        end % setupTestMethod

        function teardownTestMethod( obj, pluginData )

            teardownTestMethod@ ...
                matlab.unittest.plugins.QualifyingPlugin( obj, ...
                pluginData );
            obj.verifyWarningFree( pluginData, obj.stopLoggingWarnings() );

        end % teardownTestMethod

    end % methods ( Hidden, Access = protected )

    methods ( Access = private )

        function startLoggingWarnings( obj )

            import matlab.internal.diagnostic.Warning

            obj.LocalWarnings = Warning.empty;
            obj.Logger.clear();
            obj.Logger.start();

        end % startLoggingWarnings

        function warnings = stopLoggingWarnings( obj )

            obj.Logger.stop();
            obj.makeWarningsLocal();
            obj.keepOnlySpecifiedWarnings();
            warnings = obj.LocalWarnings;

        end % stopLoggingWarnings

        function recordSharedFixtureSetupWarnings( obj )

            warnings = obj.stopLoggingWarnings();
            obj.replaceSharedFixtureWarnings( warnings );

        end % recordSharedFixtureSetupWarnings

        function stopLoggingWarningsInTestClassSetup( obj )

            obj.TestClassSetupWarnings = obj.stopLoggingWarnings();

        end % stopLoggingWarningsInTestClassSetup

        function recordExpectedWarning( obj, expectedWarnings )

            obj.makeWarningsLocal();
            obj.removeExpectedWarnings( expectedWarnings );

        end % recordExpectedWarning

        function makeWarningsLocal( obj )

            obj.LocalWarnings = [obj.LocalWarnings, obj.Logger.Warnings];
            obj.Logger.clear();

        end % makeWarningsLocal

        function removeExpectedWarnings( obj, expectedWarnings )

            obj.LocalWarnings( ismember( obj.LocalWarnings, ...
                expectedWarnings ) ) = [];

        end % removeExpectedWarnings

        function keepOnlySpecifiedWarnings( obj )

            identifiers = string( {obj.LocalWarnings.identifier} );
            obj.LocalWarnings( ~ismember( identifiers, ...
                obj.WarningIdentifiers ) ) = [];

        end % keepOnlySpecifiedWarnings

        function assertWarningFree( obj, pluginData, warnings )

            import matlab.unittest.internal.plugins.IsWarningFree
            import matlab.unittest.internal.plugins.WarningHistory

            history = WarningHistory( pluginData.Name, warnings );
            obj.assertUsing( pluginData.QualificationContext, history, ...
                IsWarningFree );

        end % assertWarningFree

        function verifyWarningFree( obj, pluginData, warnings )

            import matlab.unittest.internal.plugins.IsWarningFree
            import matlab.unittest.internal.plugins.WarningHistory

            history = WarningHistory( pluginData.Name, warnings );
            obj.verifyUsing( pluginData.QualificationContext, history, ...
                IsWarningFree );

        end % verifyWarningFree

        function resetSharedFixtureWarnings( obj )

            obj.SharedTestFixtureWarningsStack = {};

        end % resetSharedFixtureWarnings

        function initializeSharedFixtureWarnings( obj )

            import matlab.internal.diagnostic.Warning

            obj.SharedTestFixtureWarningsStack = [{Warning.empty( 1, ...
                0 )}, ...
                obj.SharedTestFixtureWarningsStack];

        end % initializeSharedFixtureWarnings

        function replaceSharedFixtureWarnings( obj, warnings )

            obj.SharedTestFixtureWarningsStack{1} = warnings;

        end % replaceSharedFixtureWarnings

        function warnings = peekSharedFixtureWarnings( obj )

            warnings = obj.SharedTestFixtureWarningsStack{1};

        end % peekSharedFixtureWarnings

        function popSharedFixtureWarnings( obj )

            obj.SharedTestFixtureWarningsStack(1) = [];

        end % popSharedFixtureWarnings

    end % methods ( Access = private )

end % classdef

function validateWarningIdentifiers( identifiers )

if isempty( identifiers )
    error( "FailOnSpecificWarningsPlugin:EmptyIdentifiers", ...
        "Specify at least one warning identifier." );
end % if

invalidIdentifiers = identifiers( strlength( identifiers ) == 0 | ...
    arrayfun( @( id )isempty( regexp( id, ...
    "^[A-Za-z]\w*(?::[A-Za-z]\w*)+$", "once" ) ), identifiers ) );

if ~isempty( invalidIdentifiers )
    error( "FailOnSpecificWarningsPlugin:InvalidIdentifier", ...
        "Invalid warning identifier: %s", invalidIdentifiers( 1 ) );
end % if

end % validateWarningIdentifiers
