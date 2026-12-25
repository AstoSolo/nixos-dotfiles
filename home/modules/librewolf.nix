{pkgs, ...}:

let
  pywalfox = pkgs.pywalfox-native.overrideAttrs {
    dontCheckPythonMetadata = true;
  };
in
{
  home.packages = [ pywalfox ];

  programs.librewolf = {
    enable = true;

    nativeMessagingHosts = [
      (pkgs.writeTextDir "lib/mozilla/native-messaging-hosts/pywalfox.json"
        (builtins.toJSON {
          name = "pywalfox";
          description = "Pywalfox native host";
          path = "${pkgs.writeShellScript "pywalfox-host" ''
            exec ${pywalfox}/bin/pywalfox start
          ''}";
          type = "stdio";
          allowed_extensions = [ "pywalfox@frewacom.org" ];
        }))
    ];

    settings = {
      "webgl.disabled" = false;
      "browser.translations.enable" = false;
    };

    policies = {
      Cookies.Allow = [
        "https://google.com"        
        "https://youtube.com"
        "https://reddit.com"
        "https://bandcamp.com"

        "https://github.com"
        "https://claude.com"

      ];
      PasswordManagerEnabled = false;

    ExtensionSettings =
      let
        ext = slug: {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
          installation_mode = "normal_installed";
        };
      in {
        "pywalfox@frewacom.org" = ext "pywalfox";
        "addon@darkreader.org" = ext "darkreader";
        "sponsorBlocker@ajay.app" = ext "sponsorblock";
        "{3c078156-979c-498b-8990-85f7987dd929}" = ext "sidebery";
        "{036a55b4-5e72-4d05-a06c-cba2dfcc134a}" = ext "traduzir-paginas-web"; # Translate Web Pages
        "{446900e4-71c2-419f-a6a7-df9c091e268b}" = ext "bitwarden-password-manager";
      };
    };
  };
}
