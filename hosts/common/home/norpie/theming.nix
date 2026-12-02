{...}: {
  # Dark for GTK apps: GTK 3 (and WebKitGTK pages through it, like the Claude usage window) reads the
  # settings.ini preference; libadwaita and the settings portal read the colour scheme.
  gtk = {
    enable = true;
    gtk3.extraConfig.gtk-application-prefer-dark-theme = 1;
  };
  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
}
