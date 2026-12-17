classdef NotifiesPropertyEvent < ...
        matlab.unittest.constraints.Constraint & handle
    %NOTIFIESPROPERTYEVENT Constraint to verify that a property event has
    %been notified.

    % Copyright 2026 The MathWorks, Inc.

    properties ( SetAccess = immutable )
        % Event source object.
        EventSource(:, 1) handle {isvalid, mustBeScalarOrEmpty} = ...
            gobjects( 0 )
        % Property name.
        PropertyName(1, 1) string = ""
        % Property event name.
        EventName(1, 1) string {mustBeMember( EventName, ...
            ["PreGet", "PostGet", "PreSet", "PostSet"] )} = "PostSet"
    end % properties ( SetAccess = immutable )

    properties ( Access = private )
        % Logical flag for the constraint being negated.
        Negated(1, 1) logical = false()
        % Logical flag for the test passing or failing.
        TestPassed(1, :) logical ...
            {mustBeScalarOrEmpty} = logical.empty(1, 0)
        % Function to evaluate.
        EvaluatedFunction(1, :) function_handle {mustBeScalarOrEmpty}
    end % properties ( Access = private )

    methods

        function obj = NotifiesPropertyEvent( eventSource, ...
                propertyName, eventName )
            %NOTIFIESPROPERTYEVENT Constructor, accepting the event source,
            %property name, and event name.

            arguments ( Input )
                eventSource(1, 1) handle {isvalid}
                propertyName(1, 1) string
                eventName(1, 1) string ...
                    {mustBeMember( eventName, ["PreGet", "PostGet", ...
                    "PreSet", "PostSet"] )} = "PostSet"
            end % arguments ( Input )

            obj.EventSource = eventSource;
            obj.PropertyName = propertyName;
            obj.EventName = eventName;

        end % NotifiesPropertyEvent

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
                    str = "Event " + obj.EventName + ...
                        " for property " + obj.PropertyName + ...
                        " was notified by " + fcnName + ".";
                elseif ~obj.TestPassed
                    str = "Event " + obj.EventName + ...
                        " for property " + obj.PropertyName + ...
                        " was not notified by " + fcnName + ".";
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
                    str = "Event " + obj.EventName + ...
                        " for property " + obj.PropertyName + ...
                        " was not notified by " + fcnName + ".";
                elseif obj.TestPassed
                    str = "Event " + obj.EventName + ...
                        " for property " + obj.PropertyName + ...
                        " was notified by " + fcnName + ".";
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

            % Add a listener to the event source for the desired property
            % event.
            eventListener = listener( obj.EventSource, ...
                obj.PropertyName, ...
                obj.EventName, @onEventReceived );
            listenerCleanup = onCleanup( @() delete( eventListener ) );

            % Run the function.
            fcnToCall();

            % Store the result.
            obj.TestPassed = tf;
            obj.EvaluatedFunction = fcnToCall;

            function onEventReceived( ~, ~ )

                tf = true;

            end % onEventReceived

        end % evaluateConstraint

    end % methods ( Access = private )

end % classdef
