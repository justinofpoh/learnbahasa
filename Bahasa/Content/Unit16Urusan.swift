import SwiftUI

extension Curriculum {
    static let unit16 = Unit(
        id: "u16",
        number: 16,
        indoTitle: "Urusan",
        title: "Errands",
        blurb: "Top up your phone, fill the tank, pay for parking, and sort out money.",
        accent: .laut,
        symbol: "bag",
        lessons: [lesson161, lesson162, lesson163]
    )

    static let lesson161 = Lesson(
        id: "16.1",
        title: "Phone and data",
        subtitle: "pulsa, kuota, isi ulang",
        symbol: "simcard",
        steps: [
            .learn(
                "pulsa and kuota",
                "pulsa is phone credit; kuota is your data allowance. Any minimarket or phone stall can top you up: just give your number.",
                pattern: "Saya/S mau/H beli/V kuota/O",
                examples: [
                    Example("Saya mau beli kuota", "I'd like to buy some data"),
                    Example("Kuota saya habis", "My data has run out"),
                    Example("Isi ulang pulsa lima puluh ribu", "Top up 50,000 credit"),
                    Example("Paket yang tiga puluh hari", "The 30-day package")
                ]
            ),
            .pick(
                "Your data has run out. Tell the shop:",
                ["Kuota saya habis", "Kuota saya mati", "Kuota saya tutup"],
                answer: "Kuota saya habis",
                why: "habis = used up, all gone. mati is for things that stop working."
            ),
            .arrange(
                "I'd like to buy some data",
                "Saya mau beli kuota",
                alt: ["Mau beli kuota"],
                extras: ["pulsa", "jual"],
                why: "mau beli = would like to buy. jual is to sell."
            ),
            .learn(
                "Giving your number",
                "Numbers are read digit by digit. Zero is nol, and people often group the digits in fours.",
                examples: [
                    Example("Nomornya berapa?", "What's the number?"),
                    Example("Nol delapan satu dua…", "Zero eight one two…"),
                    Example("Sudah masuk?", "Has it come through?"),
                    Example("Sudah, makasih", "Yes, it has, thanks")
                ]
            ),
            .hear(
                "Kuotanya sudah masuk?",
                ["Has the data come through?", "Is the data expensive?", "Do you need more data?"],
                answer: "Has the data come through?",
                why: "masuk = come in, arrive. The shop checks your top-up worked."
            ),
            .pick(
                "The seller asks for your number. They mean:",
                ["Nomornya berapa?", "Namanya siapa?", "Alamatnya di mana?"],
                answer: "Nomornya berapa?",
                why: "nomor = number. berapa asks for any number, not just prices."
            ),
            .hear(
                "Paket yang tiga puluh hari",
                ["The 30-day package", "Thirty packages", "Three days, thirty thousand"],
                answer: "The 30-day package",
                why: "paket = package, plan. yang = the one that."
            ),
            .arrange(
                "Top up 50,000 credit",
                "Isi ulang pulsa lima puluh ribu",
                alt: ["Isi pulsa lima puluh ribu"],
                extras: ["seratus", "kuota"],
                why: "isi ulang = refill. The amount goes last."
            )
        ]
    )

