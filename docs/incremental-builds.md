# Incremental Classic server builds

The first build seeds a BuildKit cache and will still compile the full server.
Subsequent builds reuse the CMake object directory and ccache entries on the same
builder. The source is checked out at the explicitly pinned revisions and patched
fresh on every source change; only changed files are synchronized into the cached
CMake source tree. CMake is configured on every compile, and all install output
is written outside the cache into the image. A toolchain/package change discards
the object directory. Runtime containers and database volumes are not changed.

Run from this repository:

```sh
./scripts/build-classic.sh
```

To build review commits without changing the default pins:

```sh
CORE_REVISION=<full-core-commit> PLAYERBOTS_REVISION=<full-playerbots-commit> ./scripts/build-classic.sh
```

Use full commit IDs, not branch names. Images retain the revision-specific tag
and the local rolling tag; building either image does not deploy it.

To diagnose cache behavior, examine the plain build log and the ccache summary.
A change to one implementation file should recompile that file and any actual
dependents, then relink. Common headers, build flags and LTO may still cause
substantial work. A cache miss, builder cache eviction or new builder can also
require a full build.

For a fresh workspace and compiler cache without deleting the existing cache,
choose a new cache epoch:

```sh
BUILD_CACHE_EPOCH=2 ./scripts/build-classic.sh
```

The caches are local to the BuildKit builder and partitioned by platform (and,
for CMake objects, expansion). BuildKit cache pruning may remove them. Use the
same Docker Desktop builder for subsequent incremental builds.

## Validation

- First build the default pins with the current server left running.
- Repeat with the same pins; the build should reuse image layers.
- Build a review commit that changes only one .cpp file; verify the build log
  lists only the affected compiled targets and the necessary link/install steps.
- Confirm the build reports the requested revisions and boots a test server
  against an appropriate backup/copy of the database before replacing production.
- Compare the cold and warm build times on the M1 host.

The first cold build and subsequent warm builds must be measured on the target
Docker host; no exact timing improvement is guaranteed.
