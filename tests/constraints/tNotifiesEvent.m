classdef tNotifiesEvent < matlab.unittest.TestCase
    %TNOTIFIESEVENT Tests for NotifiesEvent.

    % Copyright 2026 The MathWorks, Inc.

    methods ( Test )

        function tEventNotified( testCase )

            % Define function to call
            d = DummyEventClass();
            fcn = @() d.notifyTestEvent();

            % Check that the event was notified
            eventName = "TestEvent";
            notifEvt = NotifiesEvent( d, eventName );
            testCase.verifyThat( fcn, notifEvt )

            % Check running it a second time doesn't cause issues
            testCase.verifyThat( fcn, notifEvt )

            % Check the diagnostic
            diag = notifEvt.getDiagnosticFor( fcn ).DiagnosticText;
            expt = "Event TestEvent was notified by @()" + ...
                "d.notifyTestEvent().";
            testCase.verifyThat( diag, IsEquivalentText( expt ) )

            % Test the same event with a different function
            fcn2 = @() d.notifyTestEventAgain();
            testCase.verifyThat( fcn2, notifEvt )

        end % tEventNotified

        function tEventNotNotified( testCase )

            % Define function to call
            d = DummyEventClass();
            fcn = @() d.notifyTestEvent();

            % Check that the event was not notified
            eventName = "TestEvent2";
            notNotifEvt = ~NotifiesEvent( d, eventName );
            testCase.verifyThat( fcn, notNotifEvt )

            % Check the diagnostic
            diag = notNotifEvt.getDiagnosticFor( fcn ).DiagnosticText;
            expt = "Event TestEvent2 was not notified " + ...
                "by @()d.notifyTestEvent().";
            testCase.verifyThat( diag, IsEquivalentText( expt ) )

        end % tEventNotNotified

        function tMissingEventHasFailureDiagnostic( testCase )

            source = DummyEventClass();
            fcn = @() source.notifyTestEvent();
            constraint = NotifiesEvent( source, "TestEvent2" );
            diagnostic = constraint.getDiagnosticFor( fcn );
            diagnostic.diagnose()
            testCase.verifyTrue( contains( diagnostic.DiagnosticText, ...
                "Event TestEvent2 was not notified" ) )

        end % tMissingEventHasFailureDiagnostic

        function tListenerIsRemovedAfterEvaluation( testCase )

            source = DummyEventClass();
            constraint = NotifiesEvent( source, "TestEvent" );
            testCase.verifyTrue( constraint.satisfiedBy( ...
                @() source.notifyTestEvent() ) )
            delete( constraint )
            testCase.verifyWarningFree( @() source.notifyTestEvent() )

        end % tListenerIsRemovedAfterEvaluation

    end % methods ( Test )

end % classdef
