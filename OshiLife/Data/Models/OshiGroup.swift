import Foundation

struct OshiMember: Codable, Equatable, Hashable, Identifiable, Sendable {
    let id: String
    let name: String
    let color: OshiColor?

    init(
        id: String = UUID().uuidString,
        name: String,
        color: OshiColor? = nil
    ) {
        self.id = id
        self.name = name
        self.color = color
    }
}

struct OshiGroup: Codable, Equatable, Hashable, Identifiable, Sendable {
    let id: String
    let name: String
    let agency: String?
    let accentHint: OshiColor?
    let isPreset: Bool
    let iconAssetName: String?
    let members: [OshiMember]

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case agency
        case accentHint
        case isPreset
        case iconAssetName
        case members
    }

    init(
        id: String = UUID().uuidString,
        name: String,
        agency: String? = nil,
        accentHint: OshiColor? = nil,
        isPreset: Bool = false,
        iconAssetName: String? = nil,
        members: [OshiMember] = []
    ) {
        self.id = id
        self.name = name
        self.agency = agency
        self.accentHint = accentHint
        self.isPreset = isPreset
        self.iconAssetName = iconAssetName
        self.members = members
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        agency = try container.decodeIfPresent(String.self, forKey: .agency)
        accentHint = try container.decodeIfPresent(OshiColor.self, forKey: .accentHint)
        isPreset = try container.decodeIfPresent(Bool.self, forKey: .isPreset) ?? false
        iconAssetName = try container.decodeIfPresent(String.self, forKey: .iconAssetName)
        members = try container.decodeIfPresent([OshiMember].self, forKey: .members) ?? []
    }

    static let heroinesAgency = "HEROINES"

    static let heroinesPresets: [OshiGroup] = [
        OshiGroup(
            id: "heroines.ilife",
            name: "iLiFE!",
            agency: heroinesAgency,
            accentHint: .pink,
            isPreset: true,
            iconAssetName: "oshi_group_ilife",
            members: [
                OshiMember(id: "heroines.ilife.konoka_riri", name: "心花りり", color: .red),
                OshiMember(id: "heroines.ilife.ice", name: "あいす", color: .white),
                OshiMember(id: "heroines.ilife.fukumaru_usa", name: "福丸うさ", color: .yellow),
                OshiMember(id: "heroines.ilife.wakaba_noa", name: "若葉のあ", color: .green),
                OshiMember(id: "heroines.ilife.sonata_karen", name: "空詩かれん", color: .blue),
                OshiMember(id: "heroines.ilife.kohane_mini", name: "虹羽みに", color: .aqua),
                OshiMember(id: "heroines.ilife.sumire_miki", name: "純嶺みき", color: .purple),
                OshiMember(id: "heroines.ilife.koguma_mamu", name: "小熊まむ", color: .orange),
                OshiMember(id: "heroines.ilife.mamori_mew", name: "真守みゅう", color: .pink),
            ]
        ),
        OshiGroup(
            id: "heroines.nonfic",
            name: "のんふぃく！",
            agency: heroinesAgency,
            accentHint: .aqua,
            isPreset: true,
            iconAssetName: "oshi_group_nonfic",
            members: [
                OshiMember(id: "heroines.nonfic.konose_haruka", name: "恋星はるか", color: .pink),
                OshiMember(id: "heroines.nonfic.minase_piano", name: "水瀬ぴあの", color: .aqua),
                OshiMember(id: "heroines.nonfic.nagatsuki_touka", name: "永月十華", color: .yellow),
                OshiMember(id: "heroines.nonfic.aqua_marin", name: "海まりん", color: .green),
                OshiMember(id: "heroines.nonfic.colne", name: "こるね", color: .red),
                OshiMember(id: "heroines.nonfic.miori_niina", name: "澪織にいな", color: .blue),
                OshiMember(id: "heroines.nonfic.kouzuki_amu", name: "香月あむ", color: .purple),
                OshiMember(id: "heroines.nonfic.koeda_cocoa", name: "小枝ここあ", color: .orange),
                OshiMember(id: "heroines.nonfic.satou_milk", name: "砂糖みるく", color: .white),
            ]
        ),
        OshiGroup(
            id: "heroines.yoruami",
            name: "夜光性アミューズ",
            agency: heroinesAgency,
            accentHint: .purple,
            isPreset: true,
            iconAssetName: "oshi_group_yoruami",
            members: [
                OshiMember(id: "heroines.yoruami.mipotapota", name: "みぽたぽた", color: .aqua),
                OshiMember(id: "heroines.yoruami.hakuu_coai", name: "白空こあい", color: .white),
                OshiMember(id: "heroines.yoruami.futeko", name: "ふてこ", color: .purple),
                OshiMember(id: "heroines.yoruami.nukutani_rina", name: "炎谷莉奈", color: .red),
                OshiMember(id: "heroines.yoruami.minamo_shuru", name: "水萌しゅる", color: .pink),
                OshiMember(id: "heroines.yoruami.kotone_furiru", name: "琴音ふりる", color: .yellow),
                OshiMember(id: "heroines.yoruami.inori_maria", name: "月祈まりあ", color: .green),
                OshiMember(id: "heroines.yoruami.kokoro_kyun", name: "心恋きゅん", color: .pink),
            ]
        ),
        OshiGroup(
            id: "heroines.tenrin",
            name: "TENRIN",
            agency: heroinesAgency,
            accentHint: .red,
            isPreset: true,
            iconAssetName: "oshi_group_tenrin",
            members: [
                OshiMember(id: "heroines.tenrin.no_more_chacha", name: "のもあちゃちゃ", color: .red),
                OshiMember(id: "heroines.tenrin.shirasu_ayan", name: "白洲あやん", color: .white),
                OshiMember(id: "heroines.tenrin.nanase_nico", name: "七瀬にこ", color: .purple),
                OshiMember(id: "heroines.tenrin.lenge_urara", name: "蓮花うらら", color: .pink),
                OshiMember(id: "heroines.tenrin.kasumi_ageha", name: "霞あげは", color: .blue),
                OshiMember(id: "heroines.tenrin.amane_yua", name: "甘音ゆあ", color: .yellow),
                OshiMember(id: "heroines.tenrin.tokino_now", name: "刻乃なう", color: .aqua),
                OshiMember(id: "heroines.tenrin.otose_alto", name: "音瀬歩兎", color: .green),
            ]
        ),
        OshiGroup(
            id: "heroines.icol",
            name: "i-COL",
            agency: heroinesAgency,
            accentHint: .blue,
            isPreset: true,
            iconAssetName: "oshi_group_icol",
            members: [
                OshiMember(id: "heroines.icol.ice", name: "あいす", color: .blue),
                OshiMember(id: "heroines.icol.colne", name: "こるね", color: .red),
            ]
        ),
        OshiGroup(
            id: "heroines.adamlilith",
            name: "AdamLilith",
            agency: heroinesAgency,
            accentHint: .purple,
            isPreset: true,
            iconAssetName: "oshi_group_adamlilith",
            members: [
                OshiMember(id: "heroines.adamlilith.yayoi_yamu", name: "夜宵やむ", color: .purple),
                OshiMember(id: "heroines.adamlilith.miki_ray", name: "三木零", color: .blue),
                OshiMember(id: "heroines.adamlilith.miyako_yuna", name: "都ユナ", color: .white),
                OshiMember(id: "heroines.adamlilith.otoha_rizu", name: "響羽リズ", color: .red),
            ]
        ),
        OshiGroup(
            id: "heroines.giltygilty",
            name: "GILTY × GILTY",
            agency: heroinesAgency,
            accentHint: .red,
            isPreset: true,
            iconAssetName: "oshi_group_giltygilty",
            members: [
                OshiMember(id: "heroines.giltygilty.aoi_kanau", name: "蒼井叶", color: nil),
                OshiMember(id: "heroines.giltygilty.shirayuki_himeno", name: "白雪姫乃", color: nil),
                OshiMember(id: "heroines.giltygilty.konoka_riri", name: "心花りり", color: nil),
                OshiMember(id: "heroines.giltygilty.konose_haruka", name: "恋星はるか", color: nil),
                OshiMember(id: "heroines.giltygilty.hakuu_coai", name: "白空こあい", color: nil),
            ]
        ),
        OshiGroup(
            id: "heroines.zuttomotto",
            name: "ZUTTOMOTTO",
            agency: heroinesAgency,
            accentHint: .yellow,
            isPreset: true,
            iconAssetName: "oshi_group_zuttomotto",
            members: [
                OshiMember(id: "heroines.zuttomotto.shinomiya_elu", name: "四宮える", color: .red),
                OshiMember(id: "heroines.zuttomotto.masora_seira", name: "真空せいら", color: .purple),
                OshiMember(id: "heroines.zuttomotto.shiina_suzu", name: "椎名すず", color: .white),
                OshiMember(id: "heroines.zuttomotto.aoba_waka", name: "青羽わか", color: .blue),
                OshiMember(id: "heroines.zuttomotto.kobeni_yuzu", name: "小紅ゆず", color: .green),
                OshiMember(id: "heroines.zuttomotto.shikimori_kurumi", name: "式守くるみ", color: .pink),
                OshiMember(id: "heroines.zuttomotto.kamiya_hinano", name: "神谷ひなの", color: .aqua),
                OshiMember(id: "heroines.zuttomotto.manatsu_hinata", name: "愛夏ひなた", color: .orange),
            ]
        ),
        OshiGroup(
            id: "heroines.ponkotsukonpo",
            name: "ポンコツコンポ",
            agency: heroinesAgency,
            accentHint: .orange,
            isPreset: true,
            iconAssetName: "oshi_group_ponkotsukonpo",
            members: [
                OshiMember(id: "heroines.ponkotsukonpo.harenochi_ame", name: "晴後あめ", color: .blue),
                OshiMember(id: "heroines.ponkotsukonpo.yubari_meron", name: "夕葉里めろん", color: .green),
                OshiMember(id: "heroines.ponkotsukonpo.akita_komachi", name: "秋田こまち", color: .yellow),
                OshiMember(id: "heroines.ponkotsukonpo.ninomae_ran", name: "一蘭", color: .red),
                OshiMember(id: "heroines.ponkotsukonpo.amasugi_apollo", name: "甘杉あぽろ", color: .pink),
                OshiMember(id: "heroines.ponkotsukonpo.norimaki_uni", name: "海苔巻うに", color: .purple),
                OshiMember(id: "heroines.ponkotsukonpo.show_time", name: "ショー☆タイム", color: .white),
            ]
        ),
        OshiGroup(
            id: "heroines.dresscode",
            name: "ドレスコード",
            agency: heroinesAgency,
            accentHint: .white,
            isPreset: true,
            iconAssetName: "oshi_group_dresscode",
            members: [
                OshiMember(id: "heroines.dresscode.momomiya_mimo", name: "百宮みも", color: .pink),
                OshiMember(id: "heroines.dresscode.otogi_rilum", name: "御伽りるむ", color: .red),
                OshiMember(id: "heroines.dresscode.tsukino_anon", name: "月野あのん", color: .yellow),
                OshiMember(id: "heroines.dresscode.hayasaka_wamu", name: "早坂わむ", color: .green),
                OshiMember(id: "heroines.dresscode.akita_komachi", name: "秋田こまち", color: .aqua),
            ]
        ),
        OshiGroup(
            id: "heroines.megafon",
            name: "MEGAFON",
            agency: heroinesAgency,
            accentHint: .green,
            isPreset: true,
            iconAssetName: "oshi_group_megafon",
            members: [
                OshiMember(id: "heroines.megafon.koharu_noka", name: "小晴のか", color: .orange),
                OshiMember(id: "heroines.megafon.hoshino_ami", name: "星野あみ", color: .red),
                OshiMember(id: "heroines.megafon.ramune_iroha", name: "明音いろは", color: .blue),
                OshiMember(id: "heroines.megafon.wakumo_roko", name: "羽雲ろこ", color: .aqua),
                OshiMember(id: "heroines.megafon.himari_kii", name: "日陽きい", color: .yellow),
                OshiMember(id: "heroines.megafon.miyashiro_yuki", name: "宮代ゆき", color: .white),
                OshiMember(id: "heroines.megafon.kotone_furiru", name: "琴音ふりる", color: .pink),
            ]
        ),
        OshiGroup(
            id: "heroines.ion",
            name: "iON!",
            agency: heroinesAgency,
            accentHint: .aqua,
            isPreset: true,
            iconAssetName: "oshi_group_ion",
            members: [
                OshiMember(id: "heroines.ion.uno_yuri", name: "宇野ゆり", color: .red),
                OshiMember(id: "heroines.ion.hanamaru_peco", name: "花丸ぺこ", color: .orange),
                OshiMember(id: "heroines.ion.hakane_kono", name: "儚寧この", color: .green),
                OshiMember(id: "heroines.ion.kurisu_mugi", name: "栗栖むぎ", color: .yellow),
                OshiMember(id: "heroines.ion.kaguya_kurara", name: "伽久耶くらら", color: .purple),
                OshiMember(id: "heroines.ion.suzumiya_rise", name: "鈴都りせ", color: .blue),
                OshiMember(id: "heroines.ion.nakumo_menma", name: "名雲めんま", color: .aqua),
                OshiMember(id: "heroines.ion.tomari_kuria", name: "透明くりあ", color: .white),
                OshiMember(id: "heroines.ion.kohina_little", name: "小雛りとる", color: .pink),
            ]
        ),
        OshiGroup(
            id: "heroines.ill",
            name: "Ill",
            agency: heroinesAgency,
            accentHint: .purple,
            isPreset: true,
            iconAssetName: "oshi_group_ill",
            members: [
                OshiMember(id: "heroines.ill.aoi_kanau", name: "蒼井叶", color: .blue),
                OshiMember(id: "heroines.ill.shirayuki_himeno", name: "白雪姫乃", color: .white),
                OshiMember(id: "heroines.ill.shikino_shiki", name: "紫ノ色", color: .purple),
                OshiMember(id: "heroines.ill.mori_marimo", name: "森緑藻", color: .green),
            ]
        ),
        OshiGroup(
            id: "heroines.nanakorobiyaoki",
            name: "ナナコロビヤオキ",
            agency: heroinesAgency,
            accentHint: .orange,
            isPreset: true,
            iconAssetName: "oshi_group_nanakorobiyaoki",
            members: [
                OshiMember(id: "heroines.nanakorobiyaoki.maisen_ekubo", name: "苺川えくぼ", color: .red),
                OshiMember(id: "heroines.nanakorobiyaoki.utage_tenka", name: "歌花てんか", color: .blue),
                OshiMember(id: "heroines.nanakorobiyaoki.setouchi_lemon", name: "瀬戸内れもん", color: .yellow),
                OshiMember(id: "heroines.nanakorobiyaoki.kumanomi_nimo", name: "熊ノ実にも", color: .orange),
                OshiMember(id: "heroines.nanakorobiyaoki.mizuta_mari", name: "水田茉莉", color: .aqua),
                OshiMember(id: "heroines.nanakorobiyaoki.eeno_nina", name: "笑乃にな", color: .pink),
                OshiMember(id: "heroines.nanakorobiyaoki.hanna_riko", name: "阪菜りこ", color: .white),
                OshiMember(id: "heroines.nanakorobiyaoki.nagai_shiina", name: "長居しいな", color: .green),
            ]
        ),
        OshiGroup(
            id: "heroines.parallelcider",
            name: "パラレルサイダー",
            agency: heroinesAgency,
            accentHint: .aqua,
            isPreset: true,
            iconAssetName: "oshi_group_parallelcider",
            members: [
                OshiMember(id: "heroines.parallelcider.koguma_manaka", name: "小熊まな香", color: .aqua),
                OshiMember(id: "heroines.parallelcider.kosaka_mion", name: "小坂みおん", color: .purple),
                OshiMember(id: "heroines.parallelcider.hazuki_mitsuha", name: "葉月みつは", color: .green),
                OshiMember(id: "heroines.parallelcider.anon_yuno", name: "彩音ゆの", color: .white),
                OshiMember(id: "heroines.parallelcider.usami_ako", name: "宇佐美あこ", color: .pink),
                OshiMember(id: "heroines.parallelcider.segawa_natsuki", name: "瀬川なつき", color: .blue),
            ]
        ),
        OshiGroup(
            id: "heroines.chula",
            name: "chuLa",
            agency: heroinesAgency,
            accentHint: .pink,
            isPreset: true,
            iconAssetName: "oshi_group_chula",
            members: [
                OshiMember(id: "heroines.chula.hamachi_hiyo", name: "はまちひよ", color: .aqua),
                OshiMember(id: "heroines.chula.ameiro_ringo", name: "飴色りんご", color: .red),
                OshiMember(id: "heroines.chula.kagami_mirano", name: "明鏡みらの", color: .green),
                OshiMember(id: "heroines.chula.hisaki_mio", name: "陽咲みお", color: .orange),
                OshiMember(id: "heroines.chula.tsurara_rara", name: "紫藤らら", color: .purple),
                OshiMember(id: "heroines.chula.mano_yuni", name: "茉野ゆに", color: .pink),
                OshiMember(id: "heroines.chula.seno_tsubasa", name: "世野つばさ", color: .blue),
                OshiMember(id: "heroines.chula.shirokami_level", name: "白神れべる", color: .white),
            ]
        ),
        OshiGroup(
            id: "heroines.akishibu",
            name: "アキシブproject",
            agency: heroinesAgency,
            accentHint: .blue,
            isPreset: true,
            iconAssetName: "oshi_group_akishibu",
            members: [
                OshiMember(id: "heroines.akishibu.aoi_fuu", name: "葵ふう", color: .blue),
                OshiMember(id: "heroines.akishibu.kisaragi_nana", name: "如月なな", color: .red),
                OshiMember(id: "heroines.akishibu.kiyomi_lun", name: "清見るん", color: .orange),
                OshiMember(id: "heroines.akishibu.matsui_rana", name: "茉井良菜", color: .green),
                OshiMember(id: "heroines.akishibu.mikoto_manami", name: "水琴まなみ", color: .aqua),
                OshiMember(id: "heroines.akishibu.amakawa_hotaru", name: "天川ほたる", color: .purple),
                OshiMember(id: "heroines.akishibu.yumesaki_arisa", name: "夢咲ありさ", color: .pink),
            ]
        ),
        OshiGroup(
            id: "heroines.kenkyusei",
            name: "ヒロインズ研究生",
            agency: heroinesAgency,
            accentHint: .pink,
            isPreset: true,
            iconAssetName: "oshi_group_kenkyusei",
            members: [
                OshiMember(id: "heroines.kenkyusei.shiraishi_ayu", name: "白石あゆ", color: nil),
                OshiMember(id: "heroines.kenkyusei.hirose_rimu", name: "広瀬りむ", color: nil),
                OshiMember(id: "heroines.kenkyusei.konami_koyu", name: "小菜実こゆ", color: nil),
                OshiMember(id: "heroines.kenkyusei.ayase_meme", name: "綾瀬めめ", color: nil),
                OshiMember(id: "heroines.kenkyusei.shiratori_china", name: "白鳥ちな", color: nil),
                OshiMember(id: "heroines.kenkyusei.koume_chiro", name: "小梅ちろ", color: nil),
                OshiMember(id: "heroines.kenkyusei.hanamori_pino", name: "花森ぴの", color: nil),
                OshiMember(id: "heroines.kenkyusei.yano_himari", name: "矢乃ひまり", color: nil),
                OshiMember(id: "heroines.kenkyusei.aisaka_merumu", name: "逢坂めるむ", color: nil),
                OshiMember(id: "heroines.kenkyusei.arima_neon", name: "有舞ねおん", color: nil),
                OshiMember(id: "heroines.kenkyusei.meno_riria", name: "芽野りりあ", color: nil),
                OshiMember(id: "heroines.kenkyusei.narukami_vivi", name: "鳴雷びび", color: nil),
                OshiMember(id: "heroines.kenkyusei.enokawa_coco", name: "可愛川ここ", color: nil),
            ]
        ),
    ]

    static var allPresets: [OshiGroup] {
        heroinesPresets
    }
}
