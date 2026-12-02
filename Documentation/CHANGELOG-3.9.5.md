# PUPPYOS 3.9.5

- **Media bar was still the white stock Music Lounge.** Windhawk 2.0 compiles a local mod only with
  its optional development tools, which the standard install leaves out, so the clear PUPPYOS Media
  Bar never compiled and the fallback ran every time. The development tools are now added
  automatically (same as Windhawk's own "Install development tools" button), then the clear bar is
  compiled.
- **USB controller no longer pinned to CPU 7** (it caused 4 kHz mouse dropouts; confirmed by the
  unpin test). It is left to Windows (machine default). -PinUsb brings the pin back. NIC stays on CPU 6.
