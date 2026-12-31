"""Packs a built APK tighter: Godot stores its textures loose, this deflates every one that gains by it, then lines the file up and signs it again.
python3 tools/squeeze.py build/UltraSimWorld.apk   (needs the GODOT_ANDROID_KEYSTORE_RELEASE_* variables)"""
import sys, os, zipfile, zlib, subprocess, struct
B = '/home/user/tools/sdk/build-tools/35.0.1/'; p = sys.argv[1]; t = p + '.tmp'
KEEP = ('resources.arsc',) # Android itself maps these and wants them loose
with zipfile.ZipFile(p) as a, zipfile.ZipFile(t, 'w') as b:
    was = now = 0
    for i in a.infolist():
        if i.filename.startswith('META-INF/') and i.filename.rsplit('.', 1)[-1] in ('SF', 'RSA', 'MF', 'EC'): continue
        d = a.read(i.filename)
        if i.filename == 'AndroidManifest.xml': # folding can change the colour mode and touch screen too; undeclared, Android shuts the game to apply them
            k = struct.pack('<HBBI', 8, 0, 0x11, 0x3ff4); assert d.count(k) == 1, d.count(k); d = d.replace(k, struct.pack('<HBBI', 8, 0, 0x11, 0x5000ffff))
        n = zipfile.ZipInfo(i.filename, (1980, 1, 1, 0, 0, 0)); n.external_attr = i.external_attr; n.compress_type = i.compress_type
        if i.compress_type == 0 and i.filename.startswith('assets/') and i.filename not in KEEP and len(d) > 4096 and len(zlib.compress(d, 6)) < len(d) * .97: n.compress_type = zipfile.ZIP_DEFLATED
        b.writestr(n, d, compresslevel=9)
q = p + '.al'; subprocess.check_call([B + 'zipalign', '-f', '-P', '16', '4', t, q]); os.remove(t); E = os.environ
subprocess.check_call([B + 'apksigner', 'sign', '--ks', E['GODOT_ANDROID_KEYSTORE_RELEASE_PATH'], '--ks-key-alias', E['GODOT_ANDROID_KEYSTORE_RELEASE_USER'], '--ks-pass', 'env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD', '--v4-signing-enabled', 'false', q], stderr=subprocess.DEVNULL)
print('%.1f MB -> %.1f MB' % (os.path.getsize(p) / 1e6, os.path.getsize(q) / 1e6)); os.replace(q, p)
