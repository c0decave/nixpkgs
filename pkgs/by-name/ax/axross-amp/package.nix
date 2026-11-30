{
  lib,
  rustPlatform,
  fetchFromGitHub,
  cmake,
  makeBinaryWrapper,
  pkg-config,
  alsa-lib,
  libglvnd,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrandr,
  vulkan-loader,
  wayland,
  pulseaudio,
  xrandr,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "axross-amp";
  version = "0.17.1";

  src = fetchFromGitHub {
    owner = "c0decave";
    repo = "axross-amp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-gQgQD9IDkuYbbpvGNDE3uXjhb0ocLu2YMGna9f9BVrU=";
  };

  cargoHash = "sha256-r61fSPlY5MddcgN6coJuUbZWCU65wpc8S3zP/g4oLZM=";

  nativeBuildInputs = [
    # libopus is built from its sources by opusic-sys
    cmake
    makeBinaryWrapper
    pkg-config
  ];

  # cmake is only needed by a build script, there is no top-level CMakeLists.txt
  dontUseCmakeConfigure = true;

  buildInputs = [ alsa-lib ];

  # The test suite renders every window with wgpu and needs a GPU (or a
  # software Vulkan driver) and a window system, which the build sandbox
  # does not have.
  doCheck = false;

  postInstall = ''
    install -Dm644 packaging/axross-amp.desktop -t $out/share/applications
    install -Dm644 packaging/axross-amp.svg -t $out/share/icons/hicolor/scalable/apps
  '';

  # winit and wgpu load the window system and graphics libraries at run time
  postFixup = ''
    patchelf --add-rpath ${
      lib.makeLibraryPath [
        libglvnd
        libx11
        libxcb
        libxcursor
        libxi
        libxkbcommon
        libxrandr
        vulkan-loader
        wayland
      ]
    } $out/bin/axross-amp

    # the update check is for the releases on GitHub, Nix updates the package;
    # pactl is used by the Mixer tab, xrandr to list the monitors on X11
    wrapProgram $out/bin/axross-amp \
      --set AXROSS_AMP_NO_UPDATE_CHECK 1 \
      --suffix PATH : ${
        lib.makeBinPath [
          pulseaudio
          xrandr
        ]
      }
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Music player with gapless playback, a ten-band equalizer, visualizations and internet radio";
    homepage = "https://github.com/c0decave/axross-amp";
    changelog = "https://github.com/c0decave/axross-amp/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.asl20;
    mainProgram = "axross-amp";
    maintainers = with lib.maintainers; [ c0decave ];
    platforms = lib.platforms.linux;
  };
})
