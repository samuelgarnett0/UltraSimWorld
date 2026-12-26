# our name: (library, clip, loops, options)
CLIPS = dict(
 idle_lib=(0, 'Idle_Loop', 1, {}), idle2_lib=(1, 'Idle_No_Loop', 1, {}), walk_lib=(0, 'Walk_Loop', 1, {}), walk_formal=(0, 'Walk_Formal_Loop', 1, {}), jog_lib=(0, 'Jog_Fwd_Loop', 1, {}), sneak=(0, 'Crouch_Fwd_Loop', 1, {}), crouch=(0, 'Crouch_Idle_Loop', 1, {}),
 walk_carry=(1, 'Walk_Carry_Loop', 1, {}), push=(0, 'Push_Loop', 1, {}), knock_b=(1, 'Hit_Knockback', 0, {}), hit=(0, 'Hit_Chest', 0, {}), hit_head=(0, 'Hit_Head', 0, {}), climb=(1, 'ClimbUp_1m_RM', 0, {}), foldarms=(1, 'Idle_FoldArms_Loop', 1, {}), rail=(1, 'Idle_Rail_Loop', 1, {}), phone=(1, 'Idle_TalkingPhone_Loop', 1, {}),
 talk=(0, 'Idle_Talking_Loop', 1, {}), sit=(0, 'Sitting_Idle_Loop', 1, {}), sit_talk=(0, 'Sitting_Talking_Loop', 1, {}), sit_down=(0, 'Sitting_Enter', 0, {}), stand_up=(0, 'Sitting_Exit', 0, {}), drive_lib=(0, 'Driving_Loop', 1, {}), dance_lib=(0, 'Dance_Loop', 1, {}), use=(0, 'Interact', 0, {}), pick_lib=(0, 'PickUp_Table', 0, {}), kneel=(0, 'Fixing_Kneeling', 1, {}),
 jab_lib=(0, 'Punch_Jab', 0, {}), cross_lib=(0, 'Punch_Cross', 0, {}), hook_lib=(1, 'Melee_Hook', 0, {}), swing_lib=(1, 'Sword_Regular_A', 0, {}), aim_lib=(0, 'Pistol_Idle_Loop', 1, {}), fire_lib=(0, 'Pistol_Shoot', 0, {}), down=(0, 'Death01', 0, {}), roll=(0, 'Roll', 0, {}), getup=(1, 'LayToIdle', 0, {}), eat=(1, 'Consume', 0, {}), throw=(1, 'OverhandThrow', 0, {}), yes=(1, 'Yes', 0, {}), dig=(1, 'Farm_PlantSeed', 1, {}), water=(1, 'Farm_Watering', 1, {}), harvest=(1, 'Farm_Harvest', 1, {}), chop=(1, 'TreeChopping_Loop', 1, {}), open_box=(1, 'Chest_Open', 0, {}),
 jump_start=(0, 'Jump_Start', 0, {}), jump_air=(0, 'Jump_Loop', 1, {}), jump_land=(0, 'Jump_Land', 0, {}), swim=(0, 'Swim_Fwd_Loop', 1, {}), sword_idle=(0, 'Sword_Idle', 1, {}), sword_combo=(1, 'Sword_Regular_Combo', 0, {}), punch_ready=(0, 'Punch_Enter', 0, {}))
STAND = 'idle_lib idle2_lib foldarms phone talk hit yes eat use'.split() # performers stood like fighters; people on a pavement stand with their feet under them
def layer(C, R, M):
    import numpy as np
    d = C['down']; C['dead'] = dict(G={i: q[-3:] for i, q in d['G'].items()}, hp=d['hp'][-3:], T=np.arange(3) / 2., d=1.0, loop=1, o={})
    for nm in STAND:
        c = C[nm]; P = M.place(R, c); A = [P[13].copy(), P[16].copy()]; mid = (A[0] + A[1]) / 2; hp = c['hp'].copy(); H = [P[11], P[14]]; L = [np.linalg.norm(H[i] - A[i], axis=1) for i in (0, 1)]; ref = [a[0].copy() for a in A]
        for i, sx in ((0, 1), (1, -1)): k = np.array([.46, 1, .30]); A[i] = mid + (A[i] - mid) * k
        rise = np.min([np.sqrt(np.maximum(.01, L[i] ** 2 - (H[i] - A[i])[:, 0] ** 2 - (H[i] - A[i])[:, 2] ** 2)) + A[i][:, 1] - H[i][:, 1] for i in (0, 1)], axis=0); hp[:, 1] += rise * .92
        o, lp = c['o'], c['loop']; C[nm] = M.finish(R, c['G'], hp, A, c['T'], c['d']); C[nm]['o'] = o; C[nm]['loop'] = lp
        for t in (27, 28): C[nm]['G'][t] = C[nm]['G'][t]
