{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
  runCommandCC,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "aws-lambda-c";
  version = "1.0.0";

  src = fetchFromGitHub {
    owner = "typeparameter";
    repo = "aws-lambda-c";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Atu5lTLzRe6sveKkQXJjDm8iy8cKh1aNgMY+Z4EMVA4=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  makeFlags = [ "PREFIX=${placeholder "out"}" ];

  passthru = {
    tests = {
      pkg-config = testers.hasPkgConfigModules { package = finalAttrs.finalPackage; };

      # Builds the example handler against the library
      hello = runCommandCC "aws-lambda-c-test-hello" { buildInputs = [ finalAttrs.finalPackage ]; } ''
        $CC -std=c89 -pedantic -Wall ${finalAttrs.src}/examples/hello/main.c -llambda -o $out
      '';
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "AWS Lambda runtime for C";
    homepage = "https://github.com/typeparameter/aws-lambda-c";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ typeparameter ];
    pkgConfigModules = [ "lambda" ];
    platforms = lib.platforms.unix;
  };
})
