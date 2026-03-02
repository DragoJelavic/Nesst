INSERT INTO public.saints (name, feast_month, feast_day, biography, patronage, prayer, liturgical_color) VALUES

('Sveti Čedomil (Chad)', 3, 2,
 'Sveti Čedomil bio je anglosaksonski biskup Mercije u 7. stoljeću. Poznat po poniznosti i jednostavnom životu, putovao je pješice umjesto na konju. Bio je učenik svetog Aidana na Lindisfarneu. Kao biskup, posvetio se evangelizaciji i molitvi, živeći u strogoj askezi. Umro je od kuge 672. godine.',
 'Zaštitnik poniznosti',
 'Sveti Čedomile, uči nas poniznosti u svakodnevnom životu. Pomozi nam služiti drugima s radošću i ljubavlju. Po tvom zagovoru, daj nam snage hoditi putem jednostavnosti. Amen.',
 'white'),

('Sveta Kunigunda', 3, 3,
 'Sveta Kunigunda bila je njemačka carica, supruga cara Henrika II. Zajedno su živjeli u pobožnom braku posvećenom Bogu. Nakon suprugove smrti, povukla se u benediktinski samostan u Kaufungenu. Bila je poznata po milosrđu prema siromašnima i gradnji crkava. Proglašena svetom 1200. godine.',
 'Zaštitnica bračnih parova',
 'Sveta Kunigundo, zaštitnice bračnih parova, moli za naš brak. Pomozi nam rasti u vjeri i ljubavi kao što si ti rasla sa svetim Henrikom. Blagoslovi naš zajednički put. Amen.',
 'white'),

('Sveti Kazimir', 3, 4,
 'Sveti Kazimir bio je kraljevski princ Poljske i Litve u 15. stoljeću. Odbio je krunu i posvetio život molitvi i služenju siromašnima. Poznat po dubokoj pobožnosti prema Blaženoj Djevici Mariji, svakodnevno je molio njezin himan. Umro je mlad od tuberkuloze s 25 godina.',
 'Zaštitnik mladih i Litve',
 'Sveti Kazimire, mladiću čista srca, pomozi nam staviti Boga na prvo mjesto u životu. Nauči nas da prava veličina nije u moći nego u poniznoj službi. Po tvom zagovoru, ojačaj našu vjeru. Amen.',
 'white'),

('Sveti Ivan Josip od Križa', 3, 5,
 'Sveti Ivan Josip od Križa bio je talijanski franjevac i mistik 18. stoljeća. Radio je među siromašnima Napulja, posjećujući zatvorenike i bolesnike. Poznat po darovima proroštva i čudesa, privlačio je mnoge vjernike. Kanoniziran je 1839. godine.',
 'Zaštitnik ispovjednika',
 'Sveti Ivane Josipe, vjerni sljedbeniku Kristov, pomozi nam svjedočiti vjeru djelima ljubavi. Daj nam srce otvoreno za potrebe drugih. Po tvom primjeru, nauči nas služiti s radošću. Amen.',
 'white'),

('Sveta Koleta', 3, 6,
 'Sveta Koleta bila je francuska redovnica i reformatorica reda Klarisa u 15. stoljeću. Dobila je posebnu dozvolu od pape za reformu franjevačkih samostana. Osnovala je 17 reformiranih samostana diljem Francuske i Belgije. Bila je poznata po mističnim iskustvima i strogom postu.',
 'Zaštitnica trudnica',
 'Sveta Koleto, hrabra reformatorice, pomozi nam obnoviti svoju vjeru svaki dan. Moli za sve trudnice i obitelji koje čekaju novo dijete. Po tvom zagovoru, daruj nam snagu za obnovu. Amen.',
 'white'),

('Svete Perpetua i Felicita', 3, 7,
 'Svete Perpetua i Felicita bile su kršćanske mučenice iz Kartage u 3. stoljeću. Perpetua je bila mlada plemkinja, a Felicita njezina sluškinja. Zajedno su uhićene i osuđene na smrt u areni. Njihova hrabrost i vjera nadahnule su mnoge kršćane kroz stoljeća.',
 'Zaštitnice majki i prijateljica',
 'Svete Perpetuo i Felicito, mučenice nepokolebljive vjere, dajte nam hrabrosti svjedočiti svoju vjeru. Pomozite nam biti vjerni prijatelji jedni drugima. Po vašem zagovoru, ojačajte naše zajedništvo. Amen.',
 'red'),

('Sveti Ivan od Boga', 3, 8,
 'Sveti Ivan od Boga bio je portugalski redovnik i osnivač Reda milosrdne braće (Hospitalaca) u 16. stoljeću. Nakon obraćenja, posvetio se brizi o bolesnima i siromašnima u Granadi. Osnovao je bolnicu koja je postala uzor kršćanskog milosrđa. Proglašen zaštitnikom bolničara.',
 'Zaštitnik bolničara i bolesnih',
 'Sveti Ivane od Boga, uzore milosrđa, pomozi nam prepoznati Krista u bolesnima i potrebitima. Daj nam srce puno suosjećanja i ruke spremne za službu. Po tvom zagovoru, blagoslovi sve koji se brinu za bolesne. Amen.',
 'white')

ON CONFLICT (feast_month, feast_day) DO NOTHING;
