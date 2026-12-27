# Lists every .nix file below a directory, except the default.nix at its top,
# so that a new module only needs a new file.
{ lib }:
dir:
lib.filter (path: lib.hasSuffix ".nix" (toString path) && path != dir + "/default.nix") (
  lib.filesystem.listFilesRecursive dir
)
