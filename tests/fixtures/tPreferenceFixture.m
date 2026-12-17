classdef tPreferenceFixture < matlab.unittest.TestCase
    %TPREFERENCEFIXTURE Tests for PreferenceFixture.

    % Copyright 2026 The MathWorks, Inc.

    properties ( Access = private )
        Group(1, 1) string = "MyPrefGroup"
        Name(1, 1) string = "MyPref"
        Value(1, 1) double = 123
    end % properties ( Access = private )

    methods ( Test )

        function tGroupRemoved( testCase )

            testCase.assertFalse( ispref( testCase.Group ) )

            fx = PreferenceFixture( testCase.Group );
            fx.setup()

            setpref( testCase.Group, testCase.Name, testCase.Value )

            fx.delete() % Trigger teardown

            testCase.verifyFalse( ispref( testCase.Group ) )

        end % tGroupRemoved

        function tGroupRestored( testCase )

            testCase.assertFalse( ispref( testCase.Group ) )

            original = 456;
            setpref( testCase.Group, testCase.Name, original )
            testCase.addTeardown( @rmpref, testCase.Group )

            fx = PreferenceFixture( testCase.Group );
            fx.setup()

            setpref( testCase.Group, testCase.Name, testCase.Value )

            fx.delete() % Trigger teardown

            testCase.verifyEqual( getpref( testCase.Group, ...
                testCase.Name ), original )

        end % tGroupRestored

        function tGroupWithDifferentPrefRestored( testCase )

            testCase.assertFalse( ispref( testCase.Group ) )

            original = 456;
            otherPrefName = "Foo";
            setpref( testCase.Group, otherPrefName, original )
            testCase.addTeardown( @rmpref, testCase.Group )

            fx = PreferenceFixture( testCase.Group, testCase.Name );
            fx.setup()

            testCase.assertTrue( ispref( testCase.Group, testCase.Name ) )
            testCase.verifyEqual( getpref( testCase.Group, ...
                testCase.Name ), [] )

            fx.delete() % Trigger teardown

            testCase.verifyEqual( getpref( testCase.Group, ...
                otherPrefName ), original )

        end % tGroupWithDifferentPrefRestored

        function tGroupCreatedWithEmptyPref( testCase )

            testCase.assertFalse( ispref( testCase.Group ) )

            fx = PreferenceFixture( testCase.Group, testCase.Name );
            fx.setup()

            testCase.assertTrue( ispref( testCase.Group, testCase.Name ) )
            testCase.verifyEqual( getpref( testCase.Group, ...
                testCase.Name ), [] )

            fx.delete() % Trigger teardown

            testCase.verifyFalse( ispref( testCase.Group ) )

        end % tGroupCreatedWithEmptyPref

        function tGroupCreatedWithPrefValue( testCase )

            testCase.assertFalse( ispref( testCase.Group ) )

            fx = PreferenceFixture( testCase.Group, testCase.Name, ...
                testCase.Value );
            fx.setup()

            testCase.assertTrue( ispref( testCase.Group, testCase.Name ) )
            testCase.verifyEqual( getpref( testCase.Group, ...
                testCase.Name ), testCase.Value )

            fx.delete() % Trigger teardown

            testCase.verifyFalse( ispref( testCase.Group ) )

        end % tGroupCreatedWithPrefValue

        function tGroupPrefOverridden( testCase )

            testCase.assertFalse( ispref( testCase.Group ) )

            original = 456;
            setpref( testCase.Group, testCase.Name, original )
            testCase.addTeardown( @rmpref, testCase.Group )

            fx = PreferenceFixture( testCase.Group, testCase.Name, ...
                testCase.Value );
            fx.setup()

            testCase.assertTrue( ispref( testCase.Group, testCase.Name ) )
            testCase.verifyEqual( getpref( testCase.Group, ...
                testCase.Name ), testCase.Value )

            fx.delete() % Trigger teardown

            testCase.verifyEqual( getpref( testCase.Group, ...
                testCase.Name ), original )

        end % tGroupPrefOverridden

        function tGroupRestorationRemovesAddedPreferences( testCase )

            testCase.assertFalse( ispref( testCase.Group ) )
            setpref( testCase.Group, testCase.Name, 456 )
            testCase.addTeardown( @rmpref, testCase.Group )
            fixture = PreferenceFixture( testCase.Group );
            fixture.setup()
            testCase.addTeardown( @() delete( fixture ) )
            setpref( testCase.Group, "AddedDuringTest", 789 )
            rmpref( testCase.Group, testCase.Name )

            delete( fixture )
            testCase.verifyEqual( getpref( testCase.Group ), ...
                struct( testCase.Name, 456 ) )

        end % tGroupRestorationRemovesAddedPreferences

        function tDifferentOverrideValuesAreIncompatible( testCase )

            first = PreferenceFixture( testCase.Group, ...
                testCase.Name, 123 );
            second = PreferenceFixture( testCase.Group, ...
                testCase.Name, 456 );
            applied = testCase.applyFixture( first );
            testCase.verifyEqual( getpref( testCase.Group, ...
                testCase.Name ), 123 )
            secondApplied = testCase.applyFixture( second );
            testCase.verifyNotSameHandle( applied, secondApplied )
            testCase.verifyEqual( getpref( testCase.Group, ...
                testCase.Name ), 456 )

        end % tDifferentOverrideValuesAreIncompatible

    end % methods ( Test )

end % classdef
