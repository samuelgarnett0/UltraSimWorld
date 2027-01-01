"""Turns the CC0 recordings listed in assets/games/CREDITS.txt into the game's sounds: trimmed, mono, all at a steady loudness, several takes of
each so it never plays the very same one twice. Usage: python3 tools/real_audio.py <folder of unpacked packs> <out folder> [name ...]"""
import sys, os, glob, numpy as np, soundfile as sf
from scipy.signal import butter, sosfilt, resample_poly
SRC, OUT, ONLY = sys.argv[1], sys.argv[2], sys.argv[3:]; SR = 44100; os.makedirs(OUT, exist_ok=True)
r = lambda s, a, b, w=1: [s % ('%0*d' % (w, i)) for i in range(a, b + 1)]
# name: [the takes, loudness (over its loudest tenth of a second), longest it may last, pitch, low cut, high cut]
A = dict(
    # cards, chips, dice, wheel
    card=[r('card-slide-%s', 1, 8), .11, .4], cardput=[r('card-place-%s', 1, 4), .11, .4], cardflip=[r('card-shove-%s', 1, 4), .11, .5], shuffle=[['card-shuffle'], .11, 2.0], fan=[r('card-fan-%s', 1, 2), .10, .8],
    chip=[r('chip-lay-%s', 1, 3), .11, .4], chips=[r('chips-stack-%s', 1, 6), .12, .6], rake=[r('chips-handle-%s', 1, 6), .12, 1.0], chipdrop=[r('chips-collide-%s', 1, 4), .12, .6],
    diceshake=[r('dice-shake-%s', 1, 3), .11, .9], dice=[r('dice-throw-%s', 1, 3), .13, 1.0], die=[r('die-throw-%s', 1, 4), .12, .6], pack=[r('cards-pack-open-%s', 1, 2), .11, 1.0],
    # money
    coin=[['Money_05', 'Money_06', 'Money_12', 'Money_13', 'Money_15', 'Money_17'], .11, .6], coins=[['Money_16', 'Money_10', 'Money_28'], .12, 1.0], notes=[['Money_33', 'Money_34', 'Money_11', 'Money_23'], .10, .6],
    # feet
    step=[['Fantozzi-Stone' + k for k in ('L1', 'R1', 'L2', 'R2', 'L3', 'R3')], .045, .3], stepsand=[['Fantozzi-Sand' + k for k in ('L1', 'R1', 'L2', 'R2', 'L3', 'R3')], .045, .35], stepgrass=[['Fantozzi-Sand' + k for k in ('L2', 'R2', 'L3', 'R3')], .032, .3, .8, None, 2600],
    stepwood=[r('sfx100v2_footstep_wood_%s', 1, 4, 2), .08, .35], stepwet=[r('sfx100v2_footstep_wet_%s', 1, 3, 2), .08, .4], stepin=[['step_lth1', 'step_lth2', 'step_lth33', 'step_lth4'], .038, .25], stepsoft=[r('step_cloth%s', 1, 4), .05, .25], stepmetal=[['step_metal (2)', 'step_metal (3)', 'step_metal (4)', 'step_metal'], .045, .3], stepsnow=[r('Corsica_S-Walking_on_snow_covered_gravel_%s', 1, 6, 2), .04, .45],
    # doors, locks, drawers
    door=[['door_close_01', 'door_close_02', 'door_close_03', 'door_close_04'], .12, .9], dooropen=[['door_open', 'DoorOpen', 'sfx100v2_door_01'], .10, 1.1], lock=[['DoorLock'], .12, .8], unlock=[['UnlockDoor', 'key_open_01', 'key_open_02'], .12, .9], jiggle=[['LockedDoorHandleJiggle'], .13, 1.0], pickpin=[['Key_Lock_Door_08', 'Key_Lock_Door_09', 'Key_Lock_Door_23'], .09, .4], slam=[['slam_01', 'slam_02', 'slam_04', 'slam_05'], .30, .9],
    switch=[['switch_01', 'switch_02'], .09, .3], microwave=[['microwave_door_close'], .13, .6], toilet=[['toilet_01'], .12, 3.0],
    # hitting and breaking
    hit=[r('hit%s.mp3', 9, 18, 2), .27, .5], thud=[['qubodupImpactMeat01', 'qubodupImpactMeat02', 'hit20.mp3', 'hit33.mp3'], .24, .6], wood=[['wooden_01', 'wooden_02', 'wooden_03', 'sfx100v2_wood_hit_01', 'sfx100v2_wood_hit_02'], .13, .5], glass=[['sfx100v2_glass_01', 'sfx100v2_glass_02', 'sfx100v2_glass_03'], .17, 1.1], clink=[r('glass_%s', 1, 5, 2), .10, .5],
    clunk=[['metal_03', 'metal_05', 'metal_06'], .17, .5], clang=[['sfx100v2_metal_hit_01', 'sfx100v2_metal_hit_02', 'metal_07'], .20, 1.0], clank=[['metal_09', 'metal_10', 'metal_11', 'metal_12'], .13, .6], crash=[['qubodupImpactMetal', 'slam_06', 'slam_07'], .30, 1.2], stone=[['sfx100v2_stones_01', 'sfx100v2_stones_02', 'sfx100v2_stones_03'], .12, .6],
    # kitchens and sinks
    fry=[['fryingpan01'], .08, 2.6], chop=[['kitchencuttingboard01'], .13, .5], sink=[['kitchensink01', 'kitchensink02'], .07, 2.0], dish=[r('dishes_%s', 1, 4, 2), .12, .6], plate=[['forkonplate01', 'clangingglass01'], .09, .6], sharpen=[['sharpeningknives01'], .10, 1.0], splash=[['splash_01', 'splash_02'], .13, .9], pop=[['plop_01', 'plop_02'], .12, .3], pot=[['pot_01', 'pot_02'], .12, .6], boil=[['boilingwater01'], .07, 2.5], drink=[['Drink_04', 'Drink_06'], .11, .6], tin=[['Kitchen_10', 'Kitchen_12', 'Kitchen_09'], .11, .6],
    # paper, cloth, tools
    paper=[r('paper_%s', 1, 4, 2), .09, .7], rip=[['Stationery_06', 'Stationery_08', 'Stationery_31'], .10, .9], stamp=[['Stationery_14', 'Stationery_15', 'Stationery_17'], .15, .4], snip=[['Stationery_23', 'Stationery_24', 'Stationery_19'], .11, .3], tape=[['Stationery_07', 'Stationery_05'], .10, 1.1], cloth=[r('Cloth_%s', 1, 7, 2), .08, .5], velcro=[r('Velcro_%s', 1, 3, 2), .10, .5], camera=[r('Camera_%s', 1, 3, 2), .11, .5],
    spanner=[r('tools_%s', 1, 5, 2), .12, .6], ratchet=[['workshop - ratchet1', 'workshop - ratchet2'], .10, .7], hammer=[['workshop - metal hammering', 'workshop - metal hammering 2', 'workshop - metal hammering 3', 'workshop - metal hammering 6'], .18, .35], nail=[['workshop - wood hammering', 'workshop - low hammering', 'workshop - dull hammering'], .17, .32],
    drill=[['workshop - drill short 1', 'workshop - drill short 2'], .12, .9], drillrun=[['workshop - drill long'], .11, 2.6], rummage=[['workshop - tool rummaging', 'workshop - rummaging through nails', 'workshop - tool clatter'], .10, 1.3], scrape=[['workshop - scrape1', 'workshop - scrape2', 'workshop - scrape3', 'workshop - scrape4'], .10, .7], spring=[['spring_01', 'spring_03', 'spring_05'], .11, .6], keys=[['mouseclicking01', 'mouseclicking02'], .08, .12], whirr=[['electriccanopener01'], .08, 1.4], scratch=[['scratch_001', 'scratch_002', 'scratch_003', 'scratch_004'], .07, .3],
    # the screen itself
    tick=[['click_002', 'click_003'], .07, .15], ok=[['confirmation_001'], .10, .5], back=[['back_002'], .09, .3], no=[['error_006'], .10, .5], open=[['maximize_006'], .07, .4], drop=[['drop_002', 'drop_003'], .11, .3])
