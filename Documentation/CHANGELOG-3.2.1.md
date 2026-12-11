# PUPPYOS 3.2.1 - taskbar auto-hide control restored

## Why the Windows key does not reveal the taskbar

An auto-hidden taskbar is revealed by Explorer, and the thing that normally reveals it on a
Windows-key press is **Explorer's own Start menu opening**. With Start and search handed to CuteOS
Tools, Explorer never gets that signal, so the taskbar stays hidden regardless of what the Windows
key is bound to. There is no registry value that reconnects the two - it is a consequence of
splitting the shell between two programs.

So `Fix-Shell.ps1` now turns auto-hide **off** by default: the taskbar is simply always present,
including while the CuteOS search is open. It also drops the reveal animation and the appbar work
around it, which is marginally better for frametimes here.

`-AutoHide Off` (default) / `On` / `Keep`. The current state is logged either way, read from
`StuckRects3\Settings[8]` bit 0. Changing it forces the Explorer restart even on a repeat run.

## What was deliberately not done

A low-level keyboard hook watching for the Windows key and poking the appbar would make the literal
request work. It is not implemented, on purpose: a global hook sits in the input path of every
keystroke on a machine built around an 8000 Hz mouse and minimum input latency, and kernel
anti-cheats take an interest in them. The trade is bad in both directions.

## Also restored

The `StuckRects3` handling was present in `the old taskbar tool.ps1` and was lost when `Fix-Shell.ps1`
replaced it, along with the the old taskbar tool process handling restored in 3.2.0. Both are back.

Not live-tested on Windows.
