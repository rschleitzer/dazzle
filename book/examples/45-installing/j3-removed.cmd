rm -r fetched; sh at-home.sh --prefix second --uninstall; ls home/.cache; [ -d second ] || echo "second is gone"; rm -r home
