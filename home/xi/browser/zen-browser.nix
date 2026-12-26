# --- zen-browser ---
# Declarative Zen config via the zen-browser flake's home-manager module.
#
# Keyboard shortcuts are intentionally left at Zen's defaults. Only the three
# workspaces are declared, labelled "1"/"2"/"3"; spacesForce = true recreates
# them and prunes any stale ones.
{inputs, config, ...}: let
  # Zen switches workspaces by ARRAY INDEX (ZenSpaceManager.shortcutSwitchTo ->
  # _workspaceCache[index]), and the home-manager session writer appends
  # declared spaces in attribute-name (alphabetical) order. So keys are
  # "1"/"2"/"3" to get the 1,2,3 order. The writer appends them in that
  # order and (with spacesForce) prunes any stale ones.
  # Space UUIDs are derived from the attribute names by the module; reference
  # them as spaces."<name>".id rather than hardcoding UUIDs.
  spaces = {
    "1" = {
      name = "1";
      icon = "1";
      position = 1;
    };
    "2" = {
      name = "2";
      icon = "2";
      position = 2;
    };
    "3" = {
      name = "3";
      icon = "3";
      position = 3;
    };
  };
in {
  imports = [inputs.zen-browser.homeModules.beta];

  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;

    profiles.default = {
      path = "r8mq32kc.Default Profile";
      isDefault = true;

      # Open on workspace 1. The module derives space ids from the attribute
      # names, so read the derived id from the evaluated config.
      settings."zen.workspaces.active" = "{${config.programs.zen-browser.profiles.default.spaces."1".id}}";

      spacesForce = true;
      # Pass the ordered attrset straight through (name/icon/position are
      # all valid space options).
      inherit spaces;
    };
  };
}