def find(n):
    for e in ('flac', 'wav', 'ogg'):
        q = sorted(glob.glob(SRC + '/*/x/**/' + glob.escape(n) + '.' + e, recursive=True))
        if q: return q[0]
    raise SystemExit('no such recording: ' + n)
def band(x, lo, hi):
    if lo: x = sosfilt(butter(2, lo, 'high', fs=SR, output='sos'), x)
    if hi: x = sosfilt(butter(2, hi, 'low', fs=SR, output='sos'), x)
    return x
def load(p, longest, pitch=1.0, lo=None, hi=None):
    x, sr = sf.read(p); x = x if x.ndim == 1 else x.mean(1)
    if len(x) > sr * 12: x = x[:sr * 12]
    if sr != SR: x = resample_poly(x, SR, sr)
    if pitch != 1.0: x = np.interp(np.arange(0, len(x) - 1, pitch), np.arange(len(x)), x)
    x = band(x, lo or 45, hi); m = np.abs(x).max(); a = max(0, np.flatnonzero(np.abs(x) > .05 * m)[0] - 90); x = x[a:min(np.flatnonzero(np.abs(x) > .006 * m)[-1] + 1200, a + int(longest * SR))].copy(); n = min(len(x), 90); x[:n] *= np.linspace(0, 1, n); n = int(len(x) * .2); x[-n:] *= np.linspace(1, 0, n) ** 1.5; return x
def loud(x): w = min(len(x), 4410); return np.sqrt(np.convolve(x ** 2, np.ones(w) / w, 'valid').max() + 1e-12)
if __name__ == '__main__':
    tot = 0
    for k, q in A.items():
        if ONLY and not k in ONLY: continue
        for i, n in enumerate(q[0]):
            x = load(find(n), q[2], *q[3:]); x = x * q[1] / loud(x); m = np.abs(x).max()
            if m > .9: x = np.tanh(x / m * 1.25) * .9 / np.tanh(1.25) # a knock has a peak far above the rest of it
            p = OUT + '/r_%s%s.ogg' % (k, '' if len(q[0]) == 1 else '_%d' % i)
            with sf.SoundFile(p, 'w', SR, 1, format='OGG', subtype='VORBIS', compression_level=.62) as h:
                for j in range(0, len(x), 8192): h.write(x[j:j + 8192])
            tot += os.path.getsize(p); print('%-14s %.2fs loud %.3f peak %.2f' % (os.path.basename(p)[:-4], len(x) / SR, loud(x), np.abs(x).max()))
    print(tot // 1024, 'kB')
