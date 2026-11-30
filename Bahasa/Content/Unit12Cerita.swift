import SwiftUI

extension Curriculum {
    static let unit12 = Unit(
        id: "u12",
        number: 12,
        indoTitle: "Cerita",
        title: "Stories and feelings",
        blurb: "Say what happened, how you felt about it, and what you think.",
        accent: .kopi,
        symbol: "text.bubble",
        lessons: [lesson121, lesson122, lesson123]
    )

    static let lesson121 = Lesson(
        id: "12.1",
        title: "What happened",
        subtitle: "kemarin, terus, ternyata",
        symbol: "clock.arrow.circlepath",
        steps: [
            .learn(
                "Telling it in order",
                "Stories never change the verb. Set the time once (tadi, kemarin, minggu lalu), then chain what happened with terus or habis itu.",
                pattern: "Kemarin/T saya/S ke/V pantai/O",
                examples: [
                    Example("Kemarin saya ke pantai", "Yesterday I went to the beach"),
                    Example("Tadi pagi saya jatuh dari motor", "This morning I fell off my bike"),
                    Example("Terus saya ke apotek", "Then I went to the pharmacy"),
                    Example("Minggu lalu kami ke Ubud", "Last week we went to Ubud", note: "lalu = ago, last")
                ]
            ),
            .pick(
                "\"Last week we went to Ubud.\" Pick:",
                ["Minggu lalu kami ke Ubud", "Minggu depan kami ke Ubud", "Kami minggu ke Ubud lalu"],
                answer: "Minggu lalu kami ke Ubud",
                why: "minggu lalu = last week. minggu depan would be next week."
            ),
            .arrange(
                "Yesterday I went to the beach",
                "Kemarin saya ke pantai",
                alt: ["Saya ke pantai kemarin"],
                extras: ["besok", "dari"],
                why: "kemarin sets the time; ke pantai needs no verb for \"went\"."
            ),
            .learn(
                "ternyata: it turned out",
                "ternyata brings in the twist, what you found out. untung (luckily) and sayang (what a shame) colour the ending.",
                examples: [
                    Example("Ternyata tokonya tutup", "It turned out the shop was closed"),
                    Example("Saya kira mahal, ternyata murah", "I thought it'd be expensive, but it was cheap", note: "kira = think (wrongly)"),
                    Example("Untung ada bengkel dekat", "Luckily there was a mechanic nearby"),
                    Example("Sayang, hujan", "Shame, it rained")
                ]
            ),
            .hear(
                "Ternyata tokonya tutup",
                ["It turned out the shop was closed", "The shop closes soon", "Luckily the shop was open"],
                answer: "It turned out the shop was closed",
                why: "ternyata = it turned out. tutup = closed."
            ),
            .pick(
                "Your friend tells a wild story. Show you're surprised:",
                ["Masa sih?", "Terus kenapa?", "Sama-sama"],
                answer: "Masa sih?",
                why: "Masa sih? = Really? No way! Friendly disbelief that keeps the story going."
            ),
            .arrange(
                "I thought it'd be expensive, but it was cheap",
                "Saya kira mahal, ternyata murah",
                alt: ["Saya kira mahal ternyata murah"],
                extras: ["tapi", "karena"],
                why: "kira sets up the wrong guess; ternyata delivers the surprise."
            ),
            .hear(
                "Tadi pagi saya jatuh dari motor",
                ["This morning I fell off my bike", "Tomorrow I'll ride my bike", "I fell asleep this morning"],
                answer: "This morning I fell off my bike",
                why: "tadi pagi = earlier this morning. jatuh = to fall."
            ),
            .pick(
                "\"Luckily there was a mechanic nearby.\" Say:",
                ["Untung ada bengkel dekat", "Sayang ada bengkel dekat", "Untung ada bengkel jauh"],
                answer: "Untung ada bengkel dekat",
                why: "untung = luckily. sayang = what a shame; jauh = far."
            )
        ]
    )

