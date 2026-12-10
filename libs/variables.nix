rec {
  user = "nox";
  home = "/home/${user}";
  domain = "adhk.dev";
  stateVersion = "26.11";

  paths = {
    dotFiles = "${home}/Documents/projects/oikos";
    homeFiles = "${paths.dotFiles}/files";
    scripts = "${paths.homeFiles}/scripts";
    notes = "${home}/Documents/notes";
    wallpapers = "${home}/Pictures/wallpapers";
  };
}
