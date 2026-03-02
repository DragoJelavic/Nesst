export type MysterySet = "radosna" | "zalosna" | "slavna" | "svjetla";

export interface Mystery {
  number: number;
  text: string; // the "Koji..." phrase inserted into Zdravo Marijo
  announcement: string; // full announcement read aloud
}

export interface MysterySetData {
  key: MysterySet;
  label: string;
  mysteries: Mystery[];
}

// Day → mystery set (0=Sunday, 1=Monday, ..., 6=Saturday)
export function getMysterySetForDay(day: number): MysterySet {
  const MAP: Record<number, MysterySet> = {
    0: "slavna",  // Sunday
    1: "radosna", // Monday
    2: "zalosna", // Tuesday
    3: "slavna",  // Wednesday
    4: "svjetla", // Thursday
    5: "zalosna", // Friday
    6: "radosna", // Saturday
  };
  return MAP[day] ?? "radosna";
}

export const MYSTERY_SETS: Record<MysterySet, MysterySetData> = {
  radosna: {
    key: "radosna",
    label: "Radosna otajstva",
    mysteries: [
      { number: 1, text: "koji nam je Duha Svetoga obećao", announcement: "1. Radosno otajstvo: Navještenje anđela Gabrijela Mariji" },
      { number: 2, text: "koji se u tebi, Djevice, utjelovio", announcement: "2. Radosno otajstvo: Pohod Marije Elizabeti" },
      { number: 3, text: "koji nam je od Djevice Marije rođen bio", announcement: "3. Radosno otajstvo: Rođenje Isusovo u Betlehemu" },
      { number: 4, text: "koji nam se u hramu prikazao", announcement: "4. Radosno otajstvo: Prikazanje Isusovo u hramu" },
      { number: 5, text: "koji se u hramu između učitelja našao", announcement: "5. Radosno otajstvo: Nalaženje Isusa u hramu" },
    ],
  },
  zalosna: {
    key: "zalosna",
    label: "Žalosna otajstva",
    mysteries: [
      { number: 1, text: "koji se za nas krvlju znojio", announcement: "1. Žalosno otajstvo: Isusova molitva u Getsemanskom vrtu" },
      { number: 2, text: "koji je za nas bičevan bio", announcement: "2. Žalosno otajstvo: Bičevanje Isusovo" },
      { number: 3, text: "koji je za nas trnjem okrunjen bio", announcement: "3. Žalosno otajstvo: Krunjenje Isusovo trnjinom krunom" },
      { number: 4, text: "koji je za nas teški križ nosio", announcement: "4. Žalosno otajstvo: Isus nosi križ na Golgotu" },
      { number: 5, text: "koji je za nas raspet bio", announcement: "5. Žalosno otajstvo: Raspeće i smrt Isusova" },
    ],
  },
  slavna: {
    key: "slavna",
    label: "Slavna otajstva",
    mysteries: [
      { number: 1, text: "koji je od mrtvih uskrsnuo", announcement: "1. Slavno otajstvo: Uskrsnuće Isusovo" },
      { number: 2, text: "koji je na nebo uzašao", announcement: "2. Slavno otajstvo: Uzašašće Isusovo na nebo" },
      { number: 3, text: "koji je Duha Svetoga poslao", announcement: "3. Slavno otajstvo: Silazak Duha Svetoga na apostole" },
      { number: 4, text: "koji je tebe Djevice na nebo uzeo", announcement: "4. Slavno otajstvo: Uznesenje Blažene Djevice Marije na nebo" },
      { number: 5, text: "koji je tebe Djevice na nebu okrunio", announcement: "5. Slavno otajstvo: Krunjenje Blažene Djevice Marije" },
    ],
  },
  svjetla: {
    key: "svjetla",
    label: "Otajstva svjetla",
    mysteries: [
      { number: 1, text: "koji je na rijeci Jordanu kršten bio", announcement: "1. Otajstvo svjetla: Krštenje Isusovo na Jordanu" },
      { number: 2, text: "koji nam se na svadbi u Kani objavio", announcement: "2. Otajstvo svjetla: Čudo na svadbi u Kani Galilejskoj" },
      { number: 3, text: "koji nam je kraljevstvo Božje navijestio", announcement: "3. Otajstvo svjetla: Navještenje kraljevstva Božjega i poziv na obraćenje" },
      { number: 4, text: "koji se na gori preobrazio", announcement: "4. Otajstvo svjetla: Preobraženje Isusovo na gori Taboru" },
      { number: 5, text: "koji nam se u otajstvu euharistije darovao", announcement: "5. Otajstvo svjetla: Ustanovljenje euharistije" },
    ],
  },
};

// Fixed prayer texts
export const PRAYERS = {
  vjerovanje: `Vjerujem u Boga, Oca svemogućega, Stvoritelja neba i zemlje. I u Isusa Krista, Sina njegova jedinoga, Gospodina našega; koji je začet po Duhu Svetomu, rođen od Marije Djevice; mučen pod Poncijem Pilatom, raspet, umro i pokopan; sišao u pakao; treći dan uskrsnuo od mrtvih; uzašao na nebesa; sjedi s desne strane Boga Oca svemogućega; odande će doći suditi žive i mrtve. Vjerujem u Duha Svetoga, svetu Crkvu katoličku, općinstvo svetih, oproštenje grijeha, uskrsnuće tijela, život vječni. Amen.`,

  oceNas: `Oče naš, koji jesi na nebesima, sveti se ime Tvoje. Dođi kraljevstvo Tvoje. Budi volja Tvoja kako na nebu tako i na zemlji. Kruh naš svagdanji daj nam danas. I otpusti nam duge naše, kako i mi otpuštamo dužnicima našim. I ne uvedi nas u napast, nego izbavi nas od zla. Amen.`,

  zdravoMarijoBase: (insertion: string) =>
    `Zdravo Marijo milosti puna Gospodin s tobom, blagoslovljena ti među ženama i blagoslovljen plod utrobe tvoje Isus — ${insertion}. Sveta Marijo Majko Božja moli za nas grešnike, sada i na času smrti naše. Amen.`,

  zdravoMarijoUvod: [
    "koji neka nam umnoži vjeru",
    "koji neka nam učvrsti ufanje",
    "koji neka nam usavrši ljubav",
  ],

  slavaOcu: `Slava Ocu i Sinu i Duhu Svetomu. Kako bijaše na početku, tako i sada i vazda i u vijeke vjekova. Amen.`,

  fatima: `Moj Isuse, oprosti nam naše grijehe, očuvaj nas od paklenoga ognja, dovedi u raj sve duše, osobito one kojima je najpotrebnije tvoje milosrđe.`,

  zdravoKraljice: `Zdravo Kraljice, Majko milosrđa,\nživote, slasti i ufanje naše, zdravo!\nK tebi vapimo prognani sinovi Evine.\nK tebi uzdišemo tugujući i plačući u ovoj suznoj dolini.\nSvrni, dakle, zagovornice naša,\none svoje milostive oči na nas,\nte nam poslije ovoga progonstva pokaži Isusa,\nblagoslovljeni plod utrobe svoje.\nO blaga, o mila, o slatka Djevice Marijo!`,
};
