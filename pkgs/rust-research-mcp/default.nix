# rust-research-mcp: MCP server that searches academic papers and downloads
# their PDFs (https://crates.io/crates/rust-research-mcp).
{ lib, rustPlatform, fetchCrate, pkg-config, openssl }:

rustPlatform.buildRustPackage rec {
  pname = "rust-research-mcp";
  version = "0.6.7";

  src = fetchCrate {
    inherit pname version;
    hash = "sha256-Z+7Bq4R4CX0wwdjY5DpC4gu0XcVXdaK4veFTYUkDYOo=";
  };

  cargoHash = "sha256-zwhQ2ksFbedeuzTaJI+9t9of6es7RJa6JwRHQRznqBY=";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ openssl ];

  # The tests talk to paper repositories over the network.
  doCheck = false;

  meta = {
    description = "MCP server for academic paper search, retrieval and metadata";
    homepage = "https://github.com/Ladvien/sci_hub_mcp";
    license = lib.licenses.gpl3Only;
    mainProgram = "rust-research-mcp";
  };
}
