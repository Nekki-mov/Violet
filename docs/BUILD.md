# Native build notes

This is a source-first review snapshot, not a reproducible binary release yet.

## Exact tested artifacts

If you already have the original local Violet bundle, reconstruct its exact bytes in a new directory:

```sh
python3 tools/assemble-local.py /path/to/original-bundle /path/to/new-bundle
```

The tool verifies every source and artifact against the original bundle manifest. It refuses to overwrite an existing output. Then run `./install.sh --verify` from the new bundle.

## Rebuilding from source (not yet validated end to end)

Iwasawa and Yui use Debian `plasma-workspace` source version `6.3.6-2`, with Debian patches applied by `dpkg-source -x`. Obtain the matching signed source archives and install matching build dependencies from Debian. The included `.dsc` is a source descriptor, not the source tarballs themselves. See `bundle/packages/native/source/BUILD.txt` and `debian-copyright`.

Apply `iwasawa.patch` and `yui.patch` from that directory with `patch -p1` in the extracted source root. The original Iwasawa patch includes a redundant `RunCommand.qml.original`; clean it in a subsequent reviewed revision. Build using CMake/Ninja with the options in BUILD.txt, targets `krunner` and `org.kde.plasma.notifications`. Yuri's CMake project is in `bundle/packages/yuri/source/`.

A rebuilt binary may have a different SHA-256 even if equivalent. It cannot be inserted into this frozen tested manifest without producing new component manifests, a new bundle manifest and repeating integration/graphical tests. The repository does not claim reproducible builds or provide a general release builder yet.

Expected artifact locations:

- `bundle/packages/native/payload/iwasawa/runtime/bin/krunner`
- `bundle/packages/native/payload/yui/runtime/plugins/plasma/applets/org.kde.plasma.notifications.so`
- `bundle/packages/yuri/payload/runtime/qml/Violet/Yuri/Acrylic/libyuriacrylic.so`

No system packages or dependencies are installed by these notes or by the reconstruction tool.
