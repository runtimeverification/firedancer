{ pkgs ? import <nixpkgs> { } }:

# This shell provides the minimum viable environment for Firedancer development.
# The key issue: NixOS mkShell has broken C++ header paths when using gcc directly.
# Solution: Use a minimal buildInputs and let the system handle most compilation.

(pkgs.mkShell.override { stdenv = pkgs.gcc15Stdenv; }) {
  packages = [ ]; 
  buildInputs = with pkgs; [ 
    # Build tools
    gnumake
    cmake
    autoconf
    automake
    libtool
    patch
    perl
    flex
    bison
    gettext
    pkg-config
    
    # Compilers - need both GCC and Clang (Clang for fuzzing)
    clang
    llvm
    
    # Libraries that Firedancer needs
    protobuf
    lz4
    zstd
    
    # For Rust/bindgen
    libclang
    rustc 
    cargo
    
    # System dev headers
    systemd.dev
  ];

  # Environment variables
  LIBCLANG_PATH = "${pkgs.libclang.lib}/lib";
  PROTOC = "${pkgs.protobuf}/bin/protoc";
  
  # Allow -march=native for performance (disable Nix's reproducibility enforcement)
  NIX_ENFORCE_NO_NATIVE = "0";

  # Bindgen configuration for Rust
  BINDGEN_EXTRA_CLANG_ARGS = "-I${pkgs.systemd.dev}/include";

  # Shell hook
  shellHook = ''
    echo "=== Firedancer Build Environment ==="
    echo "CC: $(which gcc)"
    echo "CXX: $(which g++)"
    echo "PROTOC: $PROTOC"
    echo ""
    echo "Run 'git submodule update --init --recursive' if you haven't already"
    echo "Run './deps.sh +dev' to build dependencies"
    echo "Then run 'CC=clang CXX=clang++ EXTRA_CPPFLAGS=\"-Wno-unterminated-string-initialization\" make -j EXTRAS=\"lz4 zstd secp256k1 fuzz\" BASEDIR=fuzz-build' to build fuzz tests"
    echo "Note: Fuzz builds REQUIRE Clang (fuzzer sanitizers are Clang-only)"
    echo "Use ./fuzz-build/native/clang/lib/libfd_exec_sol_compat.so for fuzzing"
    echo "===================================="
  '';
}
