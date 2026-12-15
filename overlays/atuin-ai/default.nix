{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  openssl,
  sqlite,
  zstd,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "atuin-ai";
  version = "0.1.0-unstable-2026-11-23";

  src = fetchFromGitHub {
    owner = "atuinsh";
    repo = "atuin-ai";
    rev = "c1514876b950a915656592d7fe555f994db1b7e4";
    hash = "sha256-Yfhln16VyyiuxeR02KLPBP8RPCySdt+smFYUhKi1vAQ=";
  };

  sourceRoot = "${finalAttrs.src.name}/client";

  cargoLock.lockFile = "${finalAttrs.src}/client/Cargo.lock";

  nativeBuildInputs = [pkg-config];
  buildInputs = [
    openssl
    sqlite
    zstd
  ];

  doCheck = false;

  meta = {
    description = "Atuin AI shell agent: press ? at an empty prompt to chat with an Atuin AI server";
    homepage = "https://github.com/atuinsh/atuin-ai";
    license = lib.licenses.mit;
    mainProgram = "atuin-ai";
  };
})
