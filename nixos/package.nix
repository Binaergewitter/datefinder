{ lib, python3, ruff, ty }:

let
  pythonPackages = python3.pkgs;

  pythonDeps = with pythonPackages; [
    django
    django-allauth
    channels
    daphne
    apprise
    whitenoise
    python-dotenv
    jinja2
    asgiref
    requests
    pyjwt
    cryptography
    psycopg2
    opentelemetry-api
    opentelemetry-sdk
    redis
    channels-redis
  ];

  # test-only deps (imported solely by calendar_app/tests_caldav_client.py);
  # kept out of `dependencies` so deployments don't carry the CalDAV client lib.
  pythonTestDeps = with pythonPackages; [
    caldav
  ];

  pythonWithDeps = python3.withPackages (_ps: pythonDeps ++ pythonTestDeps);

in pythonPackages.buildPythonApplication {
  pname = "datefinder";
  version = "1.1.0";
  pyproject = true;

  src = ./..;

  build-system = with pythonPackages; [
    setuptools
    wheel
  ];

  dependencies = pythonDeps;

  nativeCheckInputs = [
    ruff
    ty
  ] ++ pythonTestDeps;

  postPatch = lib.optionalString (lib.versionAtLeast ty.version "0.0.100") ''
    substituteInPlace pyproject.toml \
      --replace-fail 'unresolved-attribute = "ignore"' 'missing-attribute = "ignore"' \
      --replace-fail 'invalid-method-override = "ignore"' 'incompatible-method-override = "ignore"'
  '';

  checkPhase = ''
    runHook preCheck
    ruff check .
    ty check --python ${pythonWithDeps}/bin/python --extra-search-path . .
    ${pythonWithDeps}/bin/python -m unittest calendar_app.tests_consumers
    runHook postCheck
  '';

  meta = with lib; {
    description = "Podcast Date Finder - coordinate podcast recording dates";
    license = licenses.mit;
    platforms = platforms.linux ++ platforms.darwin;
  };
}
