# `NotifiesEvent`

A custom MATLAB unit test constraint to verify that a specified event has been notified by a function or method.

## Overview

`NotifiesEvent` is a subclass of [`matlab.unittest.constraints.Constraint`](https://www.mathworks.com/help/matlab/ref/matlab.unittest.constraints.constraint-class.html) that checks whether a function, when called, triggers (notifies) a specific event on a given handle object.

## Properties

| Property           | Access     | Description                                                                                       |
|--------------------|------------|---------------------------------------------------------------------------------------------------|
| `EventSource`      | Read-only  | Handle to the source of the event.                                                                |
| `EventName`        | Read-only  | Name of the event to listen for.                                                                  |

## Constructor

### `NotifiesEvent(source, eventName)`

- **Description**: Constructs the constraint.
- **Inputs**:
  - `source` (`handle`): The handle object that is the source of the event.
  - `eventName` (`string`): The name of the event to listen for.

**Example:**

```text
c = NotifiesEvent( myObj, "MyEvent" );
```

## Usage Example

Save each class below in a separate `.m` file whose name matches the class.

```text
classdef MyHandle < handle

    events ( NotifyAccess = private )
        MyEvent
    end % events ( NotifyAccess = private )

    methods

        function trigger( obj )

            obj.notify( "MyEvent" )

        end % trigger

    end % methods

end % classdef
```

```text
classdef tNotifiesEvent < matlab.unittest.TestCase

    methods ( Test )

        function tEventNotified( testCase )

            obj = MyHandle();
            testCase.verifyThat( @() obj.trigger(), NotifiesEvent( obj, ...
                "MyEvent" ) )

        end % tEventNotified

        function tEventNotNotified( testCase )

            obj = MyHandle();
            testCase.verifyThat( @() disp( "no event" ), ...
                ~NotifiesEvent( obj, "MyEvent" ) )

        end % tEventNotNotified

    end % methods ( Test )

end % classdef
```

## Constraint Behavior

The constraint caches the result for the most recently evaluated function handle, so diagnostics do not call the function again. Use a new constraint to repeat an evaluation with the same handle. Negation with `~` changes the existing handle object; use separate instances for independent positive and negative checks.

- **Satisfied if**:
  The provided function, when called, notifies the specified event on the given event source handle.
- **Negation**:
  Use `~` (`not`) to assert that the event is **not** notified by the function.

## See Also

- [`matlab.unittest.constraints.Constraint`](https://www.mathworks.com/help/matlab/ref/matlab.unittest.constraints.constraint-class.html)
- [`listener`](https://www.mathworks.com/help/matlab/ref/handle.listener.html)
- [`notify`](https://www.mathworks.com/help/matlab/ref/handle.notify.html)
