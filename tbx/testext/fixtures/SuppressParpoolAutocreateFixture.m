classdef SuppressParpoolAutocreateFixture < ...
        matlab.unittest.fixtures.Fixture
    %SUPPRESSPARPOOLAUTOCREATEFIXTURE Disable automatic pool creation.

    % Copyright 2026 The MathWorks, Inc.

    properties ( SetAccess = private )
        AutoCreate(1, 1) logical = true
    end % properties ( SetAccess = private )

    methods

        function setup( obj )

            delete( gcp( "nocreate" ) )

            ps = parallel.Settings();
            obj.AutoCreate = ps.Pool.AutoCreate;
            if ps.Pool.AutoCreate
                ps.Pool.AutoCreate = false;
            end % if

        end % setup

        function teardown( obj )

            ps = parallel.Settings();
            ps.Pool.AutoCreate = obj.AutoCreate;

        end % teardown

    end % methods

end % classdef
