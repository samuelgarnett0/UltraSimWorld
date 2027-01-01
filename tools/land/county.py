"""The county beyond the town, on paper: our own layout. Metres, x east, z south (so north is minus). Nothing here is copied from a map."""
X0, X1, Z0, Z1, S = -1000.0, 3400.0, -2800.0, -600.0, 5.0
A = (-330.0, -800.0); J = (2060.0, -1880.0); W = (1770.0, -1440.0); K = (2080.0, -1500.0); G = (20.0, -2060.0)
ROUND = [ # roundabouts: name, middle, radius, half width
    dict(n="Ridgeway Cross", c=A, r=24.0, hw=4.6), dict(n="Canford Gate", c=J, r=32.0, hw=5.2),
    dict(n="Upton Oak", c=W, r=17.0, hw=4.4), dict(n="Lansmere Circus", c=K, r=20.0, hw=4.6), dict(n="Glover's Cross", c=G, r=17.0, hw=4.4)]
# kind: a = main road, b = country road, c = lane, m = motorway (two carriageways), s = street with pavements
ROADS = [
    dict(n="Ridgeway Hill", kind="a", p=[(-300, -600), (-302, -660), (-318, -730), A]),
    dict(n="M39", kind="m", p=[A, (-210, -900), (40, -1040), (420, -1210), (860, -1400), (1300, -1600), (1700, -1780), J]),
    dict(n="M39", kind="m", p=[J, (2360, -1960), (2720, -2080), (3060, -2230), (3330, -2400)], open=1),
    # the way through Little Fleece
    dict(n="Fleece Road", kind="b", p=[A, (-190, -790), (-60, -742), (90, -770), (210, -850), (340, -862), (470, -905), (590, -985), (700, -1010)]),
    dict(n="Dorchester Road", kind="s", p=[(700, -1010), (770, -1012), (850, -996), (930, -1004), (1000, -1034)]),
    dict(n="Heath Road", kind="b", p=[(1000, -1034), (1100, -1090), (1190, -1185), (1300, -1262), (1420, -1340), (1560, -1416), (1680, -1438), W]),
    dict(n="Spring Lane", kind="s", p=[(800, -1007), (806, -1050), (790, -1100), (800, -1150)]),
    dict(n="Bindon Lane", kind="c", p=[(800, -1150), (770, -1200), (690, -1230), (600, -1190), (560, -1120), (590, -985)]),
    dict(n="Cove Lane", kind="c", p=[(930, -1004), (950, -960), (1000, -920), (1080, -930), (1110, -985)], end=1),
    # over the top and through Glovestock
    dict(n="Long Ash Lane", kind="b", p=[A, (-400, -920), (-470, -1060), (-450, -1210), (-500, -1360), (-430, -1520), (-330, -1660), (-280, -1800), (-160, -1930), (-80, -2020), G]),
    dict(n="Sherborne Way", kind="b", p=[G, (120, -2090), (250, -2150), (420, -2140), (600, -2190), (800, -2170), (1000, -2090), (1200, -2100), (1420, -2040), (1640, -1990), (1860, -1950), J]),
    dict(n="Drovers' Lane", kind="c", p=[(-450, -1210), (-340, -1230), (-220, -1200), (-90, -1230), (30, -1310), (90, -1430), (60, -1560), (-60, -1650), (-200, -1660), (-330, -1660)]),
    dict(n="Mill Lane", kind="c", p=[(600, -2190), (640, -2080), (600, -1960), (620, -1840), (700, -1740), (690, -1620)], end=1),
    # Glovestock
    dict(n="Hendford", kind="s", p=[G, (30, -2000), (60, -1940), (50, -1880), (10, -1830)]),
    dict(n="Princes Street", kind="s", p=[G, (10, -2130), (-10, -2200), (0, -2280)]),
    dict(n="Tannery Row", kind="s", p=[(60, -1940), (120, -1950), (180, -1990), (200, -2050), (185, -2121)]),
    dict(n="Penn Hill", kind="s", p=[(-10, -2200), (-80, -2190), (-150, -2140), (-170, -2070), (-126, -1974)]),
    dict(n="Bond Street", kind="s", p=[(-10, -2200), (60, -2230), (140, -2220), (200, -2180), (250, -2150)]),
    # into the city
    dict(n="Wessex Way", kind="a", p=[J, (2050, -1790), (2080, -1690), (2100, -1590), K]),
    dict(n="Poole Road", kind="s", p=[W, (1870, -1470), (1970, -1490), K]),
    # Havenbourne
    dict(n="Old Priory Road", kind="s", p=[K, (2170, -1480), (2260, -1440), (2360, -1430), (2480, -1440), (2600, -1470), (2700, -1500)]),
    dict(n="Westover Parade", kind="s", p=[K, (2088, -1420), (2070, -1340), (2090, -1270), (2120, -1225)]),
    dict(n="West Cliff Road", kind="s", p=[(2070, -1340), (1980, -1320), (1890, -1312), (1820, -1275), (1760, -1220)]),
    dict(n="Undercliff Drive", kind="s", p=[(1735, -1168), (1850, -1204), (1980, -1218), (2120, -1225), (2230, -1226), (2300, -1270)]),
    dict(n="Bath Hill", kind="s", p=[(2300, -1270), (2310, -1330), (2280, -1390), (2260, -1440)]),
    dict(n="East Overcliff", kind="s", p=[(2300, -1270), (2390, -1262), (2490, -1275), (2600, -1295), (2680, -1340), (2710, -1420), (2700, -1500)]),
    dict(n="Quay Road", kind="s", p=[W, (1745, -1370), (1738, -1290), (1760, -1220), (1735, -1168)]),
    dict(n="Charminster Avenue", kind="s", p=[(2080, -1690), (2180, -1705), (2300, -1680), (2400, -1620), (2475, -1540), (2480, -1440)]),
    dict(n="Winton Grove", kind="s", p=[(2100, -1590), (2200, -1592), (2290, -1570), (2350, -1510), (2360, -1430)]),
    dict(n="Cardigan Road", kind="s", p=[(2300, -1680), (2310, -1625), (2290, -1570)]),
    dict(n="Alder Road", kind="s", p=[(2050, -1790), (1950, -1765), (1860, -1705), (1815, -1600), (1800, -1520), W]),
    dict(n="Herbert Avenue", kind="s", p=[(2080, -1690), (1990, -1665), (1900, -1625), (1815, -1600)]),
    dict(n="Library Road", kind="s", p=[(1970, -1490), (1962, -1570), (1990, -1665)]),
    dict(n="Queens Park Road", kind="s", p=[(2600, -1470), (2620, -1550), (2570, -1620), (2480, -1650), (2400, -1620)]),
    dict(n="Durley Chine", kind="s", p=[(1890, -1312), (1905, -1370), (1870, -1470)]),
    dict(n="Meyrick Close", kind="s", p=[(2200, -1592), (2215, -1640)], end=1),
    dict(n="Talbot Close", kind="s", p=[(1900, -1625), (1905, -1600), (1895, -1578)], end=1),
    dict(n="Knyveton Close", kind="s", p=[(2490, -1275), (2500, -1330), (2480, -1375)], end=1),
    # the railway: out of the tunnel under the Ridgeway, through Little Fleece and on to the city
    dict(n="South Shore Line", kind="t", p=[(62, -905), (150, -930), (270, -985), (420, -1040), (570, -1078), (700, -1088), (800, -1090), (900, -1100), (1000, -1138), (1100, -1205), (1210, -1292), (1330, -1372), (1460, -1440), (1580, -1492), (1690, -1524), (1790, -1536), (1870, -1540), (1938, -1540)]),
    # on foot: p = path, w = promenade, d = pier
    dict(n="The Promenade", kind="w", p=[(1745, -1150), (1850, -1186), (1980, -1200), (2120, -1206), (2230, -1207), (2290, -1235)]),
    dict(n="Havenbourne Pier", kind="d", p=[(2120, -1206), (2121, -1150), (2122, -1090), (2122, -1020)], end=1),
    dict(n="Priory Gardens", kind="p", p=[(2092, -1385), (2140, -1395), (2190, -1385), (2225, -1345), (2225, -1295), (2190, -1262), (2140, -1262)]),
    dict(n="Priory Gardens", kind="p", p=[(2140, -1395), (2150, -1340), (2140, -1262), (2120, -1225)]),
    dict(n="Priory Gardens", kind="p", p=[(2225, -1345), (2190, -1330), (2150, -1340)]),
    dict(n="Meyrick Park", kind="p", p=[(1962, -1570), (2010, -1560), (2060, -1600), (2050, -1650), (1995, -1640), (1975, -1605)]),
    dict(n="Meyrick Park", kind="p", p=[(2010, -1560), (2020, -1610), (1995, -1640)]),
    dict(n="Goose Green", kind="p", p=[(60, -1940), (75, -1985), (110, -2030), (150, -2050), (200, -2050)]),
    # more of the villages
    dict(n="Quarr Close", kind="s", p=[(770, -1012), (764, -960), (782, -915)], end=1),
    dict(n="Duck Street", kind="s", p=[(930, -1004), (942, -1040), (938, -1074)]),
    dict(n="Vicarage Close", kind="s", p=[(-80, -2190), (-70, -2140), (-85, -2105)], end=1),
    dict(n="Goldcroft", kind="s", p=[(10, -1830), (-60, -1840), (-110, -1880), (-126, -1974)]),
    # the second way out of Weymouth: along the beach and up to the Fleece road
    dict(n="Preston Beach Road", kind="b", p=[(262, -600), (262, -660), (256, -740), (245, -858)]),
]
RIVERS = [
    dict(n="Fleece", w=5.0, p=[(740, -2060), (700, -1960), (745, -1850), (715, -1740), (760, -1620), (730, -1500), (790, -1380), (830, -1270), (800, -1200), (850, -1110), (868, -1040), (862, -960), (890, -880), (880, -800), (900, -740)]),
]
COAST = [(200, -500), (285, -600), (330, -650), (430, -705), (560, -742), (700, -772), (850, -800), (900, -800), (1000, -850), (1070, -900), (1110, -950), (1165, -930), (1300, -985), (1450, -1045), (1540, -1080), (1700, -1110), (1850, -1150), (2050, -1165), (2300, -1165), (2600, -1205), (2900, -1300), (3150, -1420), (3500, -1600)]
HARBOUR = dict(c=(1545.0, -1215.0), r=(165.0, 88.0), mouth=(1500.0, 1585.0))
CLIFF = [(960, 1180), (1230, 1440), (2300, 2560)] # where the land ends in a drop and not in a beach
PARKS = [((2170, -1330), (62, 72)), ((2015, -1605), (62, 58)), ((115, -2020), (62, 52))]
PLACES = [ # built-up ground: gentle, no fields
    dict(n="Little Fleece", c=(850, -1040), r=(210, 130)), dict(n="Glovestock", c=(30, -2070), r=(290, 290)), dict(n="Havenbourne", c=(2150, -1450), r=(620, 330))]

