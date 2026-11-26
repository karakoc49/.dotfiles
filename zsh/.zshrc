# ==========================================
# TUŞ BAĞLAMALARI (KEYBINDINGS)
# ==========================================
# Zsh'ın standart tuş haritasını garantile
bindkey -e

# Home Tuşu (Farklı terminal emülatörleri için alternatif kodlar)
bindkey '^[[H' beginning-of-line
bindkey '^[[1~' beginning-of-line
bindkey '^[OH' beginning-of-line

# End Tuşu
bindkey '^[[F' end-of-line
bindkey '^[[4~' end-of-line
bindkey '^[OF' end-of-line

# Delete Tuşu (Büyük ihtimalle bu da bozuktur, hazır el atmışken düzeltelim)
bindkey '^[[3~' delete-char

# Ctrl + Sol/Sağ Ok ile kelime kelime atlama (Vibe coding için şarttır)
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word

# ==========================================
# ÇEVRE DEĞİŞKENLERİ
# ==========================================
typeset -U path PATH   # PATH'te tekrar eden girdileri engelle (iç içe shell'lerde birikmesin)
path=(~/.local/bin ~/.opencode/bin $path ~/.cargo/bin)
export SUDO_EDITOR="nvim"
export EDITOR="nvim"
# gcr SSH agent (systemd user socket: gcr-ssh-agent.socket)
[[ -z $SSH_AUTH_SOCK && -S $XDG_RUNTIME_DIR/gcr/ssh ]] && export SSH_AUTH_SOCK=$XDG_RUNTIME_DIR/gcr/ssh

# ==========================================
# GEÇMİŞ (HISTORY) AYARLARI
# ==========================================
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt appendhistory
setopt sharehistory          # Farklı terminal pencereleri arasında geçmişi anında paylaşır
setopt extended_history      # Komutların zaman damgasını da sakla
setopt hist_ignore_all_dups  # Aynı komutun eski kopyasını sil
setopt hist_ignore_space     # Boşlukla başlayan komutları geçmişe yazma (şifreli komutlar için)
setopt hist_reduce_blanks

# ==========================================
# KISAYOLLAR (ALIASES)
# ==========================================
# ls yerine çok daha hızlı ve ikonlu eza
alias ls='eza -al --sort=modified --reverse --color=always --group-directories-first --icons=always'
alias ll='eza -l --sort=modified --reverse --color=always --icons=always'
alias tree='eza --tree --icons=always'

alias cat='bat --style="plain"'
alias vim='nvim'
alias python='python3'
alias idf=". $HOME/Documents/prog/esp/esp-idf/export.sh"
alias gs="git status"
# ==========================================
# MODERN ARAÇLARIN BAŞLATILMASI
# ==========================================
# Zoxide (Akıllı cd)
eval "$(zoxide init zsh)"

# mise: dizine girince araç sürümünü değiştirir (.nvmrc → node). Ayarlar: ~/.config/mise/config.toml
eval "$(mise activate zsh)"

# Starship Prompt (renkler theme-switch ile değişir)
export STARSHIP_CONFIG=~/.config/theme/current/starship.toml
eval "$(starship init zsh)"

# ==========================================
# ZSH EKLENTİLERİ (FEDORA LINUX YOLLARI)
# ==========================================
# 1. Otomatik Tamamlama (Sen yazarken silik renkte geçmişi önerir, sağ ok ile kabul edersin)
# Tamamlama sistemi eklentilerden önce yüklenmeli (-C: compaudit'i atla, daha hızlı)
autoload -Uz compinit && compinit -C

# fzf: Ctrl+R geçmiş araması, Ctrl+T dosya seçici, Alt+C dizine git
source <(fzf --zsh)

# fzf-tab: Tab menüsü fzf ile (yaz → filtrele, önizlemeli). compinit'ten sonra,
# autosuggestions/syntax-highlighting'den önce yüklenmeli. < > ile grup değiştir.
zstyle ':completion:*' menu no
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*:git-checkout:*' sort false
zstyle ':fzf-tab:*' switch-group '<' '>'
zstyle ':fzf-tab:complete:(cd|z|ls|eza|bat|cat|nvim|vim):*' fzf-preview \
    '[[ -d $realpath ]] && eza -1 --color=always --icons=always $realpath || bat --color=always --style=plain --line-range=:80 $realpath 2>/dev/null'
zstyle ':fzf-tab:complete:git-(checkout|switch|log|diff|show|rebase|merge):*' fzf-preview \
    'git log --oneline --graph --color=always -20 $word 2>/dev/null'
source ~/.local/share/zsh/fzf-tab/fzf-tab.plugin.zsh

source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# 2. Sözdizimi Renklendirme (Komut doğruysa yeşil, yanlışsa kırmızı yanar)
# ÖNEMLİ: syntax-highlighting Zsh'ta her zaman en sona yazılmalıdır!
source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh


# Son bildirimi tam metin olarak terminale basar
last_notification() {
    makoctl history | jq -r '
      .. | objects | select(has("summary") and has("body")) 
      | "[\(.["app-name"].data // "Bildirim")] \(.summary.data)\n\n\(.body.data)\n"
    ' | head -n 15
}
alias notif='last_notification'
