# Omarchy profile

Applied automatically by `bootstrap` when `detect` succeeds.

## Automated

- `home/` is stowed into `$HOME` (hyprland input and bindings).
- `setup.sh`:
  - installs and enables `keyd`, installs `etc/keyd/default.conf` to `/etc/keyd/default.conf`
  - sets superwhisper hold shortcut to `RightSuper`
  - disables Omarchy's default mise tools (once)

`eject` unstows `home/` but does not revert `setup.sh` changes.

### Notes

keyd excludes the ZSA Voyager: keyd turns RightSuper into LeftSuper, which breaks the superwhisper shortcut.

## Machine specific

### MacBook Pro 14,3

#### Input Devices

**Issue**: TouchBar is not functional
**Solution**: Remap capslock to escape

**Issue**: Integrated camera is not functioning
**Solution**: No solution, dependent on touchbar