STATIONS = [("Little Fleece", 934, 34), ("Havenbourne Central", 1897, 36)] # name, how far east its middle is, half the length of its platforms
# road signs: road, which end of it (0 start, 1 finish: the traffic that has just come that way reads it), how far back, lines, colours
SIGNS = [("Ridgeway Hill", 1, 60, ["Havenbourne  M39", "Little Fleece  B3071", "Glovestock  A37"], "g"), ("M39", 1, 160, ["Havenbourne", "Glovestock  A3088"], "b"), ("M39 back", 1, 160, ["Weymouth", "Portland"], "b"),
    ("Fleece Road", 0, 60, ["Weymouth", "Havenbourne  M39", "Glovestock  A37"], "w"), ("Long Ash Lane", 0, 60, ["Weymouth", "Havenbourne  M39", "Little Fleece"], "w"), ("Long Ash Lane", 1, 70, ["Town centre", "Havenbourne  A3088"], "w"),
    ("Sherborne Way", 1, 70, ["Havenbourne", "Weymouth  M39"], "g"), ("Sherborne Way", 0, 60, ["Town centre", "Weymouth  A37"], "w"), ("Wessex Way", 0, 60, ["Weymouth  M39", "Glovestock  A3088"], "g"), ("Wessex Way", 1, 60, ["Beaches", "Town centre", "Harbour"], "w"),
    ("Heath Road", 1, 70, ["Town centre", "Harbour", "Hospital"], "w"), ("Poole Road", 0, 50, ["Little Fleece  B3071", "Harbour"], "w")]
NAMES = [("Fleece Road", 1, 40, "Little Fleece", "Thank you for driving carefully"), ("Heath Road", 0, 40, "Little Fleece", "Best kept village 1987"), ("Long Ash Lane", 1, 190, "Glovestock", "Home of the glove"), ("Sherborne Way", 0, 190, "Glovestock", "Home of the glove"),
    ("Heath Road", 1, 150, "Havenbourne", "Please park prettily"), ("Wessex Way", 0, 110, "Havenbourne", "Please park prettily"), ("Ridgeway Hill", 0, 60, "Weymouth", "You're nearly in the sea"), ("Preston Beach Road", 0, 60, "Weymouth", "Mind the spray")]
