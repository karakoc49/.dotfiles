# .dotfiles
dotfiles for my linux setups

Theme: rose-pine-gtk [GTK2/3]
Icons: rose-pine-icons [GTK2/3]
Font: Iosevka NF Regular 18


## Kurulum (GNU stow)

Her klasör bir stow paketi; içi `$HOME` yapısını izler.

```sh
sudo dnf install stow
cd ~/.dotfiles
stow --no-folding -t ~ zsh bash git sway waybar rofi gtklock alacritty nvim \
    starship mako gtk portal kanshi environment systemd scripts mpv tmux
```

- `--no-folding`: klasörleri değil dosyaları linkler; uygulamaların yazdığı
  çalışma dosyaları depoya karışmaz.
- Yeni makinede mevcut dosyalar varsa önce yedekleyip silin ya da `--adopt`
  kullanıp `git diff` ile kontrol edin.
- Kaldırmak: `stow -D -t ~ <paket>`
- `themes/` ve `wallpapers/` stow edilmez (sway duvar kağıdı doğrudan
  `~/.dotfiles/wallpapers/` yolunu kullanır).
- Depo herkese açık: `.gitconfig`, `claude-usage` ve gizli anahtar içeren
  dosyaları eklemeyin.
