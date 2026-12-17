function plan = buildfile()
%BUILDFILE Build file for the Test Framework Extensions toolbox.

% Copyright 2026 The MathWorks, Inc.

% Define the build plan.
plan = buildplan( localfunctions() );

% Folders and files of interest.
prj = plan.RootFolder;
tbx = fullfile( prj, "tbx" );
code = fullfile( tbx, tbxname() );
doc = fullfile( tbx, tbxname() + "doc" );
tests = fullfile( prj, "tests", ["constraints", "fixtures", "plugins"] );
md = fullfile( doc, "**", "*.md" );

% Package the toolbox by default.
plan.DefaultTasks = "package";

% Add the clean task.
plan( "clean" ) = matlab.buildtool.tasks.CleanTask( ...
    "Description", "Delete outputs and traces" );

% Add the check task group.
plan( "check:code" ) = matlab.buildtool.tasks.CodeIssuesTask( prj, ...
    "IncludeSubfolders", true, ...
    "Configuration", "factory", ...
    "Description", "Assert that there are no project code issues", ...
    "ErrorThreshold", 0, ...
    "WarningThreshold", 0, ...
    "InfoThreshold", 0 );

plan( "check:project" ) = matlab.buildtool.Task( ...
    "Description", "Run MATLAB project checks", ...
    "Actions", @checkProject, ...
    "Inputs", prj );

plan( "check:version" ) = matlab.buildtool.Task( ...
    "Description", "Check Contents.m and matlab.toml versions match", ...
    "Actions", @checkVersion, ...
    "Inputs", [fullfile( code, "Contents.m" ), ...
    fullfile( prj, "matlab.toml" )] );

% Keep intentional warnings and platform-specific assumption skips.
plan( "test" ) = matlab.buildtool.tasks.TestTask( tests, ...
    "IncludeSubfolders", false, ...
    "Strict", false, ...
    "Description", "Assert that all project tests pass", ...
    "SourceFiles", code, ...
    "SupportingFiles", fullfile( prj, "tests", "testresources" ), ...
    "RunOnlyImpactedTests", true, ...
    "TestResults", ".buildtool/test-results.xml", ...
    "CodeCoverageResults", ".buildtool/coverage.xml", ...
    "Dependencies", "check" );

% Add the documentation task.
plan( "doc" ) = DocMakerTask( md, ...
    "Description", "Generate the toolbox documentation", ...
    "Dependencies", "test", ...
    "Theme", "light", ...
    "FigureTheme", "light", ...
    "FigureSize", [600 400] );

% Add the package task.
plan( "package" ) = matlab.buildtool.tasks.PackageTask( ...
    "Test_Framework_Extensions", "Dependencies", "doc" );
plan( "package" ).Actions( end+1 ) = @versionPackage;

% Recheck the release tag on every package build.
plan( "package" ).DisableIncremental = true;
plan( "package" ).DisableOutputCache = true;

end % buildfile

function name = tbxname()
%TBXNAME Toolbox short name.

arguments ( Output )
    name(1, 1) string
end % arguments ( Output )

name = "testext";

end % tbxname

function checkProject( ~ )
%CHECKPROJECT Identify and report project issues.

prj = currentProject();
prj.updateDependencies();
checkResults = table( prj.runChecks() );
passed = checkResults.Passed;
if any( ~passed )
    disp( checkResults( ~passed, : ) )
else
    fprintf( 1, "** All project checks passed.\n\n" )
end % if
assert( all( passed ), ...
    "buildfile:checkProject:ProjectCheckFailed", ...
    "At least one project check failed. Resolve the failures above." )

end % checkProject

function checkVersion( context )
%CHECKVERSION Ensure the source and package versions agree.

versionString = toolboxVersion( context.Plan.RootFolder );
tomlFile = fullfile( context.Plan.RootFolder, "matlab.toml" );
tomlLines = strip( readlines( tomlFile ) );
versionLine = tomlLines( startsWith( tomlLines, "version = " ) );
assert( isscalar( versionLine ), ...
    "buildfile:checkVersion:InvalidPackageVersion", ...
    "matlab.toml must contain exactly one package version." )
tomlVersion = strip( extractAfter( versionLine, "version = " ), ...
    "both", """" );
assert( versionString == tomlVersion, ...
    "buildfile:checkVersion:VersionPackageMismatch", ...
    "Contents.m version %s does not match matlab.toml version %s.", ...
    versionString, tomlVersion )

end % checkVersion

function versionString = toolboxVersion( projectRoot )
%TOOLBOXVERSION Read this checkout, avoiding installed toolbox copies.

arguments ( Input )
    projectRoot(1, 1) string
end % arguments ( Input )

arguments ( Output )
    versionString(1, 1) string
end % arguments ( Output )

contents = readlines( fullfile( ...
    projectRoot, "tbx", tbxname(), "Contents.m" ) );
versionLine = contents( startsWith( contents, "% Version " ) );
assert( isscalar( versionLine ), ...
    "buildfile:toolboxVersion:InvalidContents", ...
    "Contents.m must contain exactly one version header." )
versionString = extractBefore( ...
    extractAfter( versionLine, "% Version " ), " " );

end % toolboxVersion

function versionPackage( context )
%VERSIONPACKAGE Validate version tags before creating the package.

ref = string( getenv( "GITHUB_REF" ) );
if strcmp( getenv( "GITHUB_ACTIONS" ), "true" ) && ...
    startsWith( ref, "refs/tags/v" )
    versionString = toolboxVersion( context.Plan.RootFolder );
    tagVersion = extractAfter( ref, "refs/tags/v" );
    assert( versionString == tagVersion, ...
        "buildfile:checkReleaseVersion:VersionTagMismatch", ...
        "Contents.m version %s does not match release tag version %s.", ...
        versionString, tagVersion )
end % if

end % versionPackage
