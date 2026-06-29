{
  description = "Mogok dev environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    flake-utils.url = "github:numtide/flake-utils";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      flake-utils,
      rust-overlay,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;
          overlays = [ (import rust-overlay) ];
        };
        rustToolchain = pkgs.rust-bin.stable."1.95.0".default.override {
          extensions = [
            "rust-src"
            "rust-analyzer"
            "rustfmt"
            "clippy"
          ];
        };
      in
      {
        devShells.default = pkgs.mkShell {
          nativeBuildInputs = with pkgs; [
            rustToolchain
            cargo-make
            cargo-binstall
            cargo-nextest
            diesel-cli
            pkg-config
            nodejs_22
            bun
            sccache
            taplo
            # cargo-machete, ast-grep は cargo make が binstall で管理
          ];

          buildInputs = with pkgs; [
            openssl
            postgresql.lib
          ];

          # 物理メモリ 32GiB に対し、cargo 既定の jobs=論理CPU数(10) では
          # diesel/async-graphql の重いクレート型チェックが並列でメモリを食い尽くす。
          # 並列 rustc 数を 4 に制限してメモリ枯渇（スワップ→フリーズ）を防ぐ。
          CARGO_BUILD_JOBS = "4";

          # sccache でコンパイルキャッシュを worktree 間で共有する。
          # 各 worktree は独立した target/ を持つため、これが無いと同じ master を
          # worktree ごとに再コンパイルしてしまう。sccache はキャッシュが効かない
          # incremental ビルドを前提にするため CARGO_INCREMENTAL=0 を併設する。
          RUSTC_WRAPPER = "sccache";
          CARGO_INCREMENTAL = "0";
          SCCACHE_CACHE_SIZE = "40G";

          shellHook = ''
            echo "🦀 Rust: $(rustc --version)"
            echo "📦 Node: $(node --version)"
            echo "🥟 Bun: $(bun --version)"
            echo "⚙️  CARGO_BUILD_JOBS=$CARGO_BUILD_JOBS  RUSTC_WRAPPER=$RUSTC_WRAPPER"
          '';
        };
      }
    );
}
