classdef DummyEventClass < handle
    %DUMMYEVENTCLASS Test helper class.

    % Copyright 2026 The MathWorks, Inc.

    properties ( SetObservable )
        P(1, 1) double = 0
        Q(1, 1) double = 0
    end % properties ( SetObservable )

    events ( NotifyAccess = private )
        TestEvent
        TestEvent2
    end % events ( NotifyAccess = private )

    methods

        function notifyTestEvent( testCase )

            testCase.notify( "TestEvent" )

        end % notifyTestEvent

        function notifyTestEventAgain( testCase )

            testCase.notify( "TestEvent" )

        end % notifyTestEventAgain

    end % methods

end % classdef
