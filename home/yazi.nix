{ ... }:
{
  programs.yazi = {
    enable = true;
    shellWrapperName = "y";
    settings = {
      mgr = {
        show_hidden = true;
        ratio = [2 3 3];
        sort_dir_first = true;
        sort_by = "mtime";
        sort_reverse = true;
        linemode = "mtime";
      };
    };
  };
}
