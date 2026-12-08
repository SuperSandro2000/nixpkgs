{
  lib,
  aiotools,
  bleak-esphome,
  buildHomeAssistantComponent,
  fetchNpmDeps,
  fetchFromGitHub,
  homeassistant,
  kaitai-struct-compiler,
  kaitaistruct,
  npmHooks,
  nodejs_26,
  pytest-homeassistant,
  pytest-freezer,
  pytest-xdist,
  pytestCheckHook,
}:

buildHomeAssistantComponent (finalAttrs: {
  owner = "teh-hippo";
  domain = "ha_govee_led_ble";
  version = "8.0.0-rc.77";

  src = fetchFromGitHub {
    inherit (finalAttrs) owner;
    repo = "ha-govee-led-ble";
    tag = "v${finalAttrs.version}";
    hash = "sha256-G6M+uMLBaAd2wHFO5ZHIUSb6KmKdOhZl05r4kj+YVyg=";
  };

  postPatch = ''
    echo ${lib.versions.majorMinor nodejs_26.version} > .node-version
    substituteInPlace Makefile \
      --replace-fail 'SHELL := /usr/bin/env bash' 'SHELL := bash' \
      --replace-fail '[[ "$$actual" == "v$$expected" ]]' '[[ "$$actual" =~ ^v$$expected\.[0-9]+$$ ]]'
    substituteInPlace scripts/generate-frontend.sh \
      --replace-fail '[[ "$actual_node" != "v$expected_node" ]]' '[[ ! "$actual_node" =~ ^v$expected_node\.[0-9]+$ ]]'
    substituteInPlace tests/test_build.py \
      --replace-fail "/usr/bin/make" "make"
    # Home Assistant 2026.12 deprecates treating DeviceInfo as a dictionary.
    substituteInPlace tests/test_coordinator.py \
      --replace-fail '.device_info' '.device_info.as_dict()'
  '';

  npmRoot = "frontend";
  npmDeps = fetchNpmDeps {
    inherit (finalAttrs) src;
    sourceRoot = "${finalAttrs.src.name}/frontend";
    hash = "sha256-ezcAvlkdoXNVnuuySTM1rnzI12xBtas8k4k2+/UiQds=";
  };

  nativeBuildInputs = [
    kaitai-struct-compiler
    nodejs_26
    npmHooks.npmConfigHook
  ];

  dependencies = [
    kaitaistruct
  ];

  nativeCheckInputs = [
    aiotools
    bleak-esphome
    homeassistant
    pytest-freezer
    pytest-homeassistant
    pytest-xdist
    pytestCheckHook
  ]
  ++ pytest-homeassistant.optional-dependencies.bluetooth;

  disabledTestPaths = [
    # we have no git repo
    "tests/test_build.py"
    "tests/test_release_workflows.py"
    "tests/test_repository_boundaries.py"
  ];

  meta = {
    changelog = "https://github.com/teh-hippo/ha-govee-led-ble/releases/tag/${finalAttrs.src.tag}";
    description = "Govee LED Bluetooth integration for Home Assistant";
    homepage = "https://github.com/teh-hippo/ha-govee-led-ble";
    maintainers = with lib.maintainers; [ SuperSandro2000 ];
    license = lib.licenses.mit;
  };
})
