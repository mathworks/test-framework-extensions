classdef tNotifiesPropertyEvent < matlab.unittest.TestCase
    %TNOTIFIESPROPERTYEVENT Tests for NotifiesPropertyEvent.

    % Copyright 2026 The MathWorks, Inc.

    methods ( Test )

        function tEventNotified( testCase )

            % Define function to call
            d = DummyEventClass();
            fcn = @setP;

            function setP()

                d.P = 1;

            end % setP

            % Check that the event was notified
            notifEvt = NotifiesPropertyEvent( d, "P", "PostSet" );
            testCase.verifyThat( fcn, notifEvt )

            % Check running it a second time doesn't cause issues
            testCase.verifyThat( fcn, notifEvt )

            % Check the diagnostic
            diag = notifEvt.getDiagnosticFor( fcn ).DiagnosticText;
            expt = "Event PostSet for property P was " + ...
                "notified by tNotifiesPropertyEvent.tEventNotified/setP.";
            testCase.verifyThat( diag, IsEquivalentText( expt ) )

            % Test the same event with a different function
            fcn2 = @setP2;

            function setP2()

                d.P = 2;

            end % setP2

            testCase.verifyThat( fcn2, notifEvt )

        end % tEventNotified

        function tEventNotNotified( testCase )

            % Define function to call
            d = DummyEventClass();
            fcn = @setQ;

            function setQ()

                d.Q = 1;

            end % setQ

            % Check that the event was not notified
            notNotifEvt = ~NotifiesPropertyEvent( d, "P", "PostSet" );
            testCase.verifyThat( fcn, notNotifEvt )

            % Check the diagnostic
            diag = notNotifEvt.getDiagnosticFor( fcn ).DiagnosticText;
            expt = "Event PostSet for property P was " + ...
                "not notified by " + ...
                "tNotifiesPropertyEvent.tEventNotNotified/setQ.";
            testCase.verifyThat( diag, IsEquivalentText( expt ) )

        end % tEventNotNotified

        function tListenerIsRemovedAfterEvaluation( testCase )

            source = DummyEventClass();
            constraint = NotifiesPropertyEvent( source, "P", "PostSet" );
            testCase.verifyTrue( constraint.satisfiedBy( @setProperty ) )
            delete( constraint )
            testCase.verifyWarningFree( @setProperty )

            function setProperty()

                source.P = 1;

            end % setProperty

        end % tListenerIsRemovedAfterEvaluation

    end % methods ( Test )

end % classdef
