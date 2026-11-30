import Foundation

// Place: Rumah (your rented house), with a repairman. Indonesian still needs the native-speaker check (spec §12.1).

extension SceneLibrary {
    static let pakKetut = Character(
        id: "pak-ketut",
        name: "Pak Ketut",
        role: "air-con repairman",
        register: .neutral,
        addressAs: ["Pak"],
        moods: [.warm, .busy],
        defaultMood: .warm,
        confused: [
            Utterance("Maaf, gimana, Kak?", gloss: "Sorry, how's that?"),
            Utterance("Rusaknya apa, ya?", gloss: "What's broken, exactly?"),
            Utterance("Hmm? Pelan-pelan, ya.", gloss: "Hmm? Slowly, please.")
        ]
    )

    static let rumahTukang = RehearsalScene(
        id: "id.rumah.tukang",
        language: "id",
        place: "Rumah",
        title: "AC rusak",
        titleEn: "The air-con man",
        setting: "It's hot and the air-con is dead. Your landlady sent Pak Ketut, who is at the gate with his toolbox.",
        level: .getBy,
        accent: .kunyit,
        symbol: "wrench.and.screwdriver.fill",
        character: pakKetut,
        goalSummary: "Say what's wrong and since when, ask the price, and agree when he'll come back with the part.",
        goals: [
            GoalFlag(id: "problem", label: "Say what's wrong"),
            GoalFlag(id: "since", label: "Say since when"),
            GoalFlag(id: "price", label: "Ask the price"),
            GoalFlag(id: "time", label: "Agree a time")
        ],
        warmUps: [
            WarmUp(title: "Things break · rusak, mati", lessonID: "14.1"),
            WarmUp(title: "Getting it fixed · tukang", lessonID: "14.2")
        ],
        culture: [
            "A tukang often comes the same day. Offering a glass of water or a coffee while they work is a kind touch.",
            "Agree the price before the work starts. Ongkos is the labour; spare parts (sparepart) are usually extra."
        ],
        slots: [.name],
        entry: "t1",
        nodes: [
            SceneNode(
                id: "t1",
                them: Utterance("Permisi, saya Ketut, tukang AC. AC-nya kenapa?", casual: "Permisi. AC-nya kenapa, Kak?",
                                gloss: "Excuse me, I'm Ketut, the air-con man. What's wrong with it?",
                                chips: "AC-nya/O kenapa/Q"),
                variants: [.busy: Utterance("Permisi. AC-nya kenapa?", gloss: "Excuse me. What's up with the air-con?")],
                replies: [
                    .natural("AC-nya mati, Pak. Tidak dingin.", "It's dead. It's not cold.",
                             accept: ["ac-nya mati tidak dingin", "acnya mati", "ac-nya mati", "tidak dingin"],
                             sets: ["problem"], next: "t2", chips: "AC-nya/O mati/D Pak/X Tidak/N dingin/D"),
                    .natural("AC-nya rusak, Pak. Bocor juga.", "It's broken, and it leaks too.",
                             accept: ["ac-nya rusak bocor juga", "ac-nya rusak", "acnya rusak", "rusak dan bocor"],
                             sets: ["problem"], next: "t2", chips: "AC-nya/O rusak/D Pak/X Bocor/D juga/X"),
                    .understood("AC tidak.", "Air-con no.", sets: ["problem"], next: "t2",
                                coach: "He gets it, just. Name the problem: AC-nya mati (dead) or AC-nya rusak (broken)."),
                    .missed("AC-nya sakit, Pak.", "The air-con is ill.",
                            reaction: Utterance("Hehe, sakit? Rusak, ya, maksudnya?", gloss: "Heh, ill? Broken, you mean?"),
                            coach: "sakit is for people. Things are rusak (broken) or mati (dead, off)."),
                    .missed("Saya dingin, Pak.", "I'm cold.",
                            reaction: Utterance("Dingin? Lho, AC-nya bagus, dong?", gloss: "Cold? So the air-con's working, then?"),
                            coach: "That says you're cold. Say the AC isn't: Tidak dingin, or AC-nya mati.")
                ]
            ),
            SceneNode(
                id: "t2",
                them: Utterance("Sudah dari kapan?", casual: "Dari kapan rusaknya?",
                                gloss: "Since when?", chips: "Sudah/T dari/L kapan/Q"),
                replies: [
                    .natural("Dari kemarin, Pak.", "Since yesterday.",
                             accept: ["dari kemarin", "sejak kemarin", "kemarin"],
                             sets: ["since"], next: "t3", chips: "Dari/L kemarin/T Pak/X"),
                    .natural("Sudah tiga hari, Pak.", "Three days now.",
                             accept: ["sudah tiga hari", "tiga hari", "udah tiga hari"],
                             sets: ["since"], next: "t3", chips: "Sudah/T tiga_hari/T Pak/X"),
                    .missed("Besok, Pak.", "Tomorrow.",
                            reaction: Utterance("Besok? Rusaknya mulai kapan, maksud saya.", gloss: "Tomorrow? I mean when did it break?"),
                            coach: "besok is tomorrow. He wants the past: Dari kemarin, or Sudah tiga hari."),
                    .missed("Kapan bisa, Pak?", "When can you?",
                            reaction: Utterance("Saya sudah di sini, hehe. Rusaknya dari kapan?", gloss: "I'm already here, heh. Since when has it been broken?"),
                            coach: "He's asking how long it's been broken: Dari kemarin.")
                ]
            ),
            SceneNode(
                id: "t3",
                narration: "He opens the unit, pokes around, and sighs.",
                them: Utterance("Kapasitornya rusak. Harus ganti.", casual: "Harus ganti kapasitor.",
                                gloss: "The capacitor's broken. It needs replacing.",
                                chips: "Kapasitornya/O rusak/D Harus/H ganti/V"),
                replies: [
                    .natural("Berapa ongkosnya, Pak?", "How much will it cost?",
                             accept: ["berapa ongkosnya", "ongkosnya berapa", "berapa"],
                             sets: ["price"], next: "t4", chips: "Berapa/Q ongkosnya/O Pak/X"),
                    .natural("Oke. Semuanya berapa, Pak?", "OK. How much altogether?",
                             accept: ["semuanya berapa", "berapa semuanya", "oke semuanya berapa"],
                             sets: ["price"], next: "t4", chips: "Semuanya/S berapa/Q Pak/X"),
                    .missed("Bisa diperbaiki besok?", "Can it be fixed tomorrow?",
                            reaction: Utterance("Bisa. Tapi harga dulu, ya?", gloss: "Sure. But the price first, OK?"),
                            coach: "Fine question, but agree the price first: Berapa ongkosnya, Pak?"),
                    .missed("Kapasitornya senang?", "Is the capacitor happy?",
                            reaction: Utterance("Hehe, tidak senang. Rusak!", gloss: "Heh, not happy. Broken!"),
                            coach: "Ask what it costs: Berapa ongkosnya?")
                ]
            ),
            SceneNode(
                id: "t4",
                them: Utterance("Kapasitor dua ratus ribu, ongkos seratus ribu. Jadi tiga ratus ribu.",
                                casual: "Semuanya tiga ratus, Kak.",
                                gloss: "The part's 200,000, labour 100,000. So 300,000.",
                                chips: "Jadi/L tiga_ratus_ribu/O"),
                focus: "numbers",
                replies: [
                    .natural("Oke, Pak. Kapan bisa datang lagi?", "OK. When can you come back?",
                             accept: ["kapan bisa datang lagi", "oke kapan bisa datang", "kapan datang lagi"],
                             next: "t5", chips: "Oke/X Kapan/Q bisa/H datang/V lagi/X"),
                    .natural("Bisa kurang sedikit, Pak?", "Could it be a little less?",
                             accept: ["bisa kurang sedikit", "bisa kurang", "kurang sedikit"],
                             next: "t4b", chips: "Bisa/H kurang/D sedikit/X Pak/X"),
                    .missed("Tiga puluh ribu? Murah!", "Thirty thousand? Cheap!",
                            reaction: Utterance("Bukan, tiga ratus ribu, Kak.", gloss: "No, three hundred thousand."),
                            coach: "ratus = hundreds, puluh = tens. tiga ratus ribu is 300,000."),
                    .missed("Dua ratus ribu semuanya?", "Two hundred thousand in total?",
                            reaction: Utterance("Dua ratus itu kapasitornya. Plus ongkos seratus.", gloss: "Two hundred is the part. Plus a hundred for labour."),
                            coach: "200 for the part plus 100 labour: tiga ratus ribu in all.")
                ]
            ),
            SceneNode(
                id: "t4b",
                them: Utterance("Ya sudah, dua ratus tujuh puluh lima. Harga teman.", casual: "Dua tujuh lima, deh.",
                                gloss: "Fine, two hundred seventy-five. Friend's price.", chips: "dua_ratus_tujuh_puluh_lima/O"),
                replies: [
                    .natural("Oke, deal. Kapan bisa datang lagi?", "OK, deal. When can you come back?",
                             accept: ["kapan bisa datang lagi", "oke kapan datang lagi", "deal kapan datang lagi"],
                             next: "t5", chips: "Oke/X Kapan/Q bisa/H datang/V lagi/X"),
                    .natural("Makasih, Pak. Kapan datang lagi?", "Thanks. When will you be back?",
                             accept: ["makasih kapan datang lagi", "kapan datang lagi", "makasih pak kapan datang"],
                             next: "t5", chips: "Makasih/X Kapan/Q datang/V lagi/X"),
                    .off("Seratus ribu saja, Pak.", "Just a hundred thousand.",
                         reaction: Utterance("Waduh, kapasitornya saja dua ratus, Kak.", gloss: "Oh dear, the part alone is two hundred."),
                         coach: "He's already come down. The part costs 200,000, so this one lands as rude.")
                ]
            ),
            SceneNode(
                id: "t5",
                them: Utterance("Besok jam sepuluh pagi bisa?", casual: "Besok jam sepuluh, ya?",
                                gloss: "Is tomorrow at ten in the morning OK?", chips: "Besok/T jam_sepuluh/T pagi/T bisa/H"),
                replies: [
                    .natural("Bisa, Pak. Saya tunggu.", "That works. I'll be waiting.",
                             accept: ["bisa saya tunggu", "bisa pak", "saya tunggu"],
                             sets: ["time"], next: "t6", chips: "Bisa/H Pak/X Saya/S tunggu/V"),
                    .natural("Jam sebelas bisa, Pak?", "Could you do eleven?",
                             accept: ["jam sebelas bisa", "jam sebelas", "bisa jam sebelas"],
                             sets: ["time"], next: "t6", chips: "Jam_sebelas/T bisa/H Pak/X"),
                    .missed("Kemarin jam sepuluh.", "Yesterday at ten.",
                            reaction: Utterance("Kemarin? Sudah lewat, Kak, hehe.", gloss: "Yesterday? That's gone, heh."),
                            coach: "besok = tomorrow, kemarin = yesterday. Say Bisa, Pak, or suggest another time."),
                    .missed("Jam sepuluh malam, ya.", "Ten at night.",
                            reaction: Utterance("Malam? Waduh, saya sudah tidur. Pagi, ya?", gloss: "At night? Oh dear, I'll be asleep. Morning?"),
                            coach: "malam is night. He offered pagi (morning): Bisa, Pak.")
                ]
            ),
            SceneNode(
                id: "t6",
                them: Utterance("Siap. Kalau telat, saya kabari, ya.", gloss: "Will do. If I'm running late, I'll let you know.",
                                chips: "Kalau/L telat/D saya/S kabari/V"),
                replies: [
                    .natural("Oke, makasih, Pak.", "OK, thanks.", accept: ["oke makasih", "makasih pak"],
                             next: "end", chips: "Oke/X makasih/X Pak/X"),
                    .natural("Siap. Sampai besok, Pak.", "Great. See you tomorrow.",
                             accept: ["sampai besok", "siap sampai besok", "sampai besok pak"],
                             next: "end", chips: "Siap/X Sampai/T besok/T Pak/X"),
                    .missed("Sampai kemarin, Pak.", "Until yesterday.",
                            reaction: Utterance("Hehe, sampai besok, maksudnya?", gloss: "Heh, see you tomorrow, you mean?"),
                            coach: "Sampai besok = see you tomorrow.")
                ]
            ),
            SceneNode(
                id: "end",
                them: Utterance("Sama-sama, Kak {name}. Permisi.", gloss: "You're welcome. I'll be off.",
                                chips: "Sama-sama/X Permisi/X"),
                variants: [.busy: Utterance("Oke. Permisi, ya.", gloss: "OK. I'll be off.")]
            )
        ],
        listening: [
            ListeningCheck(question: "What's wrong with the air-con?",
                           options: ["The capacitor is broken", "It needs cleaning", "The remote is lost"],
                           answer: "The capacitor is broken"),
            ListeningCheck(question: "What did the first price come to?",
                           options: ["Rp 300.000", "Rp 30.000", "Rp 200.000"], answer: "Rp 300.000"),
            ListeningCheck(question: "When is he coming back?",
                           options: ["Tomorrow morning", "Tonight", "Next week"], answer: "Tomorrow morning")
        ]
    )
}
