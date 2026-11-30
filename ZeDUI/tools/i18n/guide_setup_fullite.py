"""The Survival Guide's ZeD setup chapter for 1.0 (Nov 29 2026): the eight Immersive-or-Simple switches became one
Style switch, Full or Lite, so the chapter's title and its last sentences change in every language. Each language
keeps its own first two sentences (Options opens on ZeD setup; the Find box and the help line), which are still true.
Style, Full and Lite have no translations yet, so the game shows them in English in every language; the text names
them in English too, as the player sees them, and the Look group by its translated name.
    py guide_setup_fullite.py      rewrites UI_ZeD_GCh_zed_setup_Title / _Text in every Translate/*/UI.json
"""
import json, os, re, glob

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "42", "media", "lua", "shared", "Translate")

NEW = {  # language: (title, the sentences that replace "Many parts of ZeD come in two forms ...")
    "EN": ("ZeD setup, Full or Lite",
           "Style, the first setting under Look, sets how ZeD draws the game. Full draws each thing as itself (the watch on your wrist, the car's dashboard, the radio's face, this book). Lite keeps close to the game: plain buttons and plain cards with the same controls."),
    "AR": ("Ajustes de ZeD, Full o Lite",
           "Style, el primer ajuste de Aspecto, decide cómo dibuja ZeD el juego. Full dibuja cada cosa como ella misma (el reloj en tu muñeca, el salpicadero del coche, la cara de la radio, este libro). Lite se queda cerca del juego: botones sencillos y tarjetas sencillas con los mismos controles."),
    "CA": ("Configuració de ZeD, Full o Lite",
           "Style, el primer ajust d'Aspecte, decideix com dibuixa ZeD el joc. Full dibuixa cada cosa com la cosa mateixa (el rellotge al canell, el tauler del cotxe, la cara de la ràdio, aquest llibre). Lite es manté a prop del joc: botons senzills i fitxes senzilles amb els mateixos controls."),
    "CH": ("ZeD 設定，Full 或 Lite",
           "Style 是外觀裡的第一項設定，決定 ZeD 怎麼畫遊戲。Full 把每樣東西畫成實物本身（你手腕上的手錶、車的儀表板、收音機的面板、這本書）。Lite 貼近遊戲原貌：樸素的按鈕和樸素的卡片，控制項相同。"),
    "CN": ("ZeD 设置，Full 或 Lite",
           "Style 是外观里的第一项设置，决定 ZeD 怎么画游戏。Full 把每样东西画成实物本身（你手腕上的手表、车的仪表盘、收音机的面板、这本书）。Lite 贴近游戏原貌：朴素的按钮和朴素的卡片，控件相同。"),
    "CS": ("ZeD setup, Full nebo Lite",
           "Style, první nastavení ve skupině Vzhled, určuje, jak ZeD kreslí hru. Full kreslí každou věc jako ji samotnou (hodinky na zápěstí, palubní deska auta, tvář rádia, tato kniha). Lite se drží blízko hry: prostá tlačítka a prosté karty se stejným ovládáním."),
    "DA": ("ZeD-opsætning, Full eller Lite",
           "Style, den første indstilling under Udseende, bestemmer, hvordan ZeD tegner spillet. Full tegner hver ting som sig selv (uret på dit håndled, bilens instrumentbræt, radioens ansigt, denne bog). Lite holder sig tæt på spillet: almindelige knapper og almindelige kort med de samme kontroller."),
    "DE": ("ZeD setup, Full oder Lite",
           "Style, die erste Einstellung unter Aussehen, legt fest, wie ZeD das Spiel zeichnet. Full zeichnet jedes Ding als es selbst (die Uhr an deinem Handgelenk, das Armaturenbrett des Autos, die Front des Radios, dieses Buch). Lite bleibt nah am Spiel: schlichte Knöpfe und schlichte Karten mit denselben Bedienelementen."),
    "ES": ("Ajustes de ZeD, Full o Lite",
           "Style, el primer ajuste de Aspecto, decide cómo dibuja ZeD el juego. Full dibuja cada cosa como ella misma (el reloj en tu muñeca, el salpicadero del coche, la cara de la radio, este libro). Lite se queda cerca del juego: botones sencillos y tarjetas sencillas con los mismos controles."),
    "ES_CL": ("Configuraciones de ZeD, Full o Lite",
              "Style, la primera configuración de Aspecto, decide cómo dibuja ZeD el juego. Full dibuja cada cosa como ella misma (el reloj en tu muñeca, el tablero del auto, la cara de la radio, este libro). Lite se queda cerca del juego: botones sencillos y tarjetas sencillas con los mismos controles."),
    "ES_MX": ("Ajustes de ZeD, Full o Lite",
              "Style, el primer ajuste de Aspecto, decide cómo dibuja ZeD el juego. Full dibuja cada cosa como ella misma (el reloj en tu muñeca, el tablero del auto, la carátula de la radio, este libro). Lite se queda cerca del juego: botones lisos y tarjetas lisas con los mismos controles."),
    "FI": ("ZeD-asetukset, Full vai Lite",
           "Style, Ulkoasu-ryhmän ensimmäinen asetus, määrää, miten ZeD piirtää pelin. Full piirtää jokaisen esineen itsenään (ranteesi kello, auton kojelauta, radion etulevy, tämä kirja). Lite pysyy lähellä peliä: tavalliset painikkeet ja tavalliset kortit samoilla säätimillä."),
    "FR": ("Configuration ZeD, Full ou Lite",
           "Style, le premier réglage d'Apparence, choisit comment ZeD dessine le jeu. Full dessine chaque chose comme elle-même (la montre à votre poignet, le tableau de bord de la voiture, la face de la radio, ce livre). Lite reste proche du jeu : des boutons simples et des fiches simples, avec les mêmes commandes."),
    "HU": ("ZeD-beállítás, Full vagy Lite",
           "A Style, a Kinézet első beállítása, azt dönti el, hogyan rajzolja a ZeD a játékot. A Full mindent önmagaként rajzol (a csuklódon lévő óra, az autó műszerfala, a rádió előlapja, ez a könyv). A Lite közel marad a játékhoz: egyszerű gombok és egyszerű kártyák ugyanazokkal a vezérlőkkel."),
    "ID": ("ZeD setup, Full atau Lite",
           "Style, pengaturan pertama di Tampilan, menentukan cara ZeD menggambar permainan. Full menggambar setiap benda sebagai dirinya sendiri (jam di pergelangan tangan, dasbor mobil, muka radio, buku ini). Lite tetap dekat dengan permainan: tombol polos dan kartu polos dengan kontrol yang sama."),
    "IT": ("ZeD setup, Full o Lite",
           "Style, la prima impostazione di Aspetto, sceglie come ZeD disegna il gioco. Full disegna ogni cosa come se stessa (l'orologio al polso, il cruscotto dell'auto, il quadrante della radio, questo libro). Lite resta vicino al gioco: pulsanti semplici e schede semplici con gli stessi comandi."),
    "JP": ("ZeD設定、FullかLite",
           "外観の最初の設定 Style で、ZeDがゲームをどう描くかを決めます。Full はそれぞれを実物そのものとして描きます(手首の腕時計、車のダッシュボード、ラジオの前面、この本)。Lite はゲームに近いままです。同じ操作の、簡素なボタンと簡素なカードです。"),
    "KO": ("ZeD 설정, Full 또는 Lite",
           "모양의 첫 설정인 Style이 ZeD가 게임을 어떻게 그릴지 정합니다. Full은 각 물건을 그 자체로 그립니다(손목시계, 차의 계기판, 라디오의 앞면, 이 책). Lite는 게임에 가깝게 둡니다. 같은 조작의 평범한 버튼과 평범한 카드입니다."),
    "NL": ("ZeD setup, Full of Lite",
           "Style, de eerste instelling onder Uiterlijk, bepaalt hoe ZeD het spel tekent. Full tekent elk ding als zichzelf (het horloge om je pols, het dashboard van de auto, het gezicht van de radio, dit boek). Lite blijft dicht bij het spel: gewone knoppen en gewone kaarten met dezelfde bediening."),
    "NO": ("ZeD-oppsett, Full eller Lite",
           "Style, den første innstillingen under Utseende, bestemmer hvordan ZeD tegner spillet. Full tegner hver ting som seg selv (klokken på håndleddet, bilens dashbord, radioens front, denne boken). Lite holder seg nær spillet: vanlige knapper og vanlige kort med de samme kontrollene."),
    "PL": ("Konfiguracja ZeD, Full lub Lite",
           "Style, pierwsze ustawienie w grupie Wygląd, decyduje, jak ZeD rysuje grę. Full rysuje każdą rzecz jako ją samą (zegarek na nadgarstku, deska rozdzielcza auta, front radia, ta książka). Lite trzyma się blisko gry: zwykłe przyciski i zwykłe karty z tymi samymi kontrolkami."),
    "PTBR": ("Configuração do ZeD, Full ou Lite",
             "Style, a primeira configuração de Visual, define como o ZeD desenha o jogo. Full desenha cada coisa como ela mesma (o relógio no seu pulso, o painel do carro, a face do rádio, este livro). Lite fica perto do jogo: botões simples e cartões simples com os mesmos controles."),
    "PT": ("Configuração do ZeD, Full ou Lite",
           "Style, a primeira definição de Visual, define como o ZeD desenha o jogo. Full desenha cada coisa como ela própria (o relógio no teu pulso, o tablier do carro, a face do rádio, este livro). Lite fica perto do jogo: botões simples e cartões simples com os mesmos controlos."),
    "RO": ("Configurare ZeD, Full sau Lite",
           "Style, prima setare din Aspect, alege cum desenează ZeD jocul. Full desenează fiecare lucru ca pe el însuși (ceasul de la încheietură, bordul mașinii, fața radioului, această carte). Lite rămâne aproape de joc: butoane simple și cartonașe simple, cu aceleași comenzi."),
    "RU": ("Настройка ZeD, Full или Lite",
           "Style, первая настройка в группе «Вид», задаёт, как ZeD рисует игру. Full рисует каждую вещь как она есть (часы на запястье, приборная панель машины, лицо радио, эта книга). Lite держится близко к игре: простые кнопки и простые карточки с теми же элементами управления."),
    "TH": ("ตั้งค่า ZeD แบบ Full หรือ Lite",
           "Style ซึ่งเป็นการตั้งค่าแรกในกลุ่มหน้าตา กำหนดว่า ZeD จะวาดเกมอย่างไร Full วาดแต่ละอย่างเหมือนของจริง (นาฬิกาบนข้อมือ หน้าปัดรถ หน้าวิทยุ หนังสือเล่มนี้) Lite อยู่ใกล้เกมเดิม ปุ่มเรียบๆ และการ์ดเรียบๆ ที่มีตัวควบคุมเดียวกัน"),
    "TR": ("ZeD kurulumu, Full veya Lite",
           "Görünüm altındaki ilk ayar olan Style, ZeD'in oyunu nasıl çizeceğini belirler. Full her şeyi kendisi gibi çizer (bileğinizdeki saat, arabanın gösterge paneli, radyonun yüzü, bu kitap). Lite oyuna yakın kalır: aynı kontrollerle sade düğmeler ve sade kartlar."),
    "UA": ("Налаштування ZeD, Full чи Lite",
           "Style, перше налаштування в групі «Вигляд», визначає, як ZeD малює гру. Full малює кожну річ як саму себе (годинник на зап'ястку, приладова панель авто, лицьова панель радіо, ця книга). Lite тримається близько до гри: прості кнопки й прості картки з тими самими елементами керування."),
}

