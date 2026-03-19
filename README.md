# amuse-w-crypto Zsh Theme

A small zsh theme that combines the `amuse` prompt style with crypto-inspired symbols and colors.

This is a modified version of the [`amuse` theme](https://github.com/ohmyzsh/ohmyzsh/wiki/themes#amuse.) from Oh My Zsh: 

## Files

- `amuse-w-crypto.zsh-theme` - main theme file
- `crypto.zsh` - helper functions or color definitions (installed as library)

## Requirements

- `crypto-price-cli` (https://github.com/the-phoenix/crypto-price-cli)
- API key configured in environment variables for CoinGecko API access

## Installation

1. Run `./install.sh` from this project directory.
2. Set `ZSH_THEME="amuse-w-crypto"` in your `~/.zshrc`.
3. Ensure `crypto-price-cli` is installed and API key is set in env vars.
4. Reload zsh: `source ~/.zshrc`.

## Screenshot

![amuse theme preview](screenshots/amuse-screenshot.png)

> Colors may vary depending on terminal theme; this screenshot uses the [Dracula theme](https://draculatheme.com/gnome-terminal).

## Usage

- Works with Oh My Zsh and other Zsh theme loaders that support `.zsh-theme` files.
- Customize colors and prompt elements by editing the theme file directly.

## Contributing

Pull requests and issues are welcome. Keep it simple, clean, and shell-native.
