{
  lib,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  makeBinaryWrapper,
  pkg-config,
  alsa-lib,
  libopus,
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
  version = "0.17.5";

  src = fetchFromGitHub {
    owner = "c0decave";
    repo = "axross-amp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8XQBcz2i+EkZdl48IbtL/Ppjk+6WjwI816+9oitz6iU=";
  };

  cargoHash = "sha256-cEDszLdGyFXRoMxqWu7rD9JerNIkZHLr08znmzeU2mk=";

  nativeBuildInputs = [
    installShellFiles
    makeBinaryWrapper
    pkg-config
  ];

  buildInputs = [
    alsa-lib
    libopus
  ];

  # The distribution build of upstream's PACKAGING.md: no update check (Nix
  # updates the package), the system's libopus and certificate store.
  buildNoDefaultFeatures = true;
  buildFeatures = [ "system-certs" ];

  # The tests that need no GPU, window system or D-Bus fakes (PACKAGING.md);
  # the rendering tests need a Vulkan driver the build sandbox does not have.
  cargoTestFlags = [
    "--lib"
    "--bins"
    "--test=packaging"
    "--test=playlist"
    "--test=settings"
    "--test=engine"
    "--test=audio"
  ];

  postInstall = ''
    install -Dm644 packaging/axross-amp.desktop $out/share/applications/io.github.c0decave.axross-amp.desktop
    install -Dm644 packaging/axross-amp.svg -t $out/share/icons/hicolor/scalable/apps
    install -Dm644 packaging/linux/io.github.c0decave.axross-amp.metainfo.xml -t $out/share/metainfo
    installManPage packaging/linux/axross-amp.1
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

    # pactl is used by the Mixer tab, xrandr to list the monitors on X11
    wrapProgram $out/bin/axross-amp \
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
