# caffeinate-swiftbar

SwiftBar plugin with an on/off toggle that keeps the Mac awake.

## Install

1. Install [SwiftBar](https://github.com/swiftbar/SwiftBar) (for example `brew install --cask swiftbar`).
2. Copy `caffeinate.1m.sh` into your SwiftBar plugin folder and make it executable:

   ```sh
   cp caffeinate.1m.sh "<your SwiftBar plugin folder>/"
   chmod +x "<your SwiftBar plugin folder>/caffeinate.1m.sh"
   ```

3. Refresh SwiftBar. No other dependencies: it uses the built-in `caffeinate`.

## Usage

The menu bar shows **On** (filled cup) or **Off** (empty cup). Click it and choose
**Turn On** or **Turn Off**.

- **On** runs `caffeinate -dis` in the background: it prevents display sleep and
  idle sleep, and, while on AC power, system sleep.
- **Off** stops that process, so normal sleep settings apply again.

The state is tracked in `~/Library/Caches/caffeinate-swiftbar/caffeinate.pid`, so it
survives plugin refreshes and SwiftBar restarts. If that process has exited, the plugin
shows **Off** and cleans up the pid file on its next refresh (every minute).
