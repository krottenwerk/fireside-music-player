# Fireside Music Player

A live "now playing" turntable for OBS, made by **Krottenwerk**.

The record spins, the tonearm moves across the record during each song, the flame on the label dances to the music, and title, artist, time and progress bar update by themselves. The whole playlist loops, no video rendering needed.

## How it works

1. Put your mp3 files into the `music` folder (it stays on your computer, it is not uploaded).
2. Write your songs into `playlist.js`: title, artist, file name.
3. In OBS add a **Browser** source, tick **Local file** and choose `index.html`.

## Add songs automatically (Windows)

1. Drop the mp3 files from Pixabay into `music` (keep the original file name).
2. Double-click `playlist-aktualisieren.bat`.

The script renames every Pixabay file to `Title - Artist.mp3` and rewrites `playlist.js`. Look, credit, the order of your songs and titles you changed by hand stay as they are. New songs are added at the end, deleted files are removed.

Artist names from Pixabay are often written together (`nakaradaalexander`). Fix them once in `namen.txt` (`nakaradaalexander = Nakarada Alexander`), then run the script again.

## Looks

Set `look` in `playlist.js`, or add it to the URL:

| Look | What you get | Size in OBS |
|---|---|---|
| `?look=compact` | small box with a warm glow (default) | 780 × 300 |
| `?look=alpha` | no box, transparent, only turntable and text | 780 × 300 |
| `?look=box` | big box | 1008 × 600 |

Extras: `&shuffle=1` plays in random order, `&vol=0.6` sets the volume (0 to 1).

## Music and licenses

Only use music you are allowed to play on stream, for example from Pixabay or Lofi Girl. Check their current terms and give the credit they ask for (`credit` in `playlist.js`). Music files are never part of this repository.

## Credits

Code and design by Krottenwerk. The Fireside flame is part of the Fireside Tales brand, please don't reuse it in other projects.
