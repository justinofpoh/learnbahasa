import SwiftUI

extension Curriculum {
    static let unit17 = Unit(
        id: "u17",
        number: 17,
        indoTitle: "Bali",
        title: "A little Balinese",
        blurb: "Greet in Balinese, get through ceremony days, and understand Bali's names.",
        accent: .sawah,
        symbol: "leaf",
        lessons: [lesson171, lesson172, lesson173]
    )

    static let lesson171 = Lesson(
        id: "17.1",
        title: "Balinese greetings",
        subtitle: "Om Swastiastu, suksma",
        symbol: "hands.sparkles",
        steps: [
            .learn(
                "A few words go a long way",
                "Indonesian works everywhere in Bali, but a word of Balinese lights faces up. Om Swastiastu is a respectful hello, often said with palms together.",
                examples: [
                    Example("Om Swastiastu", "Hello (respectful)", note: "reply with the same"),
                    Example("Suksma", "Thank you"),
                    Example("Suksma, Bli", "Thank you, brother"),
                    Example("Om Shanti Shanti Shanti Om", "Peace (a closing blessing)")
                ]
            ),
            .pick(
                "Someone greets you with \"Om Swastiastu\". Reply:",
                ["Om Swastiastu", "Suksma", "Sama-sama"],
                answer: "Om Swastiastu",
                why: "The greeting is answered with the same words."
            ),
            .hear(
                "Suksma, Bli",
                ["Thank you, brother", "Good morning, sir", "Excuse me, brother"],
                answer: "Thank you, brother",
                why: "suksma = thank you in Balinese. Bli = older brother, for young men."
            ),
            .learn(
                "Bli, Mbok, and the yes word",
                "Bli and Mbok are the Balinese brother and sister you'll call staff and drivers. Nggih is a polite yes you'll hear a lot.",
                examples: [
                    Example("Nggih", "Yes (polite)", note: "Balinese and Javanese"),
                    Example("Bli, permisi", "Excuse me (to a young man)"),
                    Example("Mbok, suksma", "Thank you (to a woman)"),
                    Example("Rahajeng semeng", "Good morning (Balinese)")
                ]
            ),
            .pick(
                "Thank the woman at the warung in Balinese:",
                ["Suksma, Mbok", "Suksma, Bli", "Nggih, Mbok"],
                answer: "Suksma, Mbok",
                why: "Mbok for women, Bli for men. Nggih means yes."
            ),
            .arrange(
                "Thank you, brother",
                "Suksma, Bli",
                alt: ["Suksma Bli"],
                extras: ["Mbok", "Nggih"],
                why: "suksma + who you're thanking."
            ),
            .hear(
                "Rahajeng semeng",
                ["Good morning", "Good night", "Have a nice trip"],
                answer: "Good morning",
                why: "Balinese for selamat pagi."
            )
        ]
    )

    static let lesson172 = Lesson(
        id: "17.2",
        title: "Ceremony days",
        subtitle: "upacara, canang, Nyepi",
        symbol: "sparkles",
        steps: [
            .learn(
                "Ceremonies come first",
                "Bali's temple ceremonies close roads and shift plans. Nobody minds waiting, and asking politely is always welcome.",
                examples: [
                    Example("Ada upacara", "There's a ceremony"),
                    Example("Jalannya ditutup", "The road is closed"),
                    Example("Boleh lewat?", "May I pass?"),
                    Example("Sampai jam berapa?", "Until what time?")
                ]
            ),
            .pick(
                "The road is blocked by a procession. Ask the guard politely if you can get by:",
                ["Permisi, boleh lewat?", "Permisi, boleh masuk?", "Permisi, boleh tutup?"],
                answer: "Permisi, boleh lewat?",
                why: "lewat = pass by. masuk would be asking to join in."
            ),
            .hear(
                "Jalannya ditutup sampai jam dua",
                ["The road's closed until two", "The road opens at two", "Two roads are closed"],
                answer: "The road's closed until two",
                why: "ditutup = closed (by someone). sampai = until."
            ),
            .learn(
                "Offerings and the Day of Silence",
                "Canang are the small palm-leaf offerings on steps and pavements: walk around them. On Nyepi the whole island stays home, lights off, for a day.",
                examples: [
                    Example("Hati-hati, ada canang", "Careful, there's an offering"),
                    Example("Besok Nyepi", "Tomorrow is the Day of Silence"),
                    Example("Tidak boleh keluar", "You can't go out"),
                    Example("Selamat hari raya Galungan", "Happy Galungan", note: "a big holiday every 210 days")
                ]
            ),
            .pick(
                "A neighbour warns you \"Besok Nyepi.\" That means tomorrow you should:",
                ["Stay home, quietly", "Go to the beach early", "Bring an offering to work"],
                answer: "Stay home, quietly",
                why: "Nyepi is the Day of Silence. No going out, no lights, no noise."
            ),
            .arrange(
                "Careful, there's an offering",
                "Hati-hati, ada canang",
                alt: ["Hati-hati ada canang"],
                extras: ["tidak", "jalan"],
                why: "ada = there is. canang = the little offering."
            ),
            .hear(
                "Selamat hari raya Galungan",
                ["Happy Galungan", "Galungan is cancelled", "Welcome to Galungan"],
                answer: "Happy Galungan",
                why: "selamat hari raya = happy holiday."
            )
        ]
    )

    static let lesson173 = Lesson(
        id: "17.3",
        title: "Names and family",
        subtitle: "Wayan, Made, Nyoman, Ketut",
        symbol: "person.3",
        steps: [
            .learn(
                "Names by birth order",
                "Most Balinese first names say where you come in the family: first, second, third, fourth. After the fourth, it starts again.",
                examples: [
                    Example("Wayan, Putu, Gede", "first child"),
                    Example("Made, Kadek", "second child"),
                    Example("Nyoman, Komang", "third child"),
                    Example("Ketut", "fourth child")
                ]
            ),
            .pick(
                "You meet a Ketut. They are most likely:",
                ["The fourth child", "The oldest child", "An only child"],
                answer: "The fourth child",
                why: "Ketut is the fourth name in the cycle."
            ),
            .learn(
                "Family words",
                "kakak is an older sibling and adik a younger one, for brothers and sisters alike. People will ask about your family early and warmly.",
                pattern: "Saya/S anak/O pertama/D",
                examples: [
                    Example("Saya anak pertama", "I'm the eldest child"),
                    Example("Punya adik?", "Do you have younger siblings?"),
                    Example("Kakak saya tinggal di Jakarta", "My older sibling lives in Jakarta"),
                    Example("Orang tua saya di Kanada", "My parents are in Canada")
                ]
            ),
            .hear(
                "Kamu anak ke berapa?",
                ["Where do you come in your family?", "How many children do you have?", "How old are your children?"],
                answer: "Where do you come in your family?",
                why: "anak ke berapa = which child (first, second…) are you."
            ),
            .arrange(
                "I'm the eldest child",
                "Saya anak pertama",
                extras: ["kedua", "adik"],
                why: "pertama = first. kedua would be second."
            ),
            .pick(
                "Ask if they have younger brothers or sisters:",
                ["Punya adik?", "Punya kakak?", "Punya anak?"],
                answer: "Punya adik?",
                why: "adik = younger sibling. kakak = older; anak = child."
            ),
            .arrange(
                "My parents are in Canada",
                "Orang tua saya di Kanada",
                extras: ["adik", "ke"],
                why: "orang tua = parents (literally \"old people\"). di = in."
            )
        ]
    )
}
