# Ultra Sim World

A 3D open-world life sim for Android, set in a seaside town inspired by Weymouth, with Portland across the causeway. You play Aethel, 21, on the tills at Fresh & Save and living alone in a second-floor flat on a rough street. What you do next is up to you.

**Rated 18+**: strong language, violence, drug references and gambling with in-game money. There are no real-money purchases, no adverts and no network access.

## What's in it

- An open town with traffic, buses, taxis, bikes, changing crowds, weather and a live clock with a calendar
- Skills levelled 1 to 99, covering study, work, fitness, fishing and crime
- Careers, exams, odd jobs, and businesses of many kinds
- Homes to view, rent, buy, furnish and cook in
- A named cast with linked stories, friendships, dating and meet-ups
- Burglary, theft, hold-ups, dealing and fighting, with police who only act on what is seen or reported
- A casino, arcades, trading cards, fishing off the quays and pier, and a seafront to play about on

## Building

Made with Godot 4.6.3 in GDScript. Characters, clothes and the town kit are modelled by the Python scripts in `tools/art`, and all audio is synthesised by `tools/synth.py`. Character anatomy starts from the CC0 MakeHuman / MPFB2 base mesh. The lead character's head and base hair start from the CC0 VRoid Project model `HairSample_Male`; his outfit and hair strands are built in `tools/art/hero`.

    godot --headless --path . --import
    godot --headless --path . --export-release Android build/UltraSimWorld.apk

The release build needs the Android SDK, a JDK, Godot's export templates and a signing key passed in through `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER` and `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD`. Keep using the same key, or phones will refuse to update over an older install.

## Checks

- `tools/lint.sh` parses every script. No output means it passed.
- `tools/test.sh` plays through ten headless suites. Pass suite names to run only some of them.
- `tools/shot.sh` renders a scene to `shots/`.
