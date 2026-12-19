# Build

With CMake 3.25+, Ninja, and Git installed, build either configuration:

```bash
cmake --workflow --preset release
cmake --workflow --preset debug
```

To build the Release `.deb` for the same architecture as the remote system
(for example, ARM64 on a Raspberry Pi), use the same Debian/Ubuntu release as
the remote so its system-library dependencies match:

```bash
cmake --workflow --preset package
```

The `.deb` is created in `cmake-build-release`. It installs the executable to
`/usr/local/bin` and includes its systemd unit. OpenCV and RealSense must be
installed separately and must provide the same shared-library ABI used during
the build. CPack does not infer dependencies for libraries built outside
Debian package metadata.
Its version is collected during the build from the nearest `v*` Git tag;
untagged checkouts use `0.0.0+<revision-count>.g<commit>`. Dirty builds append
`~dirty`, which sorts before the corresponding clean build. Tag releases like
`v1.2.3`. The executable embeds the same version, shown by
`camera-stream --version`.

# Deploy

Copy the package filename printed by CPack to the remote system, then install
and start the service:

```bash
scp "$(ls -t cmake-build-release/camera-stream_*_arm64.deb | head -n1)" \
  USER@raspberrypi.local:/tmp/camera-stream.deb
ssh USER@raspberrypi.local \
  "sudo apt install /tmp/camera-stream.deb && sudo systemctl daemon-reload && sudo systemctl enable --now camera-stream.service"
```

Use the package filename generated for the target architecture if it differs
from the ARM64 example.

