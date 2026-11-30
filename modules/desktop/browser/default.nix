{
  flake.modules.homeManager.browser = {pkgs, ...}: {
    programs.qutebrowser = {
      enable = true;
      settings = {
        url = {
          start_pages = ["https://startpage.com"];
          default_page = "https://startpage.com";
        };
        auto_save.session = true;
        colors.webpage.preferred_color_scheme = "dark";
        content = {
          pdfjs = true;
          blocking.method = "both";
          autoplay = false;
        };
      };
      searchEngines = {
        DEFAULT = "https://startpage.com/search?q={}";
      };
    };

    programs.librewolf = {
      enable = true;
      profiles.default = {
        extensions.packages = with pkgs.firefox-addons; [
          bitwarden
          canvasblocker
          darkreader
          sponsorblock
          ublock-origin-upstream
          # ubolite
          zotero-connector
        ];
        settings = {
          "app.update.auto" = false;
          "webgl.disabled" = false;
          "librewolf.webgl.prompt" = false;
          "privacy.clearOnShutdown.history" = false;
          "privacy.clearOnShutdown.cookies" = false;

          "middlemouse.paste" = false;
          "general.autoScroll" = true;

          "browser.aboutConfig.showWarning" = false;
          "browser.compactmode.show" = true;
          "browser.uidensity" = 1;
          "browser.urlbar.trimURLs" = false;
          "browser.nova.enabled" = false;
          "browser.translations.enable" = false;

          "devtools.toolbox.host" = "window";
          "extensions.autoDisableScopes" = 0; # auto-enable
          "extensions.pocket.enabled" = false;
          "extensions.update.enabled" = false;
          "layout.spellcheckDefault" = 0;
          "media.videocontrols.picture-in-picture.enabled" = true;

          "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
          "xpinstall.signatures.required" = false;

          # telemetry
          "browser.newtabpage.activity-stream.feeds.telemetry" = false;
          "browser.newtabpage.activity-stream.telemetry" = false;
          "browser.ping-centre.telemetry" = false;
          "toolkit.telemetry.archive.enabled" = false;
          "toolkit.telemetry.bhrPing.enabled" = false;
          "toolkit.telemetry.enabled" = false;
          "toolkit.telemetry.firstShutdownPing.enabled" = false;
          "toolkit.telemetry.hybridContent.enabled" = false;
          "toolkit.telemetry.newProfilePing.enabled" = false;
          "toolkit.telemetry.reportingpolicy.firstRun" = false;
          "toolkit.telemetry.shutdownPingSender.enabled" = false;
          "toolkit.telemetry.unified" = false;
          "toolkit.telemetry.updatePing.enabled" = false;
        };
        # https://github.com/MrOtherGuy/firefox-csshacks/blob/master/chrome/overlay_fullscreen_toolbars.css
        userChrome =
          /*
          css
          */
          ''
            @media -moz-pref("browser.fullscreen.autohide") {
              :root{
                --uc-fullscreen-overlay-duration: 82ms;
                --uc-fullscreen-overlay-delay: 0ms;
              }
              :root[sizemode="fullscreen"]{
                &[sessionrestored]{
                  #searchbar-new,
                  #urlbar[popover]{
                    pointer-events: none;
                    opacity: 0;
                    transition: transform var(--uc-fullscreen-overlay-duration) ease-in-out var(--uc-fullscreen-overlay-delay), opacity 0ms calc(var(--uc-fullscreen-overlay-delay) + 82ms);
                    transform: translateY(calc(0px - var(--tab-min-height) - (var(--tab-block-margin) * 2) - var(--urlbar-container-height)));
                  }
                }
                #navigator-toolbox{
                  position: fixed !important;
                  width: 100vw;
                  z-index: 10 !important;
                  transition: transform var(--uc-fullscreen-overlay-duration) ease-in-out var(--uc-fullscreen-overlay-delay) !important;
                  margin-top: 0 !important;
                  transform: translateY(-100%);
                  background: inherit;
                }
                #navigator-toolbox:is(:hover,:focus-within,[style=""]),
                #mainPopupSet:has(> [panelopen]:not(#ask-chat-shortcuts,#selection-shortcut-action-panel,#chat-shortcuts-options-panel,#tab-preview-panel)) ~ #navigator-toolbox{
                  transition-delay: 0ms !important;
                  transform: translateY(0);
                }
                #mainPopupSet:has(> [panelopen]:not(#ask-chat-shortcuts,#selection-shortcut-action-panel,#chat-shortcuts-options-panel,#tab-preview-panel)) ~ toolbox :is(#searchbar-new,#urlbar[popover]),
                #navigator-toolbox:is(:hover,:focus-within,[style=""]) :is(#searchbar-new,#urlbar[popover]),
                #search-container > #searchbar-new:is([focused],[open]),
                #urlbar-container > #urlbar[popover]:is([focused],[open]){
                  pointer-events: auto;
                  opacity: 1;
                  transition-delay: 0ms;
                  transform: translateY(0);
                }
              }
            }
          '';
      };
    };
  };
}
