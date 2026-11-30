# The desk's posters and can for 1.0 (Nov 29 2026)

Three changes to the main menu desk (`42/media/textures/ZeD/mainmenu/desk.png` and `desk_lampdim.png`, the same
files as `ZeDUI/art/main_menu/v8/`), all the director's calls:

- **The Project Zomboid poster.** The original night-house poster is replaced by the game's own poster. The director
  pixelized it himself (`hermit_pixel.png`, 69 x 104 blocks of about 14 px). Each block is one desk pixel, the last 4
  rows of street are trimmed so it stands 100 tall, and it's graded into the room: a calmer sky, the navy cast, the old
  poster's brightness, warm light from the right. The wall behind the old poster is the wall's own pixels, carried
  through column by column from just above and just below. The Indie Stone's Modding Policy allows editing the game's
  own art; the mod must not look "Official".
- **The soda can.** The dark lower wrap's top edge curves round the can like the lid's ellipse: row 234 at the
  sides, 3 rows lower at the middle.
- **The Hevey Dewis poster.** Restyled after a 1983 album cover, used as a style guide only. It shows a cinder-block
  wall, an invented man in a light blue shirt (drawn by hand, no photo traced), and HEVEY DEWIS in slanted capitals
  over a dashed triangle, with AND THE REPORTERS in a white box. `hevey.py` draws `hevey_full.png`. No real cover,
  photo or band logo is used.

`apply_desk.py <in desk.png> <out.png> [lit desk.png]` makes all three changes to a desk picture. The dim picture
darkens the posters by the ratio the old posters had between the two pictures.

## The face (Nov 30 2026)

The director picked an in-game headshot over the hand-drawn face. QA dressed an invented character (light blue shirt,
feathered hair, facing the camera) and took a headshot against a plain gray backdrop. `hevey_photo.py hevey_headshot.png
hevey_full.png` cuts the figure from the backdrop, box-filters it to the poster's pixels, keeps 14 colors and draws the
same wall, name, triangle and box as `hevey.py`. Its output is now `hevey_full.png`, and `apply_desk.py` puts it on
both desk pictures as before. `hevey.py` alone still draws the hand-drawn version.
