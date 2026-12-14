{
  lib,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  makeBinaryWrapper,
  pkg-config,
  alsa-lib,
  sqlite,
  android-tools,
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
  pname = "axross-android-buddy";
  version = "0.4.0";

  src = fetchFromGitHub {
    owner = "c0decave";
    repo = "axross-android-buddy";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hglZPdyALJPkzXfUhSN6wILJO6zMWcctjjDVGEMuwJs=";
  };

  cargoHash = "sha256-zVEQWbBv+pG9NrIB4ZClcqeFwBDZzlYtTgbPbd8vuOw=";

  nativeBuildInputs = [
    installShellFiles
    makeBinaryWrapper
    pkg-config
  ];

  buildInputs = [
    alsa-lib
    sqlite
  ];

  # The distribution build of upstream's PACKAGING.md: no self-update (Nix
  # updates the package); the companion download stays, on an explicit click.
  buildNoDefaultFeatures = true;
  buildFeatures = [ "net" ];

  # The unit tests; the integration tests expect a checkout and an unpinned
  # companion release, which the Nix build does not have
  cargoTestFlags = [
    "--lib"
    "--bins"
  ];

  # These look at the install location or the release deny list, which the
  # build sandbox does not match
  checkFlags = [
    "--skip=companion_update::tests::a_denied_phone_apk_gets_no_jar"
    "--skip=companion_update::tests::a_denied_releases_jar_is_not_trusted"
    "--skip=update::tests::a_cargo_install_is_updated_with_cargo"
  ];

  postInstall = ''
    install -Dm644 packaging/axross-android-buddy.desktop -t $out/share/applications
    install -Dm644 packaging/axross-android-buddy.png -t $out/share/icons/hicolor/256x256/apps
    install -Dm644 packaging/linux/io.github.c0decave.axross-android-buddy.metainfo.xml -t $out/share/metainfo
    installManPage packaging/linux/axross-android-buddy.1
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
    } $out/bin/axross-android-buddy

    # adb talks to the phone, fastboot is used by the Boot and root tab
    wrapProgram $out/bin/axross-android-buddy \
      --suffix PATH : ${lib.makeBinPath [ android-tools ]}
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Control of Android phones from the desktop: files, apps, logcat, shell and device info";
    homepage = "https://github.com/c0decave/axross-android-buddy";
    changelog = "https://github.com/c0decave/axross-android-buddy/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.asl20;
    mainProgram = "axross-android-buddy";
    maintainers = with lib.maintainers; [ c0decave ];
    platforms = lib.platforms.linux;
  };
})
