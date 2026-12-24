CuteOS / CuteTool 3.48.7

- Add Set all interrupts High to Tune > CPU scheduler, writing DevicePriority=3 only for present, started devices with an existing Interrupt Management key.
- Add Restore priorities, retaining the original value or missing state and verifying readback on apply and restore.
- Keep MSI, CPU masks, device affinity and RSS unchanged; skip unsupported or disconnected devices.
- Widen both action buttons for the embedded scheduler UI.

Restart Windows after applying or restoring. High priority for every device is experimental and may worsen latency; benchmark before keeping it.
