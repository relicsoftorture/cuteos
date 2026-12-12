# CuteOS 3.40.60

- **Sticky Keys / Filter Keys / Toggle Keys popups are really off now.** Windows reads these accessibility flags as text values; CuteOS had written them as numbers, which Windows ignores, so the 5x Shift and 8-second Shift popups could still appear in a game. They are now written the way Windows reads them, on new installs and on update.
- **Discord RPC:** the status type is no longer changed when Timer is Off (3.40.59 switched it to Playing). Discord draws its own timer from the last presence update when no timestamps are sent, so it cannot be hidden from CuteTool; the Timer hint says so.