# where each language's old text starts its Immersive-or-Simple part: the third sentence on
CUT = re.compile(r"^((?:[^.!?。！？]*[.!?。！？]\s*){2})", re.S)


def main():
    done = []
    for f in sorted(glob.glob(os.path.join(ROOT, "*", "UI.json"))):
        lang = os.path.basename(os.path.dirname(f))
        if lang not in NEW: raise SystemExit("no text for " + lang)
        raw = open(f, encoding="utf-8").read()
        d = json.loads(raw)
        old = d["UI_ZeD_GCh_zed_setup_Text"]
        if lang == "JP":                # the first two sentences end in 。
            parts = old.split("。"); head = parts[0] + "。" + parts[1] + "。"
        elif lang == "TH":              # Thai has no full stops: cut where the old third sentence began
            head = (old.split(" ส่วนต่างๆ")[0] if " ส่วนต่างๆ" in old else old.split(" Style")[0]) + " "
        else:
            m = CUT.match(old); head = m.group(1)
        title, tail = NEW[lang]
        new_text = head + tail if head.endswith((" ", "。")) else head + " " + tail
        # change only the two values in place, so the file's order and spacing stay as they are
        for k, v in (("UI_ZeD_GCh_zed_setup_Title", title), ("UI_ZeD_GCh_zed_setup_Text", new_text)):
            enc = json.dumps(v, ensure_ascii=False)
            raw, n = re.subn(r'("%s":\s*)"(?:[^"\\]|\\.)*"' % k, lambda m_: m_.group(1) + enc, raw)
            if n != 1: raise SystemExit("%s: %s found %d times" % (lang, k, n))
        json.loads(raw)
        open(f, "w", encoding="utf-8", newline="").write(raw)
        done.append(lang)
    print(len(done), "languages:", " ".join(done))


if __name__ == "__main__":
    main()