    static let lesson122 = Lesson(
        id: "12.2",
        title: "How you feel",
        subtitle: "senang, kangen, kaget, malu",
        symbol: "face.smiling",
        steps: [
            .learn(
                "Feelings are describers",
                "Say Saya + the feeling. No \"am\", and no \"feel\" either: merasa exists but sounds formal.",
                pattern: "Saya/S senang/D sekali/X",
                examples: [
                    Example("Saya senang sekali", "I'm really happy"),
                    Example("Dia lagi sedih", "She's sad at the moment"),
                    Example("Aku capek banget", "I'm so tired", note: "casual"),
                    Example("Saya bosan", "I'm bored")
                ]
            ),
            .pick(
                "The ceremony has run for three hours. You whisper:",
                ["Saya bosan", "Saya bisa", "Saya basah"],
                answer: "Saya bosan",
                why: "bosan = bored. bisa = can; basah = wet."
            ),
            .learn(
                "kangen: missing someone",
                "kangen (or the more poetic rindu) is to miss someone or something. You'll say it about home food a lot.",
                examples: [
                    Example("Saya kangen keluarga", "I miss my family"),
                    Example("Kangen masakan Ibu", "I miss Mum's cooking"),
                    Example("Kangen, ya?", "You miss it, huh?"),
                    Example("Aku kangen kamu", "I miss you")
                ]
            ),
            .arrange(
                "I miss my family",
                "Saya kangen keluarga",
                alt: ["Saya rindu keluarga"],
                extras: ["rindu", "senang"],
                why: "kangen + who you miss. No \"my\" needed when it's obvious."
            ),
            .learn(
                "Fright, fear and worry",
                "kaget is a sudden fright, takut is fear of something, khawatir is worry, and malu covers both shy and embarrassed.",
                examples: [
                    Example("Aduh, kaget!", "Oh, you scared me!"),
                    Example("Saya takut anjing", "I'm scared of dogs"),
                    Example("Jangan khawatir", "Don't worry"),
                    Example("Saya malu", "I'm embarrassed")
                ]
            ),
            .hear(
                "Saya takut anjing",
                ["I'm scared of dogs", "I like dogs", "My dog is scared"],
                answer: "I'm scared of dogs",
                why: "takut + what scares you. anjing = dog."
            ),
            .pick(
                "A dog barks right behind you. You jump and say:",
                ["Aduh, kaget!", "Aduh, kangen!", "Aduh, bosan!"],
                answer: "Aduh, kaget!",
                why: "kaget = startled. The other two are missing someone and bored."
            ),
            .arrange(
                "Don't worry, I'm fine",
                "Jangan khawatir, saya baik-baik saja",
                alt: ["Jangan khawatir saya baik-baik saja"],
                extras: ["takut", "tidak"],
                why: "jangan khawatir = don't worry. baik-baik saja = all fine."
            ),
            .pick(
                "Someone laughs kindly at your accent. Say:",
                ["Aduh, saya malu", "Aduh, saya marah", "Aduh, saya lapar"],
                answer: "Aduh, saya malu",
                why: "malu = embarrassed or shy. marah = angry; lapar = hungry."
            )
        ]
    )

    static let lesson123 = Lesson(
        id: "12.3",
        title: "What you think",
        subtitle: "menurut saya, kayaknya, setuju",
        symbol: "lightbulb",
        steps: [
            .learn(
                "Giving your view",
                "menurut saya (in my view) opens an opinion. kayaknya (seems like) softens it, and Indonesians soften a lot.",
                pattern: "Menurut/X saya/S ini/S lebih/D enak/D",
                examples: [
                    Example("Menurut saya, ini lebih enak", "I think this one's tastier"),
                    Example("Kayaknya mau hujan", "Looks like it's going to rain"),
                    Example("Saya rasa dia benar", "I think he's right"),
                    Example("Gimana menurutmu?", "What do you think?")
                ]
            ),
            .pick(
                "Ask a friend what they think:",
                ["Gimana menurutmu?", "Gimana kabarmu?", "Di mana menurutmu?"],
                answer: "Gimana menurutmu?",
                why: "menurutmu = in your view. Gimana kabarmu? asks how they are."
            ),
            .hear(
                "Kayaknya mau hujan",
                ["Looks like it's going to rain", "It rained a lot", "I'd like some rain"],
                answer: "Looks like it's going to rain",
                why: "kayaknya = it seems. mau here means \"about to\", not \"want\"."
            ),
            .learn(
                "Agreeing, and not quite",
                "A flat no sounds harsh. kurang (not quite) and iya sih, tapi… (yeah, but…) let you disagree and stay friends.",
                examples: [
                    Example("Setuju!", "Agreed!"),
                    Example("Betul juga", "Good point"),
                    Example("Saya kurang setuju", "I don't quite agree"),
                    Example("Iya sih, tapi agak jauh", "True, but it's a bit far")
                ]
            ),
            .pick(
                "You disagree, but want to stay polite:",
                ["Saya kurang setuju", "Saya tidak setuju sama sekali", "Kamu salah"],
                answer: "Saya kurang setuju",
                why: "kurang setuju = not quite agree. The other two would land as blunt."
            ),
            .arrange(
                "In my view, this one is tastier",
                "Menurut saya, ini lebih enak",
                alt: ["Menurut saya ini lebih enak"],
                extras: ["paling", "kurang"],
                why: "lebih = more. menurut saya can open or close the sentence."
            ),
            .hear(
                "Betul juga",
                ["Good point", "That's wrong", "I'm not sure"],
                answer: "Good point",
                why: "betul = right, juga = too. Said when someone makes a fair point."
            ),
            .arrange(
                "Agreed, but it's a bit expensive",
                "Setuju, tapi agak mahal",
                alt: ["Setuju tapi agak mahal"],
                extras: ["karena", "murah"],
                why: "agak = a bit. tapi keeps it friendly."
            )
        ]
    )
}
