#!/usr/bin/env bash

set -eu

# Set up nix environment with all necessary tools and dependencies
nix develop --command bash -c "
just build ;
just build-release ;
just reproducible-build ;
just format-check ;
just docs ;
just lint ;
just test ;
just audit ;
just audit-release ;
just broken-links ;
just sbom
"
