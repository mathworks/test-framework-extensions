classdef tPassesEventData < matlab.unittest.TestCase
    %TPASSESEVENTDATA Tests for PassesEventData.

    % Copyright 2026 The MathWorks, Inc.

    properties ( Access = private )
        EventSource(1, 1) DummyEventSource = DummyEventSource()
        EventName(1, 1) string = "TestEvent"
        EventData(1, 1) CustomEventData = CustomEventData( 42 )
    end % properties ( Access = private )

    methods ( TestMethodSetup )

        function createEventSource( testCase )

            testCase.EventSource = DummyEventSource();
            testCase.EventData = CustomEventData( 42 );

        end % createEventSource

    end % methods ( TestMethodSetup )

    methods ( Test )

        function tEventPassesCustomData( testCase )

            constraint = PassesEventData( testCase.EventSource, ...
                testCase.EventName, testCase.EventData );

            fcn = @() testCase.EventSource.triggerEvent( ...
                testCase.EventName, testCase.EventData );

            testCase.verifyThat( fcn, constraint )

        end % tEventPassesCustomData

        function tEventFailsWithWrongData( testCase )

            constraint = PassesEventData( testCase.EventSource, ...
                testCase.EventName, testCase.EventData );

            wrongData = CustomEventData( 99 );
            fcn = @() testCase.EventSource.triggerEvent( ...
                testCase.EventName, wrongData );

            testCase.verifyThat( fcn, ~constraint )

        end % tEventFailsWithWrongData

        function tEventFailsWithNoEvent( testCase )

            constraint = PassesEventData( testCase.EventSource, ...
                testCase.EventName, testCase.EventData );

            fcn = @() disp( "No event triggered" );

            testCase.verifyThat( fcn, ~constraint )

        end % tEventFailsWithNoEvent

        function tDifferentDataClassFailsWithoutError( testCase )

            constraint = PassesEventData( testCase.EventSource, ...
                testCase.EventName, testCase.EventData );
            fcn = @() testCase.EventSource.triggerEvent( ...
                testCase.EventName, event.EventData() );
            testCase.verifyFalse( constraint.satisfiedBy( fcn ) )

        end % tDifferentDataClassFailsWithoutError

        function tAnyMatchingNotificationPasses( testCase )

            constraint = PassesEventData( testCase.EventSource, ...
                testCase.EventName, testCase.EventData );
            testCase.verifyTrue( constraint.satisfiedBy( @notifyTwice ) )

            function notifyTwice()

                testCase.EventSource.triggerEvent( testCase.EventName, ...
                    testCase.EventData )
                testCase.EventSource.triggerEvent( testCase.EventName, ...
                    CustomEventData( 99 ) )

            end % notifyTwice

        end % tAnyMatchingNotificationPasses

        function tListenerIsRemovedAfterEvaluation( testCase )

            constraint = PassesEventData( testCase.EventSource, ...
                testCase.EventName, testCase.EventData );
            fcn = @() testCase.EventSource.triggerEvent( ...
                testCase.EventName, testCase.EventData );
            testCase.verifyTrue( constraint.satisfiedBy( fcn ) )
            delete( constraint )
            testCase.verifyWarningFree( fcn )

        end % tListenerIsRemovedAfterEvaluation

        function tListenerIsRemovedAfterFunctionError( testCase )

            constraint = PassesEventData( testCase.EventSource, ...
                testCase.EventName, testCase.EventData );
            testCase.verifyError( @() constraint.satisfiedBy( ...
                @failEvaluation ), "testext:ExpectedEvaluationError" )
            delete( constraint )
            testCase.verifyWarningFree( @() ...
                testCase.EventSource.triggerEvent( testCase.EventName, ...
                testCase.EventData ) )

            function failEvaluation()

                error( "testext:ExpectedEvaluationError", ...
                    "The function failed while the listener was active." )

            end % failEvaluation

        end % tListenerIsRemovedAfterFunctionError

    end % methods ( Test )

end % classdef
