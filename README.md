前置準備

```sh
# 安裝 zsh
sudo apt install zsh
sudo chsh -s $(which zsh) $(whoami)

# 安裝 neovim （0.12 以上版本）
sudo apt install neovim
# 可移除原系統中的 vim
# sudo apt remove vim

# 安裝 cargo
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
```

安裝本專案管理之設定檔

```sh
git clone git@github.com:MROS/dotfiles.git .dotfiles
cd .dotfiles
./install
```

後續佈置

## vim
- 進到 vim 中執行 `:PlugInstall`
    - 若要啓用 coc.vim ，需安裝 node.js
## neovim
- neovim 首次啟動會自動安裝外掛，language server 需另外安裝
