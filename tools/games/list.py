"""Which models each video game uses, out of the free packs. python3 list.py <folder with n2games, netforge, guns40> > list.json"""
import json, sys, glob, os
D = sys.argv[1]; K = D + '/n2games/package/files/'; N = D + '/netforge/package/library/lowpoly/'; G = glob.glob(D + '/guns40/*/OBJ')[0] + '/'
L = []
def a(n, f, **k): L.append(dict(n=n, f=f, **k)); assert os.path.exists(f), f
for q in 'knight mage barbarian ranger rogue rogue-hooded druid engineer'.split(): a('h_' + q.replace('-', '_'), K + f'kaykit-adventurers/{q}.glb', t=4200)
a('h_brute', K + 'kaykit-adventurers/barbarian-large.glb', t=4600); a('h_necro', K + 'kaykit-skeletons/necromancer.glb', t=4400)
for q, t in dict(minion=1500, mage=1600, warrior=2000, rogue=2600, golem=3600).items(): a('m_' + q, K + f'kaykit-skeletons/skeleton-{q}.glb', t=t, err=.05)
R = K + 'kaykit-animations/rig-'
a('a_general', R + 'medium-general.glb', keep=['Death_A', 'Death_B', 'Hit_A', 'Idle_A', 'Idle_B', 'Interact', 'Spawn_Air', 'Throw', 'Use_Item'])
a('a_move', R + 'medium-movement-basic.glb', keep=['Running_A', 'Running_B', 'Walking_A', 'Jump_Full_Short'])
a('a_adv', R + 'medium-movement-advanced.glb', keep=['Dodge_Forward', 'Running_HoldingBow'])
a('a_melee', R + 'medium-combat-melee.glb', keep=['Melee_1H_Attack_Chop', 'Melee_1H_Attack_Slice_Diagonal', 'Melee_1H_Attack_Slice_Horizontal', 'Melee_1H_Attack_Stab', 'Melee_1H_Attack_Jump_Chop', 'Melee_2H_Attack_Chop', 'Melee_2H_Attack_Slice', 'Melee_2H_Attack_Spin', 'Melee_2H_Attack_Spinning', 'Melee_Blocking', 'Melee_Dualwield_Attack_Slice', 'Melee_Dualwield_Attack_Stab', 'Melee_Dualwield_Attack_Chop'])
a('a_ranged', R + 'medium-combat-ranged.glb', keep=['Ranged_2H_Shoot', 'Ranged_Bow_Draw', 'Ranged_Bow_Release', 'Ranged_Magic_Raise', 'Ranged_Magic_Shoot', 'Ranged_Magic_Spellcasting', 'Ranged_Magic_Summon'])
a('l_general', R + 'large-general.glb', keep=['Death_A', 'Hit_A', 'Idle_A']); a('l_move', R + 'large-movement-basic.glb', keep=['Running_A', 'Walking_A'])
a('l_melee', R + 'large-combat-melee.glb', keep=['Melee_Unarmed_Smash', 'Melee_Unarmed_Punch', 'Melee_2H_Slam', 'Melee_1H_Slash'])
for q in 'sword-1handed axe-2handed staff bow-with-string dagger shield-round shield-square skeleton-axe skeleton-staff skeleton-blade engineer-wrench druid-staff crossbow-2handed sword-2handed spellbook-open'.split(): a('w_' + q.replace('-', '_'), K + f'kaykit-weapons/{q}.glb', t=700)
M = dict(dragon=(3600, ['Death', 'Flying_Idle', 'Fast_Flying', 'Headbutt', 'Punch', 'HitReact']), wolf=(1800, ['Attack', 'Death', 'Gallop', 'Idle']), yeti=(3000, ['Death', 'Idle', 'Punch', 'Walk', 'Run']), slime_spiky=(1800, ['Bite_Front', 'Death', 'Idle', 'Walk', 'Jump']), frog=(1800, ['Frog_Attack', 'Frog_Death', 'Frog_Idle', 'Frog_Jump']),
    demon=(2600, ['Idle']), orc_brute=(2600, ['Idle']), goblin=(2000, ['Idle']), ghost=(1800, ['Flying_Idle']), trex=(1800, ['TRex_Idle']), crab=(2000, ['Idle']), alien_big=(2600, ['Idle']), imp=(2200, ['Flying_Idle']), wyvern=(1344, ['Dragon_Flying']), armored_bee=(1800, ['Flying_Idle']), mushroom_king=(2400, ['Idle']), cat=(1600, ['Idle']), pug=(1600, ['Idle']), fox=(1600, ['Idle']), pirate=(3600, ['Idle']), mech=(3400, ['Idle']), triceratops=(1800, ['Triceratops_Idle']), bat=(1046, ['Bat_Flying']))
for n, (t, k) in M.items(): a('b_' + n, N + n + '.glb', t=t, keep=k, err=.04)
a('s_soldier', N + 'soldier.glb', t=4200, err=.05, keep=['Death', 'Duck', 'HitReact', 'Idle', 'Idle_Shoot', 'Jump_Idle', 'Run', 'Run_Gun', 'Punch'], drop=['Revolver', 'Pistol', 'Launcher', 'Cannon', 'Sniper_2', 'Shovel', 'Knife'])
a('s_zombie', N + 'zombie.glb', t=2400, err=.05, keep=['Death', 'HitReact', 'Idle', 'Idle_Attack', 'Run_Arms', 'Run_Attack', 'Walk'])
for q in 'grenade barrel barrels tank'.split(): a('p_' + q, N + q + '.glb', t=2500, keep=[])
for n, f in dict(m4='AssaultRifle2_1', ak='AssaultRifle_3', bullpup='Bullpup_1', smg='SubmachineGun_4', shotgun='Shotgun_2', sniper='SniperRifle_4', pistol='Pistol_2', revolver='Revolver_4', reddot='Accessories/Scope_3').items():
    p = G + f + '.obj'; p = p if os.path.exists(p) else glob.glob(G + '**/' + f.split('/')[-1] + '.obj', recursive=True)[0]; a('g_' + n, p)
for q in 'race race-future sedan-sports hatchback-sports suv-luxury taxi police van ambulance tractor delivery firetruck sedan truck'.split(): a('c_' + q.replace('-', '_'), K + f'kenney-cars/{q}.glb')
for q in 'building-tower-a building-tower-b building-castle building-shrine building-barracks building-tent building-market'.split(): a('t_' + q.split('-', 1)[1].replace('-', '_'), K + f'kaykit-hexagon/{q}.glb', t=2200)
F = K + 'kaykit-forest/'
for q in sorted(os.path.basename(x)[:-4] for x in glob.glob(F + 'tree-*-a.glb') + glob.glob(F + 'rock-*-a.glb'))[:12] + ['bush-1-a', 'bush-2-a', 'grass-1-a', 'grass-2-a']: a('n_' + q.replace('-', '_'), F + q + '.glb', t=500)
json.dump(L, sys.stdout)
