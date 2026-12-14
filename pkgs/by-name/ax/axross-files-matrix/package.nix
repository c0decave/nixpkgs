{
  lib,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  makeBinaryWrapper,
  libglvnd,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxkbcommon,
  vulkan-loader,
  wayland,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "axross-files-matrix";
  version = "0.2.2";

  src = fetchFromGitHub {
    owner = "c0decave";
    repo = "axross-files-matrix";
    tag = "v${finalAttrs.version}";
    hash = "sha256-bpete21UxukWs7JHgckaIIB3jk9UzFte3G9cjeq8Vx0=";
  };

  cargoHash = "sha256-ImMRgtWoT8nuTpV1+Fe/xCAZnNpy0cTHw7Cbf5yzRtw=";

  nativeBuildInputs = [
    installShellFiles
    makeBinaryWrapper
  ];

  # The distribution build of upstream's PACKAGING.md: no update check (Nix
  # updates the package) and the system's certificate store.
  buildNoDefaultFeatures = true;
  buildFeatures = [ "system-certs" ];

  # The tests that need no GPU or window system (PACKAGING.md); the rendering
  # and flash-guard suites need a Vulkan driver the build sandbox does not have.
  cargoTestFlags = [
    "--lib"
    "--bins"
    "--test=viewer"
    "--test=viewer_hostile"
    "--test=viewer_child"
    "--test=cache"
    "--test=packaging"
  ];

  # These need a desktop or file ownership the build sandbox does not give
  checkFlags = [
    "--skip=app::headset::tests::a_headset_opens_on_the_pc_as_the_window_does"
    "--skip=open::tests::programs_scripts_and_untrusted_media_need_a_question"
    "--skip=walk::tests::the_walk_keeps_each_entry_s_permissions"
  ];

  postInstall = ''
    install -Dm644 packaging/axross-files-matrix.desktop $out/share/applications/io.github.c0decave.axross-files-matrix.desktop
    install -Dm644 packaging/axross-files-matrix.svg -t $out/share/icons/hicolor/scalable/apps
    install -Dm644 packaging/linux/io.github.c0decave.axross-files-matrix.metainfo.xml -t $out/share/metainfo
    installManPage packaging/linux/axross-files-matrix.1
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
        vulkan-loader
        wayland
      ]
    } $out/bin/axross-files-matrix
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Data on your mountpoints as a 3D city you fly through, Matrix style";
    homepage = "https://github.com/c0decave/axross-files-matrix";
    changelog = "https://github.com/c0decave/axross-files-matrix/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.asl20;
    mainProgram = "axross-files-matrix";
    maintainers = with lib.maintainers; [ c0decave ];
    platforms = lib.platforms.linux;
  };
})
