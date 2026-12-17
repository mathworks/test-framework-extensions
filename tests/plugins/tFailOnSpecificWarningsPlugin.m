classdef tFailOnSpecificWarningsPlugin < matlab.unittest.TestCase
    %TFAILONSPECIFICWARNINGSPLUGIN Tests FailOnSpecificWarningsPlugin.

    % Copyright 2026 The MathWorks, Inc.

    properties ( Constant )
        TargetID(1, 1) string = "FailOnSpecificWarningsPluginTest:Target"
        OtherID(1, 1) string = "FailOnSpecificWarningsPluginTest:Other"
        SecondID(1, 1) string = "FailOnSpecificWarningsPluginTest:Second"
    end % properties ( Constant )

    methods ( TestClassSetup )

        function addProjectFoldersToPath( testCase )

            testFolder = fullfile( ...
                testroot(), "testresources", ...
                "failOnSpecificWarningsPlugin" );
            scenarioTestFolder = fullfile( testFolder, "scenarioTests" );
            fixtureFolder = fullfile( testFolder, "fixtures" );
            testCase.applyFixture( ...
                matlab.unittest.fixtures.PathFixture( ...
                scenarioTestFolder ) );
            testCase.applyFixture( ...
                matlab.unittest.fixtures.PathFixture( fixtureFolder ) );

        end % addProjectFoldersToPath

    end % methods ( TestClassSetup )

    methods ( Test )

        function tWarningFreeTestPasses( testCase )

            results = runScenarioTest( ...
                "tWarningFreeScenarioTest", testCase.TargetID );

            testCase.verifyFalse( any( [results.Failed] ) );

        end % tWarningFreeTestPasses

        function tUnrelatedWarningPasses( testCase )

            results = runScenarioTest( ...
                "tUnrelatedWarningScenarioTest", testCase.TargetID );

            testCase.verifyFalse( any( [results.Failed] ) );

        end % tUnrelatedWarningPasses

        function tTargetWarningFails( testCase )

            results = runScenarioTest( ...
                "tTargetWarningScenarioTest", testCase.TargetID );

            testCase.verifyTrue( any( [results.Failed] ) );

        end % tTargetWarningFails

        function tMultipleTargetWarningsFail( testCase )

            results = runScenarioTest( ...
                "tSecondWarningScenarioTest", ...
                [testCase.TargetID, testCase.SecondID] );

            testCase.verifyTrue( any( [results.Failed] ) );

        end % tMultipleTargetWarningsFail

        function tExpectedTargetWarningPasses( testCase )

            results = runScenarioTest( ...
                "tExpectedTargetWarningScenarioTest", testCase.TargetID );

            testCase.verifyFalse( any( [results.Failed] ) );

        end % tExpectedTargetWarningPasses

        function tTestClassSetupWarningFails( testCase )

            results = runScenarioTest( ...
                "tTestClassSetupWarningScenarioTest", testCase.TargetID );

            testCase.verifyTrue( any( [results.Failed] ) );

        end % tTestClassSetupWarningFails

        function tTestClassTeardownWarningFails( testCase )

            results = runScenarioTest( ...
                "tTestClassTeardownWarningScenarioTest", ...
                testCase.TargetID );

            testCase.verifyTrue( any( [results.Failed] ) );

        end % tTestClassTeardownWarningFails

        function tSharedFixtureWarningFails( testCase )

            results = runScenarioTest( ...
                "tSharedFixtureWarningScenarioTest", testCase.TargetID );

            testCase.verifyTrue( any( [results.Failed] ) );

        end % tSharedFixtureWarningFails

        function tInvalidIdentifierErrors( testCase )

            testCase.verifyError( @() FailOnSpecificWarningsPlugin( ...
                "not valid" ), ...
                "FailOnSpecificWarningsPlugin:InvalidIdentifier" );

        end % tInvalidIdentifierErrors

        function tEmptyIdentifierErrors( testCase )

            testCase.verifyError( @() FailOnSpecificWarningsPlugin( ...
                string.empty ), ...
                "FailOnSpecificWarningsPlugin:EmptyIdentifiers" );

        end % tEmptyIdentifierErrors

        function tMethodSetupWarningFails( testCase )

            results = runScenarioTest( "tMethodSetupWarning", ...
                testCase.TargetID );
            testCase.verifyTrue( any( [results.Failed] ) )

        end % tMethodSetupWarningFails

        function tMethodTeardownWarningFails( testCase )

            results = runScenarioTest( "tMethodTeardownWarning", ...
                testCase.TargetID );
            testCase.verifyTrue( any( [results.Failed] ) )

        end % tMethodTeardownWarningFails

        function tSharedTeardownWarningFails( testCase )

            results = runScenarioTest( "tSharedTeardownWarning", ...
                testCase.TargetID );
            testCase.verifyTrue( any( [results.Failed] ) )

        end % tSharedTeardownWarningFails

    end % methods ( Test )

end % classdef

function results = runScenarioTest( scenarioClassName, warningIdentifiers )
%RUNSCENARIOTEST Run a scenario with the warning plugin enabled.

arguments ( Input )
    scenarioClassName(1, 1) string
    warningIdentifiers(1, :) string
end % arguments ( Input )

import matlab.unittest.TestRunner

suite = testsuite( scenarioClassName );
runner = TestRunner.withNoPlugins();
runner.addPlugin( FailOnSpecificWarningsPlugin( warningIdentifiers ) );
results = runner.run( suite );

end % runScenarioTest
