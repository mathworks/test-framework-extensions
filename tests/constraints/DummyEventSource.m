classdef DummyEventSource < handle
    %DUMMYEVENTSOURCE Test helper class.

    % Copyright 2026 The MathWorks, Inc.

    events ( NotifyAccess = private )
        TestEvent
    end % events ( NotifyAccess = private )

    methods

        function triggerEvent( obj, eventName, eventData )

            notify( obj, eventName, eventData )

        end % triggerEvent

    end % methods

end % classdef
