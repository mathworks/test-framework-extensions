classdef PassesEventData < matlab.unittest.constraints.Constraint & handle
    %PASSESEVENTDATA Verify that an event passes custom event data.

    % Copyright 2026 The MathWorks, Inc.

    properties ( SetAccess = immutable )
        % Handle to the source of the event.
        EventSource(:, 1) handle {isvalid, mustBeScalarOrEmpty} = ...
            gobjects( 0 )
        % Name of the event.
        EventName(1, 1) string = ""
        % Custom event data.
        EventData(:, 1) event.EventData ...
            {isvalid, mustBeScalarOrEmpty} = event.EventData.empty(0, 1)
    end % properties ( SetAccess = immutable )

    properties ( Access = private )
        % Logical flag for the constraint being negated.
        Negated(1, 1) logical = false()
        % Flag indicating whether the test has passed.
        TestPassed(1, :) logical = logical.empty(1, 0)
        % Function that has been evaluated.
        EvaluatedFunction(1, :) function_handle {mustBeScalarOrEmpty} = ...
            function_handle.empty(1, 0)

    end % properties ( Access = private )

    methods

        function obj = PassesEventData( source, eventName, eventData )
            %PASSESEVENTDATA Constructor, accepting the event source, event
            %name, and event data.

            arguments ( Input )
                source(1, 1) handle {isvalid}
                eventName(1, 1) string
                eventData(1, 1) event.EventData
            end % arguments ( Input )

            obj.EventSource = source;
            obj.EventName = eventName;
            obj.EventData = eventData;

        end % PassesEventData

        function tf = satisfiedBy( obj, fcnToCall )

            if ~obj.Negated
                tf = obj.evaluateConstraint( fcnToCall );
            else
                tf = ~obj.evaluateConstraint( fcnToCall );
            end % if

        end % satisfiedBy

        function diag = getDiagnosticFor( obj, fcn )

            if ~obj.Negated

                obj.evaluateConstraint( fcn );
                fcnName = func2str( obj.EvaluatedFunction );

                if obj.TestPassed
                    str = "The event data of type " + ...
                        class( obj.EventData ) + ...
                        " for the event " + obj.EventName + ...
                        " was passed when the function " + fcnName + ...
                        " was called.";
                elseif ~obj.TestPassed
                    str = "The event data of type " + ...
                        class( obj.EventData ) + ...
                        " for the event " + obj.EventName + ...
                        " was not passed when the function " + ...
                        fcnName + " was called.";
                else
                    str = "The test has not been run yet";
                end % if

                diag = matlab.unittest.diagnostics.StringDiagnostic( str );

            else

                diag = getNegativeDiagnosticFor( obj, fcn );

            end % if

        end % getDiagnosticFor

        function obj = not( obj )

            obj.Negated = ~obj.Negated;

        end % not

    end % methods

    methods ( Access = protected )

        function diag = getNegativeDiagnosticFor( obj, fcn )

            if obj.Negated

                obj.evaluateConstraint( fcn );
                fcnName = func2str( obj.EvaluatedFunction );

                if ~obj.TestPassed
                    str = "The event data of type " + ...
                        class( obj.EventData ) + ...
                        " for the event " + obj.EventName + ...
                        " was not passed when the function " + ...
                        fcnName + " was called.";
                elseif obj.TestPassed
                    str = "The event data of type " + ...
                        class( obj.EventData ) + ...
                        " for the event " + obj.EventName + ...
                        " was passed when the function " + fcnName + ...
                        " was called.";
                else
                    str = "The test has not been run yet.";
                end % if

                diag = matlab.unittest.diagnostics.StringDiagnostic( str );

            else

                diag = getDiagnosticFor( obj, fcn );

            end % if

        end % getNegativeDiagnosticFor

    end % methods ( Access = protected )

    methods ( Access = private )

        function tf = evaluateConstraint( obj, fcnToCall )

            % If the function has already been evaluated with this function
            % handle, don't re-evaluate.
            if ~isempty( obj.EvaluatedFunction ) && ...
                isequal( obj.EvaluatedFunction, fcnToCall )
                tf = obj.TestPassed;
                return
            end % if

            % Default state is to assume that the constraint is false.
            tf = false;

            % Add a listener to the event source for the desired event.
            eventListener = listener( obj.EventSource, obj.EventName, ...
                @onEventReceived );
            listenerCleanup = onCleanup( @() delete( eventListener ) );

            % Run the function.
            fcnToCall();

            % Store the result.
            obj.TestPassed = tf;
            obj.EvaluatedFunction = fcnToCall;

            function onEventReceived( ~, e )

                matches = strcmp( class( e ), class( obj.EventData ) );
                if ~matches
                    return
                end % if

                props = setdiff( properties ( obj.EventData ), ...
                    ["Source", "EventName"] );
                for propIdx = 1 : numel( props )
                    prop = props{propIdx};
                    matches = matches && ...
                        isequal( e.(prop), obj.EventData.(prop) );
                end % for

                % Any matching notification satisfies the constraint.
                tf = tf || matches;

            end % onEventReceived

        end % evaluateConstraint

    end % methods ( Access = private )

end % classdef
