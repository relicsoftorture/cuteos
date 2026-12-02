# PUPPYOS 3.24.8

- Thread boost: background processes at Above Normal are lowered to Below Normal too while a game
  runs (Chromium apps - Discord, Spotify, browsers - raise some of their own helpers). If an app
  raises a restrained process again, it is lowered again every 2 s; everything goes back to what
  it was when the game closes or you alt-tab to the app. High / Realtime are never touched.
