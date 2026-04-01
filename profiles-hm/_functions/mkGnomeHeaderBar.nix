# App title bars: buttons on the right, with a coloured close button
{ closeColour }:
let
  # Bigger window buttons for GTK4 / libadwaita apps
  gtk4Css = ''
    windowcontrols button {
      min-width: 32px;
      min-height: 32px;
      padding: 0 3px;
    }

    /* Minimise and maximise: plain grey circle, like stock GNOME */
    windowcontrols button > image {
      padding: 5px;
      border-radius: 9999px;
      background-color: alpha(currentColor, 0.10);
    }
    windowcontrols button:hover > image  { background-color: alpha(currentColor, 0.18); }
    windowcontrols button:active > image { background-color: alpha(currentColor, 0.28); }

    /* Close: orange */
    windowcontrols button.close > image {
      background-color: ${closeColour};
      color: rgba(0, 0, 0, 0.8);
    }
    windowcontrols button.close:hover > image  { filter: brightness(1.12); }
    windowcontrols button.close:active > image { filter: brightness(0.9); }

    /* Close goes grey when the window is not focused */
    windowcontrols button.close:backdrop > image {
      background-color: alpha(currentColor, 0.10);
      color: inherit;
    }
  '';

  # Same look for older GTK3 apps
  gtk3Css = ''
    headerbar button.titlebutton,
    .titlebar button.titlebutton {
      min-width: 22px;
      min-height: 22px;
      padding: 4px;
      margin: 0 3px;
      border-radius: 50%;
      background-image: none;
      box-shadow: none;
      background-color: alpha(currentColor, 0.10);
    }
    headerbar button.titlebutton:hover,
    .titlebar button.titlebutton:hover {
      background-color: alpha(currentColor, 0.18);
    }

    headerbar button.titlebutton.close,
    .titlebar button.titlebutton.close {
      background-color: ${closeColour};
      color: rgba(0, 0, 0, 0.8);
    }

    headerbar button.titlebutton.close:backdrop,
    .titlebar button.titlebutton.close:backdrop {
      background-color: alpha(currentColor, 0.10);
      color: inherit;
    }
  '';
in
{
  dconf.settings."org/gnome/desktop/wm/preferences".button-layout = "appmenu:minimize,maximize,close";

  xdg.configFile."gtk-4.0/gtk.css".text = gtk4Css;
  xdg.configFile."gtk-3.0/gtk.css".text = gtk3Css;
}
