# `PassesEventData`

A custom MATLAB unit test constraint to verify that a specific event passes custom event data when notified.

## Overview

`PassesEventData` is a subclass of [`matlab.unittest.constraints.Constraint`](https://www.mathworks.com/help/matlab/ref/matlab.unittest.constraints.constraint-class.html) that checks whether a function, when called, triggers a specific event on a given handle object and passes event data of the expected type and property values.

## Properties

| Property         | Access     | Description                                                                                                    |
|------------------|------------|----------------------------------------------------------------------------------------------------------------|
| `EventSource`    | Read-only  | Handle to the source object for the event.                                                                     |
| `EventName`      | Read-only  | Name of the event being monitored.                                                                             |
| `EventData`      | Read-only  | Custom event data object of type derived from `event.EventData`, expected to be passed with the event.         |

## Constructor

### `PassesEventData(source, eventName, eventData)`

- **Description**: Constructs the constraint.
- **Inputs**:
  - `source` (`handle`): The handle object that is the source of the event.
  - `eventName` (`string`): The name of the event to listen for.
  - `eventData` (`event.EventData`): The expected custom event data object.

**Example:**

```text
evtData = MyCustomEventData( "SomeValue" );
c = PassesEventData( myObj, "MyEvent", evtData );
```

## Usage Example

Save each class below in a separate `.m` file whose name matches the class.

Suppose you have a class that notifies an event with custom event data:

```text
classdef MyEventData < event.EventData

    properties
        Value
    end % properties

    methods

        function obj = MyEventData( val )
            obj.Value = val;
        end % MyEventData

    end % methods

end % classdef
```

```text
classdef MyHandle < handle

    events ( NotifyAccess = private )
        MyEvent
    end % events ( NotifyAccess = private )

    methods

        function trigger( obj, val )
            obj.notify( "MyEvent", MyEventData( val ) )
        end % trigger

    end % methods

end % classdef
```

```text
classdef tPassesEventData < matlab.unittest.TestCase

    methods ( Test )

        function tCustomEventData( testCase )

            obj = MyHandle();
            evtData = MyEventData( 42 );
            testCase.verifyThat( @() obj.trigger( 42 ), ...
                PassesEventData( obj, "MyEvent", evtData ) )

        end % tCustomEventData

        function tEventDataNotPassed( testCase )

            obj = MyHandle();
            evtData = MyEventData( 99 );
            testCase.verifyThat( @() obj.trigger( 42 ), ...
                ~PassesEventData( obj, "MyEvent", evtData ) )

        end % tEventDataNotPassed

    end % methods ( Test )

end % classdef
```

## Constraint Behavior

The constraint caches the result for the most recently evaluated function handle, so diagnostics do not call the function again. Use a new constraint to repeat an evaluation with the same handle. Negation with `~` changes the existing handle object; use separate instances for independent positive and negative checks.

- **Satisfied if**:
  The provided function, when called, notifies the specified event on the event source and passes event data of the same class and with all public property values equal to those in `EventData`, except the inherited `Source` and `EventName` properties. Any matching notification during the function call satisfies the constraint.
- **Negation**:
  Use `~` (`not`) to assert that the event data does **not** match the expected data.

## See Also

- [`matlab.unittest.constraints.Constraint`](https://www.mathworks.com/help/matlab/ref/matlab.unittest.constraints.constraint-class.html)
- [`listener`](https://www.mathworks.com/help/matlab/ref/handle.listener.html)
- [`event.EventData`](https://www.mathworks.com/help/matlab/ref/event.eventdata-class.html)
- [`notify`](https://www.mathworks.com/help/matlab/ref/handle.notify.html)
