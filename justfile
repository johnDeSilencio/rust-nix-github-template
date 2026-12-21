build:
	cargo auditable build

build-release:
	cargo auditable build --release

clean:
	cargo clean

run:
	cargo run

format:
	cargo fmt

format-check:
	cargo fmt --check

docs:
	cargo doc --no-deps

lint:
	cargo clippy

test:
	cargo test
