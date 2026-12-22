#!/usr/bin/env bash

set -eu

just build
just build-release
just reproducible-build
just format-check
just docs
just lint
just test
just audit
just audit-release
just broken-links
just sbom