    static let lesson162 = Lesson(
        id: "16.2",
        title: "Petrol and parking",
        subtitle: "bensin, full, tukang parkir",
        symbol: "fuelpump",
        steps: [
            .learn(
                "At the pump",
                "Attendants fill up for you. Say the fuel and either full or an amount. Pertalite is the everyday cheaper petrol; Pertamax is the higher grade.",
                pattern: "Pertalite/O full/D ya/X",
                examples: [
                    Example("Pertalite, full, ya", "Pertalite, fill it up"),
                    Example("Isi lima puluh ribu", "Put in 50,000"),
                    Example("Mulai dari nol, ya", "Starting from zero", note: "attendants say this to show the pump starts at zero"),
                    Example("Bayar pakai QRIS bisa?", "Can I pay by QRIS?")
                ]
            ),
            .pick(
                "Fill the tank right up:",
                ["Full, ya", "Habis, ya", "Kosong, ya"],
                answer: "Full, ya",
                why: "full is borrowed from English. kosong means empty."
            ),
            .hear(
                "Mulai dari nol, ya",
                ["Starting from zero", "There's no petrol", "It's free"],
                answer: "Starting from zero",
                why: "The attendant shows the meter starts at 0, so you only pay for what goes in."
            ),
            .arrange(
                "Put in 50,000",
                "Isi lima puluh ribu",
                extras: ["ratus", "full"],
                why: "isi = fill. lima puluh ribu = 50,000."
            ),
            .learn(
                "Parking",
                "Almost every shop has a tukang parkir in a vest who waves you out. The fee is small: two thousand for a scooter is normal.",
                examples: [
                    Example("Parkir di sini boleh?", "Can I park here?"),
                    Example("Berapa parkirnya?", "How much is parking?"),
                    Example("Dua ribu", "Two thousand"),
                    Example("Makasih, Pak", "Thanks, sir", note: "hand it over as you leave")
                ]
            ),
            .pick(
                "Ask if you can park here:",
                ["Parkir di sini boleh?", "Parkir di mana sini?", "Boleh sini parkir saya?"],
                answer: "Parkir di sini boleh?",
                why: "Statement + boleh? asks permission. di sini = here."
            ),
            .hear(
                "Parkirnya dua ribu",
                ["Parking is two thousand", "Park for two hours", "Two parking spaces"],
                answer: "Parking is two thousand",
                why: "dua ribu = 2,000 rupiah. Keep small notes handy."
            ),
            .pick(
                "The pump attendant asks \"Pertalite atau Pertamax?\" You want the cheaper one:",
                ["Pertalite, ya", "Pertamax, ya", "Dua-duanya, ya"],
                answer: "Pertalite, ya",
                why: "Pertalite is the cheaper everyday grade. Dua-duanya = both."
            )
        ]
    )

    static let lesson163 = Lesson(
        id: "16.3",
        title: "Money",
        subtitle: "ATM, transfer, uang kecil",
        symbol: "banknote",
        steps: [
            .learn(
                "Cash and transfers",
                "Small shops love exact money and small notes. For bigger amounts, people transfer or scan QRIS.",
                examples: [
                    Example("ATM terdekat di mana?", "Where's the nearest ATM?"),
                    Example("Ada uang kecil?", "Do you have small change?"),
                    Example("Bisa transfer?", "Can I pay by bank transfer?"),
                    Example("Uangnya pas, ya", "It's the exact amount")
                ]
            ),
            .pick(
                "You only have a 100,000 note for a 10,000 snack. Ask:",
                ["Ada kembalian?", "Ada uang besar?", "Ada ATM kecil?"],
                answer: "Ada kembalian?",
                why: "kembalian = change. Sellers often ask you the same: Ada uang kecil?"
            ),
            .arrange(
                "Where's the nearest ATM?",
                "ATM terdekat di mana?",
                alt: ["Di mana ATM terdekat?"],
                extras: ["jauh", "apa"],
                why: "terdekat = nearest. The question word sits at the end."
            ),
            .hear(
                "Ada uang kecil?",
                ["Do you have small change?", "Is it cheap?", "Is there a small bag?"],
                answer: "Do you have small change?",
                why: "uang kecil = small notes or coins. Very common at markets and warungs."
            ),
            .learn(
                "When the change is wrong",
                "Stay gentle: a soft maaf and the numbers usually fix it straight away.",
                examples: [
                    Example("Maaf, kembaliannya kurang", "Sorry, the change is short"),
                    Example("Saya kasih seratus ribu", "I gave you a hundred thousand"),
                    Example("Oh iya, maaf!", "Oh right, sorry!"),
                    Example("Tukar uang di mana?", "Where can I change money?")
                ]
            ),
            .pick(
                "Your change is short. Say gently:",
                ["Maaf, kembaliannya kurang", "Kembaliannya salah, kamu bohong", "Uang saya hilang"],
                answer: "Maaf, kembaliannya kurang",
                why: "kurang = not enough. Accusing someone of lying (bohong) would sour it fast."
            ),
            .arrange(
                "I gave you a hundred thousand",
                "Saya kasih seratus ribu",
                alt: ["Saya kasih seratus ribu, ya"],
                extras: ["dua", "terima"],
                why: "kasih = give (casual for memberi). seratus ribu = 100,000."
            ),
            .hear(
                "Bisa transfer?",
                ["Can I pay by bank transfer?", "Can you translate?", "Can I take it?"],
                answer: "Can I pay by bank transfer?",
                why: "transfer is borrowed from English and used daily."
            )
        ]
    )
}
