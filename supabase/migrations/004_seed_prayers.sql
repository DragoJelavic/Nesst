-- Seed Croatian Catholic prayers (idempotent — only inserts if table is empty)
DO $$
BEGIN
  IF (SELECT COUNT(*) FROM prayers) = 0 THEN
    INSERT INTO prayers (title, body, category, intention_tags, source, is_traditional) VALUES

    -- daily_life
    ('Jutarnja molitva', E'Bože, na početku ovoga dana ponizno Ti se klanjam. Daj mi snage za sve što me danas čeka. Blagoslovi moj rad, moje riječi i moje misli. Upravljaj mojim koracima i čuvaj me od zla. Po Kristu Gospodinu našemu. Amen.', 'daily_life', ARRAY['jutro','dan','blagoslov'], 'Tradicionalna', true),
    ('Večernja molitva', E'Gospodine, zahvaljujem Ti za ovaj dan. Oprosti mi sve grijehe koje sam danas učinio/la. Čuvaj me i moju obitelj tijekom noći. Daruj nam miran san i probudi nas za novi dan u Tvojoj milosti. Amen.', 'daily_life', ARRAY['večer','zahvalnost','obitelj'], 'Tradicionalna', true),
    ('Molitva prije jela', E'Blagoslovi, Gospodine, ova jela koja ćemo blagovati i nas koji ih blagujemo. Po Kristu Gospodinu našemu. Amen.', 'daily_life', ARRAY['jelo','blagoslov'], 'Tradicionalna', true),

    -- hard_times
    ('Molitva u teškim trenucima', E'Gospodine, Ti si moja utvrda i zaklon. U ovom teškom trenutku predajem Ti sve svoje brige i strahove. Znam da si uvijek uz mene, i da me nikada nećeš napustiti. Daj mi hrabrosti, strpljivosti i vjere da izdržim ovu kušnju. Po Kristu Gospodinu našemu. Amen.', 'hard_times', ARRAY['kušnja','vjera','hrabrost'], 'Tradicionalna', true),
    ('Molitva za mir u srcu', E'Gospodine, Bože mira, podaj mi svoj mir koji svijet ne može dati. Smiri moje nemirno srce i upravi moje misli k Tebi. Neka Tvoja prisutnost bude moja utjeha u svakom trenutku. Amen.', 'hard_times', ARRAY['mir','srce','utjeha'], 'Tradicionalna', true),

    -- marriage
    ('Molitva za brak', E'Gospodine, blagoslovi naš brak. Daj nam strpljivost u nesporazumima, nježnost u svakodnevici i snagu u kušnjama. Neka naša ljubav raste u Tvojoj milosti svakim danom. Čuvaj naš dom i učini ga mjestom mira i radosti. Amen.', 'marriage', ARRAY['brak','ljubav','obitelj'], 'Tradicionalna', true),
    ('Molitva supružnika', E'Bože, koji si nas sjedinio u sakramentu braka, pomozi nam da se svaki dan iznova biramo. Nauči nas opraštati, slušati i služiti jedno drugome. Neka naš brak bude odraz Tvoje ljubavi prema Crkvi. Amen.', 'marriage', ARRAY['brak','opraštanje','sakrament'], 'Tradicionalna', true),

    -- family
    ('Molitva za obitelj', E'Sveta Obitelji Nazaretska, čuvaj našu obitelj. Blagoslovi naš dom i sve koji u njemu žive. Daj nam međusobno razumijevanje, strpljivost i ljubav. Čuvaj nas od svake opasnosti i drži nas u jedinstvu vjere. Amen.', 'family', ARRAY['obitelj','dom','zaštita'], 'Tradicionalna', true),
    ('Molitva za djecu', E'Gospodine, povjeravamo Ti našu djecu. Čuvaj ih od svakoga zla, vodi ih pravim putem i napuni njihova srca svojom ljubavlju. Daj nam mudrosti da ih odgojimo u vjeri i istini. Amen.', 'family', ARRAY['djeca','zaštita','odgoj'], 'Tradicionalna', true),

    -- by_saint
    ('Molitva sv. Franji Asiškom', E'Gospodine, učini me oruđem svoga mira: gdje je mržnja, daj da sijem ljubav; gdje je uvreda, oprost; gdje je sumnja, vjeru; gdje je očaj, nadu; gdje je tama, svjetlo; gdje je žalost, radost. Daj da ne tražim da budem tješen, nego da tješim; da budem shvaćen, nego da shvaćam; da budem ljubljen, nego da ljubim. Jer dajući primamo, opraštajući bivamo oprošteni, umirući se rađamo za vječni život. Amen.', 'by_saint', ARRAY['mir','ljubav','služenje','Franjo'], 'Sv. Franjo Asiški', true),
    ('Molitva sv. Terezi Avilskoj', E'Neka te ništa ne uznemiruje, neka te ništa ne plaši. Sve prolazi, Bog se ne mijenja. Strpljivost sve postiže. Tko ima Boga, ima sve. Samo Bog dostaje. Amen.', 'by_saint', ARRAY['mir','vjera','povjerenje','Tereza'], 'Sv. Tereza Avilska', true),

    -- novenas
    ('Devetnica Duhu Svetome — 1. dan', E'Dođi, Duše Sveti, napuni srca svojih vjernika i oganj svoje ljubavi u njima raspali. Pošalji Duha svojega i sve će biti stvoreno. I obnovit ćeš lice zemlje.\n\nBože, koji si svjetlošću Duha Svetoga poučio srca vjernika, daj nam po istome Duhu pravo misliti i njegovoj se utjesi vazda radovati. Po Kristu Gospodinu našemu. Amen.', 'novenas', ARRAY['Duh Sveti','devetnica','dar'], 'Tradicionalna', true),
    ('Devetnica Srcu Isusovu — 1. dan', E'Presladko Srce Isusovo, raspaljeno ljubavlju prema nama, napuni naša srca svetom ljubavlju prema Tebi. Isuse blagi i ponizni srcem, učini srca naša po srcu svome. Presveto Srce Isusovo, smiluj nam se! Amen.', 'novenas', ARRAY['Srce Isusovo','devetnica','ljubav'], 'Tradicionalna', true),

    -- seasonal
    ('Adventska molitva', E'Gospodine Isuse Kriste, u ovo vrijeme Došašća pripremamo naša srca za Tvoj dolazak. Otvori naše oči da Te prepoznamo u bližnjima, otvori naša srca da Te primimo s radošću. Dođi, Gospodine Isuse! Amen.', 'seasonal', ARRAY['advent','došašće','iščekivanje'], 'Tradicionalna', true),
    ('Korizmena molitva', E'Gospodine, u ovom vremenu Korizme pomozi nam da se obratimo svim srcem k Tebi. Daj nam snage za post, molitvu i dobra djela. Očisti naša srca i pripremi nas za slavlje Tvoga uskrsnuća. Amen.', 'seasonal', ARRAY['korizma','post','obraćenje'], 'Tradicionalna', true),
    ('Uskrsna molitva', E'Uskrsli Kriste, Ti si pobijedivši smrt darovao nam novi život. Ispuni nas radošću uskrsnuća i nadom vječnoga života. Aleluja! Amen.', 'seasonal', ARRAY['uskrs','radost','uskrsnuće'], 'Tradicionalna', true),

    -- healing
    ('Molitva za ozdravljenje', E'Gospodine Isuse, koji si liječio bolesne i vraćao vid slijepima, pogledaj na mene u mojoj bolesti. Ako je Tvoja volja, podari mi zdravlje tijela i duše. Bilo kako bilo, pouzdajem se u Tebe i predajem se Tvojoj svetoj volji. Amen.', 'healing', ARRAY['zdravlje','bolest','pouzdanje'], 'Tradicionalna', true),
    ('Molitva za bolesnog bližnjeg', E'Milosrdni Bože, pogledaj na svog bolesnog slugu/službenicu. Olakšaj mu/joj patnje, utješi ga/je u trpljenju i podaj mu/joj zdravlje ako je to po Tvojoj volji. Daj snage i njegovim/njezinim najbližima. Po Kristu Gospodinu našemu. Amen.', 'healing', ARRAY['bolest','bližnji','utjeha'], 'Tradicionalna', true),

    -- gratitude
    ('Molitva zahvale', E'Hvala Ti, Gospodine, za sve darove koje mi svakodnevno daješ. Za život, za zdravlje, za obitelj i prijatelje. Za vjeru koja me nosi i za ljubav koja me okružuje. Neka Ti moj cijeli život bude jedna velika zahvalnica. Amen.', 'gratitude', ARRAY['zahvalnost','darovi','život'], 'Tradicionalna', true),
    ('Te Deum — Tebe, Boga, hvalimo', E'Tebe, Boga, hvalimo, Tebe, Gospode, slavimo. Tebe, vječni Oče, sva zemlja štuje. Tebi svi anđeli, Tebi nebesa i sve vlasti, Tebi kerubini i serafini bez prestanka kliču: Svet, svet, svet Gospodin Bog Sabaot! Puna su nebesa i zemlja veličanstva slave Tvoje. Amen.', 'gratitude', ARRAY['hvala','slava','Bog'], 'Tradicionalna', true),

    -- work
    ('Molitva prije posla', E'Gospodine, blagoslovi moj današnji rad. Daj mi mudrost za ispravne odluke, strpljivost s kolegama i snagu za sve izazove. Neka moj rad bude na Tvoju slavu i na korist bližnjima. Amen.', 'work', ARRAY['posao','rad','blagoslov'], 'Tradicionalna', true),
    ('Molitva za mudrost', E'Svemogući Bože, daruj mi mudrost i razboritost. Neka me Tvoj Duh vodi u svim odlukama koje donosim. Pomozi mi razlikovati dobro od zla i izabrati put istine. Po Kristu Gospodinu našemu. Amen.', 'work', ARRAY['mudrost','odluke','vodstvo'], 'Tradicionalna', true);

  END IF;
END $$;
