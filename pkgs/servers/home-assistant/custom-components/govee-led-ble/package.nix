{
  lib,
  aiotools,
  bleak-esphome,
  buildHomeAssistantComponent,
  fetchNpmDeps,
  fetchFromGitHub,
  gitMinimal,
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
  version = "10.0.0-rc.2";

  src = fetchFromGitHub {
    inherit (finalAttrs) owner;
    repo = "ha-govee-led-ble";
    tag = "v${finalAttrs.version}";
    hash = "sha256-58dv+VwgBvMv6VA4xoEcN2bXUXwQEVs2hgJVAhUwaj8=";
  };

  postPatch = ''
    echo ${lib.versions.majorMinor nodejs_26.version} > .node-version
    substituteInPlace Makefile \
      --replace-fail 'SHELL := /usr/bin/env bash' 'SHELL := bash' \
      --replace-fail '[[ "$$actual" == "v$$expected" ]]' '[[ "$$actual" =~ ^v$$expected\.[0-9]+$$ ]]'
    substituteInPlace scripts/generate-frontend.sh \
      --replace-fail '[[ "$actual_node" != "v$expected_node" ]]' '[[ ! "$actual_node" =~ ^v$expected_node\.[0-9]+$ ]]'
      substituteInPlace scripts/generate-kaitai.sh \
        --replace-fail "uv run --no-sync " ""
  '';

  npmRoot = "frontend";
  npmDeps = fetchNpmDeps {
    inherit (finalAttrs) src;
    sourceRoot = "${finalAttrs.src.name}/frontend";
    hash = "sha256-fxwdNkhgISykbyAiVQL1IS4ajLskdn609TIJJbOIcaQ=";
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
    # require git
    "tests/tools/test_scene_catalogue.py::test_script_asks_once_per_committed_catalogue_and_reports_change"
    "tests/tools/test_scene_catalogue.py::test_script_fails_every_other_sku_still_runs_and_nothing_is_proposed"
    "tests/tools/test_scene_catalogue.py::test_script_refuses_when_nothing_is_committed"
    # test is fragile
    "tests/models/test_h6006.py::test_scene_upload_verdict_controls_activation[False]"
  ];

  meta = {
    changelog = "https://github.com/teh-hippo/ha-govee-led-ble/releases/tag/${finalAttrs.src.tag}";
    description = "Govee LED Bluetooth integration for Home Assistant";
    homepage = "https://github.com/teh-hippo/ha-govee-led-ble";
    maintainers = with lib.maintainers; [ SuperSandro2000 ];
    license = lib.licenses.mit;
  };
})
