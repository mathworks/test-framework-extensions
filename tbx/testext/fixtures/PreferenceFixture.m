classdef PreferenceFixture < matlab.unittest.fixtures.Fixture
    %PREFERENCEFIXTURE Override preferences and restore them on teardown.

    % Copyright 2026 The MathWorks, Inc.

    properties ( SetAccess = private )
        Group(1, 1) string
        Name(1, 1) string
        ValueOriginal
        ValueFixture
    end % properties ( SetAccess = private )

    methods

        function obj = PreferenceFixture( group, pref, value )

            arguments ( Input )
                group(1, 1) string
                pref(1, 1) string = ""
                value = []
            end % arguments ( Input )

            obj.Group = group;

            obj.Name = pref;
            obj.ValueFixture = value;

        end % PreferenceFixture

        function setup( obj )

            % No preference name - work at the preference group level
            if obj.Name == ""

                if ispref( obj.Group )

                    % Preference group exists - store its contents and
                    % restore the entire group on teardown.
                    obj.ValueOriginal = getpref( obj.Group );
                    obj.addTeardown( @() obj.restorePrefGroup() )

                else

                    % Preference group does not exist - remove the entire
                    % group on teardown.
                    obj.addTeardown( @() obj.removePrefGroup() )

                end % if

            % Work with a preference within a group
            else

                if ~ispref( obj.Group )

                    % Preference group does not exist - remove the entire
                    % group on teardown.
                    obj.addTeardown( @() obj.removePrefGroup() )

                elseif ~ispref( obj.Group, obj.Name )

                    % Group exists but specific preference does not. Remove
                    % the specific preference on teardown.
                    obj.addTeardown( @() obj.removePref() )

                else

                    % The preference exists. Store its original value and
                    % restore on teardown.
                    obj.ValueOriginal = getpref( obj.Group, obj.Name );
                    obj.addTeardown( @setpref, obj.Group, obj.Name, ...
                        obj.ValueOriginal )

                end % if

                % Set the pref value
                setpref( obj.Group, obj.Name, obj.ValueFixture )

            end % if

        end % setup

    end % methods

    methods ( Access = protected )

        function tf = isCompatible( obj, otherObj )

            c(1) = obj.Group == otherObj.Group;
            c(2) = obj.Name == otherObj.Name;
            c(3) = isequal( obj.ValueFixture, otherObj.ValueFixture );

            tf = all( c );

        end % isCompatible

    end % methods ( Access = protected )

    methods ( Access = private )

        function restorePrefGroup( obj )

            obj.removePrefGroup();
            fn = fieldnames( obj.ValueOriginal );
            for k = 1:numel( fn )
                pn = fn{k};
                setpref( obj.Group, pn, obj.ValueOriginal.(pn) )
            end % for

        end % restorePrefGroup

        function removePrefGroup( obj )

            if ispref( obj.Group )
                rmpref( obj.Group )
            end % if

        end % removePrefGroup

        function removePref( obj )

            if ispref( obj.Group, obj.Name )
                rmpref( obj.Group, obj.Name )
            end % if

        end % removePref

    end % methods ( Access = private )

end % classdef
