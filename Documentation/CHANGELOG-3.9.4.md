# PUPPYOS 3.9.4

- **Media bar showed white instead of clear.** CuteOS turns Windows' transparency effects off, and
  with that off DWM paints acrylic/accent backgrounds as a solid colour (white here). The clear mode
  no longer uses DWM at all: the panel is drawn into a per-pixel-alpha bitmap and shown with
  UpdateLayeredWindow, so only the art, text and buttons are visible (PUPPYOS Media Bar 4.0.2-puppyos.2).
- Fallback (stock Music Lounge) uses its dark tint instead of the "no tint" value that rendered white.
