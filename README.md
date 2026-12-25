# Ultra Sim World

A 3D open-world life sim for Android, set in Wexmouth, a faded seaside town on the south coast of England. You start on the tills at Costless, living alone in Flat 2B on a dodgy street. What you do next is up to you.

**Rated 18+**: strong language, violence, drug references and gambling with in-game money. There are no real-money purchases, no adverts and no network access.

## What's in it

- An open town with traffic, pedestrians, weather and a live clock with a calendar
- 19 skills, levelled 1 to 99, covering study, work, fitness and crime
- Careers, GCSE to degree study, and tech freelancing
- Every house in town can be bought, rented out or lived in and decorated
- Eight businesses, from a burger van to a hotel
- A casino with slots, roulette and blackjack
- Pickpocketing, burglary, hold-ups, dealing, brawling and weapons, with police, court and prison on the other side
- A character creator with face, body, hair and clothes

## Building

Made with Godot 4.6.3 in GDScript. Characters, clothes and the town kit are modelled by the Python scripts in `tools/art`, and all audio is synthesised by `tools/synth.py`. Character anatomy starts from the CC0 MakeHuman / MPFB2 base mesh. The lead character's head and base hair start from the CC0 VRoid Project model `HairSample_Male`; his outfit and hair strands are built in `tools/art/hero`.

    godot --headless --path . --import
    godot --headless --path . --export-release Android build/UltraSimWorld.apk

The release build needs the Android SDK, a JDK, Godot's export templates and a signing key passed in through `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER` and `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD`. Keep using the same key, or phones will refuse to update over an older install.

## Checks

- `tools/lint.sh` parses every script. No output means it passed.
- `tools/test.sh` plays through ten headless suites. Pass suite names to run only some of them.
- `tools/shot.sh` renders a scene to `shots/`.
