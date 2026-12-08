{
  lib,
  babel,
  buildHomeAssistantComponent,
  defusedxml,
  epaper-dithering,
  fetchFromGitHub,
  fetchpatch,
  fetchPnpmDeps,
  home-assistant,
  nodejs,
  pnpmConfigHook,
  pnpm_10,
  pytest-homeassistant,
  pytestCheckHook,
  resvg-py,
}:

buildHomeAssistantComponent (finalAttrs: {
  owner = "cryptomilk";
  domain = "eink_dashboard";
  version = "0.10.0";

  src = fetchFromGitHub {
    owner = "cryptomilk";
    repo = "hass-eink-dashboard";
    tag = "v${finalAttrs.version}";
    hash = "sha256-A9lGBQ45SO7Ib1GYbElgc5SP0yIZAcAqLPgFbG1Iiao=";
  };

  # Home Assistant 2026.12 compatibility: https://github.com/cryptomilk/hass-eink-dashboard/pull/178
  patches = [
    (fetchpatch {
      url = "https://github.com/cryptomilk/hass-eink-dashboard/commit/f4ce1e8e3a1df46657b277b20e2f8c370d43a9b1.patch";
      excludes = [ "uv.lock" ];
      hash = "sha256-i/5ha3Ka1h9ZA2dV6nlvVXmJguZ2q6G0beeMmK2Z9/w=";
    })
    (fetchpatch {
      url = "https://github.com/cryptomilk/hass-eink-dashboard/commit/a25572899289ebf90390b8a3900a0e4ce4b7e423.patch";
      hash = "sha256-YLUX+bCK2r0WftdViGssDC77mZQ7Te6JtTY+ZfFTJqU=";
    })
  ];

  pnpmRoot = "custom_components/eink_dashboard/frontend";

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      ;
    sourceRoot = "${finalAttrs.src.name}/${finalAttrs.pnpmRoot}";
    pnpm = pnpm_10;
    fetcherVersion = 4;
    hash = "sha256-lFXzitYX/gqP1lTh5/t6YTHkjM/ZoeqBC2Hsnh36ixI=";
  };

  nativeBuildInputs = [
    nodejs
    pnpmConfigHook
    pnpm_10
  ];

  preBuild = ''
    cd custom_components/eink_dashboard/frontend
    pnpm run build
    cd -
  '';

  dependencies = [
    babel
    defusedxml
    epaper-dithering
    resvg-py
  ];

  nativeCheckInputs = [
    home-assistant
    pytest-homeassistant
    pytestCheckHook
  ];

  # required for all tests to succeed
  preCheck = ''
    cd custom_components/eink_dashboard/frontend
    pnpm install --offline --frozen-lockfile
    cd -
  '';

  preInstall = ''
    rm -r custom_components/eink_dashboard/frontend/node_modules
  '';

  meta = {
    description = "Home Assistant custom component that renders e-ink dashboard images from entity state";
    homepage = "https://github.com/cryptomilk/hass-eink-dashboard";
    changelog = "https://github.com/cryptomilk/hass-eink-dashboard/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ SuperSandro2000 ];
  };
})
