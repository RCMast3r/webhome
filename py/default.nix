{
  buildPythonPackage,
  setuptools,
  flask,
  ...
}:
buildPythonPackage {
  pname = "hello-flask";
  version = "1.0.0";
  src = ./.;
  # Enable pyproject.toml (PEP 517)
  pyproject = true;
  build-system = [setuptools];
  propagatedBuildInputs = [
    flask
  ];

  # No tests
  doCheck = false;
}