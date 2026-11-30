{
  lib,
  stdenv,
  python3Packages,
  fetchFromGitHub,
  qt6Packages,
  versionCheckHook,
  nix-update-script,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "axross-markdown";
  version = "0.17.5";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "c0decave";
    repo = "axross-markdown";
    tag = "v${finalAttrs.version}";
    hash = "sha256-X97bhlGXdyYg6vEm7OxCdehQtVGn30QubjM9EYEQbgc=";
  };

  build-system = with python3Packages; [ setuptools ];

  nativeBuildInputs = [ qt6Packages.wrapQtAppsHook ];

  buildInputs = [
    qt6Packages.qtbase
    qt6Packages.qtsvg
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ qt6Packages.qtwayland ];

  dependencies =
    with python3Packages;
    [
      markdown-it-py
      mdit-py-plugins
      pillow
      pygments
      pyqt6
    ]
    ++ finalAttrs.passthru.optional-dependencies.linkify;

  optional-dependencies = {
    # URLs written as plain text become links
    linkify = with python3Packages; [ linkify-it-py ];
  };

  dontWrapQtApps = true;

  preFixup = ''
    makeWrapperArgs+=(
      "''${qtWrapperArgs[@]}"
      # the update check is for the releases on GitHub, Nix updates the package
      --set AXROSS_MARKDOWN_NO_UPDATE_CHECK 1
    )
  '';

  postInstall = ''
    install -Dm644 packaging/axross-markdown.desktop -t $out/share/applications
    for size in 16 32 64 128 256 512; do
      install -Dm644 packaging/icons/axross-logo-$size.png \
        $out/share/icons/hicolor/''${size}x$size/apps/axross-markdown.png
    done
  '';

  pythonImportsCheck = [ "axross_markdown" ];

  # The tests render the windows with Qt and need fonts and a platform
  # plugin that the build sandbox does not provide.
  doCheck = false;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Markdown viewer with an outline, footnotes, highlighted code and local images";
    longDescription = ''
      GitHub-flavoured Markdown shown in a Qt window, never run: embedded
      HTML and scripts are not executed. Also installs axross-mdcat, which
      prints a rendered file in the terminal.
    '';
    homepage = "https://github.com/c0decave/axross-markdown";
    changelog = "https://github.com/c0decave/axross-markdown/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.asl20;
    mainProgram = "axross-markdown";
    maintainers = with lib.maintainers; [ c0decave ];
    platforms = lib.platforms.linux;
  };
})
