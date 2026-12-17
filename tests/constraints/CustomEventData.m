classdef CustomEventData < event.EventData
    %CUSTOMEVENTDATA Test helper class.

    % Copyright 2026 The MathWorks, Inc.

    properties
        Value(1, 1) double
    end % properties

    methods

        function obj = CustomEventData( val )

            arguments ( Input )
                val(1, 1) double
            end % arguments ( Input )

            obj.Value = val;

        end % CustomEventData

    end % methods

end % classdef
