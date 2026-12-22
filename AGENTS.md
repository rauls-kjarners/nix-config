# AGENTS.md

- Put config files in `../dotfiles` and link them here with `mkConfigLink`.
- Settings made here reach only this machine, not the machines without Nix that dotfiles serves.
- Verify a change with `just check` and `just build`. After a link change, also run `just check-links`.
