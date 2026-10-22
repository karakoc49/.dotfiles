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
    mako gtk portal kanshi environment systemd scripts mpv tmux theme satty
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

## Tema değiştirme

`theme-switch` (veya `Alt+Shift+t`) sway, waybar, rofi, mako, alacritty, tmux,
nvim, starship, gtklock, GTK ve duvar kağıdını tek seferde değiştirir.

- Paletler: `theme/.config/theme/palettes/*.sh`. Yeni tema = yeni palet dosyası.
- Şablonlar: `theme/.config/theme/templates/`. Üretilen dosyalar
  `~/.config/theme/current/` altına yazılır (depoda değil).
