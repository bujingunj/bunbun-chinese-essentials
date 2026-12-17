import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'phone_frame.dart';

const _red = Color(0xFF711F33);
const _ink = Color(0xFF10172F);
const _cream = Color(0xFFF7F8FC);
const _logoNavy = Color(0xFF050C26);

TextStyle _pageTitleStyle({
  required double fontSize,
  Color color = _ink,
  double height = 1.12,
}) => TextStyle(
  fontFamily: 'Georgia',
  fontSize: fontSize,
  fontWeight: FontWeight.w600,
  height: height,
  color: color,
);

void main() {
  runApp(const PhoneFrame(enabled: true, child: BunBunApp()));
}

class BunBunApp extends StatelessWidget {
  const BunBunApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BunBun Chinese Essentials',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'sans-serif',
        scaffoldBackgroundColor: const Color(0xFFF8EFDE),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF711F33),
          primary: const Color(0xFF711F33),
          onPrimary: const Color(0xFFFFF6E7),
        ),
      ),
      home: const BunBunHome(),
    );
  }
}

class BunBunHome extends StatefulWidget {
  const BunBunHome({super.key});

  @override
  State<BunBunHome> createState() => _BunBunHomeState();
}

class _BunBunHomeState extends State<BunBunHome> {
  int _screen = 0;
  bool _registerMode = false;
  bool _obscurePassword = true;
  final _authFormKey = GlobalKey<FormState>();
  String _level = 'HSK1';
  String _levelName = 'Анхан шат';
  int _lesson = 1;
  int _selectedSection = 0;
  bool _bookQrMode = false;
  String? _bookQrCode;
  final FlutterTts _tts = FlutterTts();

  Future<void> _speakChinese(String text) async {
    await _tts.stop();
    await _tts.setLanguage('zh-CN');
    await _tts.setSpeechRate(0.42);
    await _tts.speak(text);
  }

  void _openLevel(String level, String name) {
    setState(() {
      _level = level;
      _levelName = name;
      _lesson = 1;
      _screen = 2;
    });
  }

  int get _lessonCount => switch (_level) {
    'HSK1' || 'HSK2' => 10,
    'HSK3' => 8,
    'HSK4' => 7,
    'HSK5' => 6,
    _ => 5,
  };

  void _applyBookCode(String code) {
    final trimmed = code.trim();
    final levelMatch = RegExp(
      r'HSK([1-6])',
      caseSensitive: false,
    ).firstMatch(trimmed);
    final levelNumber = levelMatch?.group(1) ?? '1';
    final level = 'HSK$levelNumber';
    final names = {
      'HSK1': 'Анхан шат',
      'HSK2': 'Суурь шат',
      'HSK3': 'Гол шат',
      'HSK4': 'Ахисан шат',
      'HSK5': 'Мэргэшсэн',
      'HSK6': 'Чадварлаг',
    };
    final lessonMatches = RegExp(
      r'(?:-|:|lesson|хичээл)\s*(\d+)',
      caseSensitive: false,
    ).firstMatch(trimmed);
    final lesson = int.tryParse(lessonMatches?.group(1) ?? '1') ?? 1;

    setState(() {
      _bookQrCode = trimmed;
      _bookQrMode = true;
      _level = level;
      _levelName = names[level]!;
      _lesson = lesson.clamp(1, _lessonCountFor(level)).toInt();
      _screen = 3;
    });
  }

  int _lessonCountFor(String level) => switch (level) {
    'HSK1' || 'HSK2' => 10,
    'HSK3' => 8,
    'HSK4' => 7,
    'HSK5' => 6,
    _ => 5,
  };

  Future<void> _showQrScanner() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black,
      builder: (_) => SizedBox(
        height: MediaQuery.sizeOf(context).height * .78,
        child: _QrScannerSheet(onCode: _applyBookCode),
      ),
    );
  }

  Future<void> _showManualCode() async {
    final controller = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Номын код'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Жишээ: HSK3-2'),
          textCapitalization: TextCapitalization.characters,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Цуцлах'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Үргэлжлүүлэх'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (code != null && code.trim().isNotEmpty) _applyBookCode(code);
  }

  Future<void> _showCharacterAssistant() async {
    final topic = switch (_screen) {
      2 => 'Түвшин сонгох',
      3 => 'Хичээл $_lesson',
      4 => _hsk1Sections()[_selectedSection].title,
      _ => 'Хятад хэл сурах',
    };
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CharacterAssistantSheet(
        level: _level,
        lesson: _lesson,
        topic: topic,
      ),
    );
  }

  List<_HskSection> _hsk1Sections() {
    if (_level != 'HSK1') {
      return const [
        _HskSection(
          'Шинэ үгс',
          'Энэ хичээлийн гол үгс',
          Icons.translate_rounded,
          [],
        ),
        _HskSection(
          'Сонсгол',
          'Сонсож, утгыг нь сонгох',
          Icons.headphones_rounded,
          [],
        ),
        _HskSection(
          'Уншилт',
          'Энгийн өгүүлбэр уншина',
          Icons.menu_book_rounded,
          [],
        ),
        _HskSection('Бичих', 'Ханз, пиньининь дадалга', Icons.edit_rounded, []),
      ];
    }

    const lessons = <int, List<_HskSection>>{
      1: [
        _HskSection('Шинэ үгс', 'Мэндчилгээний үгс', Icons.translate_rounded, [
          _HskTask(
            '你好',
            'nǐ hǎo',
            'Сайн уу; уулзахдаа хэлдэг мэндчилгээ.',
            exampleHanzi: '你好！',
            examplePinyin: 'Nǐ hǎo!',
            exampleMeaning: 'Сайн уу!',
          ),
          _HskTask(
            '谢谢',
            'xièxie',
            'Баярлалаа; талархлаа илэрхийлэхэд хэрэглэнэ.',
            exampleHanzi: '谢谢你！',
            examplePinyin: 'Xièxie nǐ!',
            exampleMeaning: 'Чамд баярлалаа!',
          ),
          _HskTask(
            '再见',
            'zàijiàn',
            'Баяртай; салахдаа хэлдэг үг.',
            exampleHanzi: '再见，明天见！',
            examplePinyin: 'Zàijiàn, míngtiān jiàn!',
            exampleMeaning: 'Баяртай, маргааш уулзъя!',
          ),
        ]),
        _HskSection(
          'Сонсгол',
          'Сонсож, өгөх хариултыг сонгоно уу',
          Icons.headphones_rounded,
          [
            _HskTask('你好！', 'nǐ hǎo!', 'Сайн уу'),
            _HskTask('谢谢！', 'xièxie!', 'Баярлалаа'),
          ],
        ),
        _HskSection(
          'Уншилт',
          'Мэндчилгээний богино яриа',
          Icons.menu_book_rounded,
          [
            _HskTask('你好！', 'Nǐ hǎo!', 'Сайн уу'),
            _HskTask('你好！', 'Nǐ hǎo!', 'Сайн уу'),
            _HskTask(
              '我叫丽丽。你叫什么名字？',
              'Wǒ jiào Lìlì. Nǐ jiào shénme míngzi?',
              'Намайг Лили гэдэг. Чамайг хэн гэдэг вэ?',
            ),
            _HskTask('我叫王明。', 'Wǒ jiào Wáng Míng.', 'Намайг Ван Мин гэдэг'),
          ],
        ),
        _HskSection(
          'Бичих',
          'Эдгээр хэлийг бичиж дадалжана',
          Icons.edit_rounded,
          [_HskTask('你', 'nǐ', 'Чи'), _HskTask('好', 'hǎo', 'Сайн')],
        ),
      ],
      2: [
        _HskSection('Шинэ үгс', 'Асуултын үгс', Icons.translate_rounded, [
          _HskTask(
            '你',
            'nǐ',
            'Чи; ярьж буй хүнээ заана. Илүү хүндэтгэлтэй хэлбэр нь 您.',
            exampleHanzi: '你叫什么名字？',
            examplePinyin: 'Nǐ jiào shénme míngzi?',
            exampleMeaning: 'Чамайг хэн гэдэг вэ?',
          ),
          _HskTask(
            '我',
            'wǒ',
            'Би; өөрийгөө зааж ярихад хэрэглэнэ.',
            exampleHanzi: '我叫王明。',
            examplePinyin: 'Wǒ jiào Wáng Míng.',
            exampleMeaning: 'Намайг Ван Мин гэдэг.',
          ),
          _HskTask(
            '什么',
            'shénme',
            'Юу; юм, зүйл асуухад хэрэглэдэг асуух үг.',
            exampleHanzi: '这是什么？',
            examplePinyin: 'Zhè shì shénme?',
            exampleMeaning: 'Энэ юу вэ?',
          ),
        ]),
        _HskSection(
          'Сонсгол',
          'Юу асууж байгааг сонсно уу',
          Icons.headphones_rounded,
          [_HskTask('你叫什么名字？', 'Nǐ jiào shénme míngzi?', 'Чи хэн бэ?')],
        ),
        _HskSection('Уншилт', 'Нэр танилцах яриа', Icons.menu_book_rounded, [
          _HskTask('你叫什么名字？', 'Nǐ jiào shénme míngzi?', 'Чамайг хэн гэдэг вэ?'),
          _HskTask('我叫王明。', 'Wǒ jiào Wáng Míng.', 'Намайг Ван Мин гэдэг'),
          _HskTask('你呢？', 'Nǐ ne?', 'Харин чи?'),
          _HskTask('我叫丽丽。', 'Wǒ jiào Lìlì.', 'Намайг Лили гэдэг'),
        ]),
        _HskSection('Бичих', 'Нэрээ хятад хэлээр бичнэ', Icons.edit_rounded, [
          _HskTask('我叫', 'wǒ jiào', 'Намайг … гэдэг'),
        ]),
      ],
      3: [
        _HskSection(
          'Шинэ үгс',
          'Түүнийг, түүнийг илэрхийлэх үгс',
          Icons.translate_rounded,
          [
            _HskTask(
              '他',
              'tā',
              'Тэр (эрэгтэй); өгүүлбэрт эрэгтэй хүнийг заана.',
              exampleHanzi: '他是老师。',
              examplePinyin: 'Tā shì lǎoshī.',
              exampleMeaning: 'Тэр багш.',
            ),
            _HskTask(
              '她',
              'tā',
              'Тэр (эмэгтэй); дуудлага нь 他-тай ижил.',
              exampleHanzi: '她是学生。',
              examplePinyin: 'Tā shì xuésheng.',
              exampleMeaning: 'Тэр сурагч.',
            ),
            _HskTask(
              '吗',
              'ma',
              'Тийм/үгүй хариулттай асуулт үүсгэхэд өгүүлбэрийн төгсгөлд орно.',
              exampleHanzi: '你是老师吗？',
              examplePinyin: 'Nǐ shì lǎoshī ma?',
              exampleMeaning: 'Та багш уу?',
            ),
          ],
        ),
        _HskSection(
          'Сонсгол',
          'Да, үгүй гэж сонсож хариулаарай',
          Icons.headphones_rounded,
          [_HskTask('你是老师吗？', 'Nǐ shì lǎoshī ma?', 'Та багш уу?')],
        ),
        _HskSection('Уншилт', 'Хэн энэ вэ?', Icons.menu_book_rounded, [
          _HskTask('你是老师吗？', 'Nǐ shì lǎoshī ma?', 'Та багш уу?'),
          _HskTask('不是，我是学生。', 'Bú shì, wǒ shì xuésheng.', 'Үгүй, би сурагч'),
          _HskTask('他是老师吗？', 'Tā shì lǎoshī ma?', 'Тэр багш уу?'),
          _HskTask('是，他是老师。', 'Shì, tā shì lǎoshī.', 'Тийм, тэр багш'),
        ]),
        _HskSection('Бичих', '吗 асуултын үг хэрэглэнэ', Icons.edit_rounded, [
          _HskTask('是', 'shì', 'Тийм / байна'),
        ]),
      ],
      4: [
        _HskSection('Шинэ үгс', 'Гэр бүл', Icons.translate_rounded, [
          _HskTask(
            '爸爸',
            'bàba',
            'Аав; эцгийг өдөр тутам дуудах хэлбэр.',
            exampleHanzi: '这是我爸爸。',
            examplePinyin: 'Zhè shì wǒ bàba.',
            exampleMeaning: 'Энэ бол миний аав.',
          ),
          _HskTask(
            '妈妈',
            'māma',
            'Ээж; эхийг өдөр тутам дуудах хэлбэр.',
            exampleHanzi: '我妈妈很好。',
            examplePinyin: 'Wǒ māma hěn hǎo.',
            exampleMeaning: 'Миний ээж сайн.',
          ),
          _HskTask(
            '朋友',
            'péngyou',
            'Найз; нөхөрлөж, дотно харилцаатай хүн.',
            exampleHanzi: '他是我的朋友。',
            examplePinyin: 'Tā shì wǒ de péngyou.',
            exampleMeaning: 'Тэр бол миний найз.',
          ),
        ]),
        _HskSection(
          'Сонсгол',
          'Гэр бүлийн хүмүүсийг сонсоорой',
          Icons.headphones_rounded,
          [_HskTask('这是我爸爸。', 'Zhè shì wǒ bàba.', 'Энэ бол миний аав')],
        ),
        _HskSection(
          'Уншилт',
          'Гэр бүлийн танилцуулга',
          Icons.menu_book_rounded,
          [
            _HskTask('这是我爸爸。', 'Zhè shì wǒ bàba.', 'Энэ миний аав'),
            _HskTask('你好！', 'Nǐ hǎo!', 'Сайн байна уу'),
            _HskTask('这是我妈妈。', 'Zhè shì wǒ māma.', 'Энэ миний ээж'),
            _HskTask(
              '你好，很高兴认识你。',
              'Nǐ hǎo, hěn gāoxìng rènshi nǐ.',
              'Сайн байна уу, танилцахад таатай байна',
            ),
          ],
        ),
        _HskSection('Бичих', 'Гэр бүлийн үгсийг сурна', Icons.edit_rounded, [
          _HskTask('家', 'jiā', 'Гэр бүл'),
        ]),
      ],
      5: [
        _HskSection('Шинэ үгс', 'Цаг хугацаа', Icons.translate_rounded, [
          _HskTask(
            '今天',
            'jīntiān',
            'Өнөөдөр; тухайн өдрийг заана.',
            exampleHanzi: '今天我有课。',
            examplePinyin: 'Jīntiān wǒ yǒu kè.',
            exampleMeaning: 'Өнөөдөр би хичээлтэй.',
          ),
          _HskTask(
            '明天',
            'míngtiān',
            'Маргааш; өнөөдрийн дараах өдөр.',
            exampleHanzi: '明天见！',
            examplePinyin: 'Míngtiān jiàn!',
            exampleMeaning: 'Маргааш уулзъя!',
          ),
          _HskTask(
            '现在',
            'xiànzài',
            'Одоо; яг энэ цаг мөчийг хэлнэ.',
            exampleHanzi: '现在几点？',
            examplePinyin: 'Xiànzài jǐ diǎn?',
            exampleMeaning: 'Одоо хэдэн цаг вэ?',
          ),
        ]),
        _HskSection('Сонсгол', 'Цагийг сонсоорой', Icons.headphones_rounded, [
          _HskTask('现在几点？', 'Xiànzài jǐ diǎn?', 'Одоо хэдэн цаг вэ?'),
        ]),
        _HskSection('Уншилт', 'Өнөөдрийн төлөвлөгөө', Icons.menu_book_rounded, [
          _HskTask(
            '今天你有汉语课吗？',
            'Jīntiān nǐ yǒu Hànyǔ kè ma?',
            'Өнөөдөр хятад хэлний хичээлтэй юу?',
          ),
          _HskTask(
            '有，我今天有汉语课。',
            'Yǒu, wǒ jīntiān yǒu Hànyǔ kè.',
            'Тийм, өнөөдөр хятад хэлний хичээлтэй',
          ),
          _HskTask('明天呢？', 'Míngtiān ne?', 'Маргааш яах вэ?'),
          _HskTask('明天没有。', 'Míngtiān méiyǒu.', 'Маргааш байхгүй'),
        ]),
        _HskSection('Бичих', '天 ханыг бичиж дадална', Icons.edit_rounded, [
          _HskTask('天', 'tiān', 'Өдөр'),
        ]),
      ],
      6: [
        _HskSection('Шинэ үгс', 'Тоо, тоолол', Icons.translate_rounded, [
          _HskTask(
            '一',
            'yī',
            'Нэг; тоо болон дарааллыг илэрхийлнэ.',
            exampleHanzi: '一个人。',
            examplePinyin: 'Yí ge rén.',
            exampleMeaning: 'Нэг хүн.',
          ),
          _HskTask(
            '二',
            'èr',
            'Хоёр; тоо болон дарааллыг илэрхийлнэ.',
            exampleHanzi: '二月。',
            examplePinyin: 'Èr yuè.',
            exampleMeaning: 'Хоёрдугаар сар.',
          ),
          _HskTask(
            '十',
            'shí',
            'Арав; 10 гэсэн тоо.',
            exampleHanzi: '十块。',
            examplePinyin: 'Shí kuài.',
            exampleMeaning: 'Арван юань.',
          ),
        ]),
        _HskSection('Сонсгол', 'Тоог сонсоод сонго', Icons.headphones_rounded, [
          _HskTask('一二三四五', 'yī èr sān sì wǔ', '1–5'),
        ]),
        _HskSection('Уншилт', 'Үнийн тоо', Icons.menu_book_rounded, [
          _HskTask('这个多少钱？', 'Zhège duōshao qián?', 'Энэ хэдэн юань вэ?'),
          _HskTask('十块。', 'Shí kuài.', 'Арван юань'),
          _HskTask('那个呢？', 'Nàge ne?', 'Тэр нь хэд вэ?'),
          _HskTask('五块。', 'Wǔ kuài.', 'Таван юань'),
        ]),
        _HskSection('Бичих', '1–10 тоог бичнэ', Icons.edit_rounded, [
          _HskTask('一二三', 'yī èr sān', '1, 2, 3'),
        ]),
      ],
      7: [
        _HskSection('Шинэ үгс', 'Хоолны үгс', Icons.translate_rounded, [
          _HskTask(
            '吃',
            'chī',
            'Идэх; хоол хүнс хэрэглэх үйлдэл.',
            exampleHanzi: '我想吃米饭。',
            examplePinyin: 'Wǒ xiǎng chī mǐfàn.',
            exampleMeaning: 'Би будаа идмээр байна.',
          ),
          _HskTask(
            '喝',
            'hē',
            'Уух; шингэн зүйл хэрэглэх үйлдэл.',
            exampleHanzi: '你喝什么？',
            examplePinyin: 'Nǐ hē shénme?',
            exampleMeaning: 'Чи юу уух вэ?',
          ),
          _HskTask(
            '茶',
            'chá',
            'Цай; цайны ундаа.',
            exampleHanzi: '我喝茶。',
            examplePinyin: 'Wǒ hē chá.',
            exampleMeaning: 'Би цай ууна.',
          ),
        ]),
        _HskSection('Сонсгол', 'Хоолны захиалга', Icons.headphones_rounded, [
          _HskTask('我要喝茶。', 'Wǒ yào hē chá.', 'Би цай уумаар байна'),
        ]),
        _HskSection('Уншилт', 'Ресторан дахь яриа', Icons.menu_book_rounded, [
          _HskTask('你想吃什么？', 'Nǐ xiǎng chī shénme?', 'Чи юу идмээр байна?'),
          _HskTask('我想吃米饭。', 'Wǒ xiǎng chī mǐfàn.', 'Би будаа идмээр байна'),
          _HskTask('你喝什么？', 'Nǐ hē shénme?', 'Чи юу уух вэ?'),
          _HskTask('我喝茶。', 'Wǒ hē chá.', 'Би цай ууна'),
        ]),
        _HskSection('Бичих', 'Идэх, уух үйл үгс', Icons.edit_rounded, [
          _HskTask('米饭', 'mǐfàn', 'Будаа'),
        ]),
      ],
      8: [
        _HskSection('Шинэ үгс', 'Газрын байрлал', Icons.translate_rounded, [
          _HskTask(
            '在',
            'zài',
            'Байх; хүн эсвэл зүйл хаана байгааг хэлнэ.',
            exampleHanzi: '我在学校。',
            examplePinyin: 'Wǒ zài xuéxiào.',
            exampleMeaning: 'Би сургуульд байна.',
          ),
          _HskTask(
            '这里',
            'zhèlǐ',
            'Энд; ярьж буй хүний ойр байгаа газрыг заана.',
            exampleHanzi: '在这里。',
            examplePinyin: 'Zài zhèlǐ.',
            exampleMeaning: 'Энд байна.',
          ),
          _HskTask(
            '哪儿',
            'nǎr',
            'Хаана; байршил асуухад хэрэглэнэ.',
            exampleHanzi: '你在哪儿？',
            examplePinyin: 'Nǐ zài nǎr?',
            exampleMeaning: 'Чи хаана байна?',
          ),
        ]),
        _HskSection(
          'Сонсгол',
          'Газар, байршлыг сонсоно уу',
          Icons.headphones_rounded,
          [_HskTask('你在哪儿？', 'Nǐ zài nǎr?', 'Та хаана байна?')],
        ),
        _HskSection('Уншилт', 'Хүн хаана байна вэ?', Icons.menu_book_rounded, [
          _HskTask('你在哪儿？', 'Nǐ zài nǎr?', 'Чи хаана байна?'),
          _HskTask('我在学校。', 'Wǒ zài xuéxiào.', 'Би сургуульд байна'),
          _HskTask('学校在哪儿？', 'Xuéxiào zài nǎr?', 'Сургууль хаана байдаг вэ?'),
          _HskTask('在这里。', 'Zài zhèlǐ.', 'Энд байна'),
        ]),
        _HskSection('Бичих', 'Баиршлын үгс', Icons.edit_rounded, [
          _HskTask('学校', 'xuéxiào', 'Сургууль'),
        ]),
      ],
      9: [
        _HskSection('Шинэ үгс', 'Дэлгүүр хэсэх', Icons.translate_rounded, [
          _HskTask(
            '买',
            'mǎi',
            'Худалдаж авах; мөнгө төлж зүйл авах үйлдэл.',
            exampleHanzi: '我要买一杯咖啡。',
            examplePinyin: 'Wǒ yào mǎi yì bēi kāfēi.',
            exampleMeaning: 'Би нэг аяга кофе авъя.',
          ),
          _HskTask(
            '多少',
            'duōshao',
            'Хэд, хэр их; тоо хэмжээ эсвэл үнийг асууна.',
            exampleHanzi: '这个多少钱？',
            examplePinyin: 'Zhège duōshao qián?',
            exampleMeaning: 'Энэ хэдэн юань вэ?',
          ),
          _HskTask(
            '块',
            'kuài',
            'Юань; мөнгөний үнийг ярианы хэлэнд тоолох нэгж.',
            exampleHanzi: '十块。',
            examplePinyin: 'Shí kuài.',
            exampleMeaning: 'Арван юань.',
          ),
        ]),
        _HskSection(
          'Сонсгол',
          'Үнийн яриа сонсоно уу',
          Icons.headphones_rounded,
          [_HskTask('这个多少块？', 'Zhège duōshao kuài?', 'Энэ хэдэн юань вэ?')],
        ),
        _HskSection(
          'Уншилт',
          'Дэлгүүрийн богино яриа',
          Icons.menu_book_rounded,
          [
            _HskTask('这个多少钱？', 'Zhège duōshao qián?', 'Энэ хэд вэ?'),
            _HskTask('十块。', 'Shí kuài.', 'Арван юань'),
            _HskTask(
              '我要买一杯咖啡。',
              'Wǒ yào mǎi yì bēi kāfēi.',
              'Би нэг аяга кофе авъя',
            ),
            _HskTask('好，给你。', 'Hǎo, gěi nǐ.', 'За, аваарай'),
          ],
        ),
        _HskSection('Бичих', 'Хэмжээний үг', Icons.edit_rounded, [
          _HskTask('杯', 'bēi', 'Аяга'),
        ]),
      ],
      10: [
        _HskSection(
          'Шинэ үгс',
          '10-р хичээлийн давтлага',
          Icons.translate_rounded,
          [
            _HskTask(
              '会',
              'huì',
              'Сурч эзэмшсэн чадварыг илэрхийлнэ; “чаддаг”.',
              exampleHanzi: '你会说汉语吗？',
              examplePinyin: 'Nǐ huì shuō Hànyǔ ma?',
              exampleMeaning: 'Чи хятад хэл ярьж чаддаг уу?',
            ),
            _HskTask(
              '能',
              'néng',
              'Боломж эсвэл нөхцөлөөс шалтгаалсан чадварыг илэрхийлнэ.',
              exampleHanzi: '我能说一点儿。',
              examplePinyin: 'Wǒ néng shuō yìdiǎnr.',
              exampleMeaning: 'Би жаахан ярьж чадна.',
            ),
            _HskTask(
              '喜欢',
              'xǐhuan',
              'Дуртай байх; хүн, зүйл эсвэл үйлдэлд таатай хандах.',
              exampleHanzi: '我喜欢喝茶。',
              examplePinyin: 'Wǒ xǐhuan hē chá.',
              exampleMeaning: 'Би цай уух дуртай.',
            ),
          ],
        ),
        _HskSection(
          'Сонсгол',
          'Чадварын үгсийг сонсоорой',
          Icons.headphones_rounded,
          [
            _HskTask(
              '你会说汉语吗？',
              'Nǐ huì shuō Hànyǔ ma?',
              'Та хятад хэл ярьж чадах уу?',
            ),
          ],
        ),
        _HskSection('Уншилт', 'HSK1 хураангуй яриа', Icons.menu_book_rounded, [
          _HskTask(
            '你会说汉语吗？',
            'Nǐ huì shuō Hànyǔ ma?',
            'Чи хятад хэлээр ярьж чаддаг уу?',
          ),
          _HskTask('我会说一点儿。', 'Wǒ huì shuō yìdiǎnr.', 'Би жаахан ярьж чадна'),
          _HskTask(
            '你喜欢学习汉语吗？',
            'Nǐ xǐhuan xuéxí Hànyǔ ma?',
            'Чи хятад хэл сурах дуртай юу?',
          ),
          _HskTask(
            '喜欢，我很喜欢。',
            'Xǐhuan, wǒ hěn xǐhuan.',
            'Дуртай, би их дуртай',
          ),
        ]),
        _HskSection('Бичих', 'Өөрийгөө танилцуулна', Icons.edit_rounded, [
          _HskTask('我会说汉语。', 'Wǒ huì shuō Hànyǔ.', 'Би хятад хэл ярьж чадна'),
        ]),
      ],
    };

    return lessons[_lesson] ?? lessons[1]!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _screen == 0 || _screen == 1 ? _logoNavy : _cream,
      floatingActionButton: _screen == 0
          ? null
          : FloatingActionButton.extended(
              onPressed: _showCharacterAssistant,
              backgroundColor: Colors.white,
              foregroundColor: _ink,
              icon: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  _CharacterAvatar(characterIndex: 0, size: 28),
                  SizedBox(width: 4),
                  _CharacterAvatar(characterIndex: 1, size: 28),
                ],
              ),
              label: const Text('Асуух'),
            ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        transitionBuilder: (child, animation) =>
            FadeTransition(opacity: animation, child: child),
        child: switch (_screen) {
          0 => _buildAuthScreen(),
          1 => _buildHomeScreen(),
          2 => _buildDetailScreen(),
          3 => _buildLessonScreen(),
          _ => _buildSectionScreen(),
        },
      ),
    );
  }

  Widget _buildAuthScreen() {
    return SafeArea(
      bottom: false,
      child: ColoredBox(
        color: _logoNavy,
        child: Column(
          children: [
            Expanded(
              flex: 270,
              child: Center(
                child: Image.asset(
                  'assets/bunbunlogo.PNG',
                  width: 390,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Expanded(
              flex: 490,
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: _cream,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(28, 20, 28, 26),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          SizedBox(
                            width: 19,
                            height: 1,
                            child: ColoredBox(color: _red),
                          ),
                          SizedBox(width: 8),
                          Text(
                            'ХЯТАД ХЭЛНИЙ ТӨЛӨВЛӨГЧ',
                            style: TextStyle(
                              color: _red,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.35,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Тавтай\nморилно уу',
                        style: _pageTitleStyle(fontSize: 35, height: 1.16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _registerMode
                            ? 'Шинэ бүртгэл үүсгэнэ үү.'
                            : 'Уншлагаа үргэлжлүүлэхийн тулд нэвтэрнэ үү.',
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: Color(0xFF5E5352),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_registerMode)
                        _AuthField(label: 'Нэр', hint: 'Таны нэр'),
                      Form(
                        key: _authFormKey,
                        child: Column(
                          children: [
                            _AuthField(
                              label: 'И-мэйл',
                              hint: 'name@example.com',
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                final email = value?.trim() ?? '';
                                if (email.isEmpty) {
                                  return 'И-мэйл хаягаа оруулна уу';
                                }
                                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                    .hasMatch(email)) {
                                  return 'Зөв и-мэйл хаяг оруулна уу';
                                }
                                return null;
                              },
                            ),
                            _AuthField(
                              label: _registerMode
                                  ? 'Нууц үг үүсгэх'
                                  : 'Нууц үг',
                              hint: _registerMode
                                  ? 'Дор хаяж 8 тэмдэгт'
                                  : 'Нууц үгээ оруулна уу',
                              obscure: _obscurePassword,
                              suffix: IconButton(
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                  color: const Color(0xFF6D605D),
                                ),
                              ),
                              validator: (value) {
                                final password = value ?? '';
                                if (password.isEmpty) {
                                  return 'Нууц үгээ оруулна уу';
                                }
                                if (_registerMode && password.length < 8) {
                                  return 'Нууц үг дор хаяж 8 тэмдэгт байх ёстой';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      if (!_registerMode)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {},
                            child: const Text(
                              'Нууц үгээ мартсан уу?',
                              style: TextStyle(
                                color: _red,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 4),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton(
                          onPressed: () {
                            if (!_authFormKey.currentState!.validate()) return;
                            setState(() => _screen = 1);
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: _red,
                            foregroundColor: const Color(0xFFFFF6E7),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            _registerMode ? 'Бүртгүүлэх' : 'Нэвтрэх',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _registerMode ? 'Бүртгэлтэй юу?' : 'Бүртгэлгүй юу?',
                            style: const TextStyle(color: Color(0xFF5E5352)),
                          ),
                          TextButton(
                            onPressed: () =>
                                setState(() => _registerMode = !_registerMode),
                            child: Text(
                              _registerMode ? 'Нэвтрэх' : 'Бүртгүүлэх',
                              style: const TextStyle(
                                color: _red,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeScreen() {
    const levels = [
      ('HSK1', 'Анхан шат', '150', 'Анхан'),
      ('HSK2', 'Суурь шат', '300', 'Суурь'),
      ('HSK3', 'Гол шат', '600', 'Гол түвшин'),
      ('HSK4', 'Ахисан шат', '1200', 'Ахисан'),
      ('HSK5', 'Мэргэшсэн', '2500', 'Мэргэшсэн'),
      ('HSK6', 'Чадварлаг', '5000+', 'Чадварлаг'),
    ];

    return SafeArea(
      bottom: false,
      child: Container(
        color: _logoNavy,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              child: Row(
                children: [
                  ClipRect(
                    child: Align(
                      alignment: Alignment.topCenter,
                      widthFactor: .62,
                      heightFactor: .56,
                      child: Image.asset(
                        'assets/bunbunlogo.PNG',
                        width: 148,
                        height: 148,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'BunBun',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Georgia',
                            color: Color(0xFFFFF6E7),
                            fontSize: 34,
                            fontWeight: FontWeight.w600,
                            height: 1.05,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'CHINESE ESSENTIALS',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Color(0xFFE2D7C8),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: _cream,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                padding: const EdgeInsets.fromLTRB(22, 24, 22, 12),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Хэл сурахад\nбэлэн үү?',
                        style: _pageTitleStyle(fontSize: 39, height: 1.08),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Өөрийн түвшинг сонгоод хятад хэлийг зөөлөн, өгөнцөгөөр суралц.',
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.55,
                          color: Color(0xFF68708A),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        'Сурах хэлбэр',
                        style: _pageTitleStyle(fontSize: 20),
                      ),
                      const SizedBox(height: 12),
                      Column(
                        children: [
                          _LearningModeCard(
                            icon: Icons.menu_book_rounded,
                            title: 'Аппаар дангаараа',
                            subtitle: 'Түвшнээ сонгоод суралц',
                            selected: !_bookQrMode,
                            onTap: () => setState(() {
                              _bookQrMode = false;
                              _bookQrCode = null;
                            }),
                          ),
                          const SizedBox(height: 12),
                          _LearningModeCard(
                            icon: Icons.qr_code_scanner_rounded,
                            title: 'Номын QR код',
                            subtitle: 'Номоо уншуулж үргэлжлүүл',
                            selected: _bookQrMode,
                            onTap: () => setState(() => _bookQrMode = true),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (_bookQrMode) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFDDDFE9)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Өөрийн номын QR кодыг уншуулна уу',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: _ink,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _bookQrCode == null
                                    ? 'Камер нээгээд номын QR кодыг камерын дунд байрлуул.'
                                    : 'Код: $_bookQrCode',
                                style: const TextStyle(
                                  fontSize: 13,
                                  height: 1.4,
                                  color: Color(0xFF68708A),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: FilledButton.icon(
                                      onPressed: _showQrScanner,
                                      icon: const Icon(Icons.qr_code_scanner),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: _red,
                                        minimumSize: const Size(0, 48),
                                      ),
                                      label: const Text('QR уншуулах'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton.outlined(
                                    onPressed: _showManualCode,
                                    tooltip: 'Код гараар оруулах',
                                    icon: const Icon(Icons.keyboard_rounded),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 3,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 1.05,
                          children: levels.map((level) {
                            return Material(
                              color: level.$1 == 'HSK3'
                                  ? const Color(0xFFFFF1E7)
                                  : (level.$1 == 'HSK2' || level.$1 == 'HSK6'
                                        ? const Color(0xFFF0F1F7)
                                        : Colors.white),
                              borderRadius: BorderRadius.circular(20),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () => _openLevel(level.$1, level.$2),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: const Color(0xFFDDDFE9),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        level.$1,
                                        style: const TextStyle(
                                          fontFamily: 'serif',
                                          fontSize: 23,
                                          color: _ink,
                                        ),
                                      ),
                                      Text(
                                        '${level.$3}\n${level.$4}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          height: 1.25,
                                          color: Color(0xFF68708A),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailScreen() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _CircleBack(onTap: () => setState(() => _screen = 1)),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFEFF7),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: const Color(0xFFDCDEEA)),
                    ),
                    child: Text(
                      '$_level · ${_levelName.toUpperCase()}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                '$_level түвшин',
                style: _pageTitleStyle(fontSize: 40, height: 1.1),
              ),
              const SizedBox(height: 7),
              const Text(
                '150 үг · Анхан шат',
                style: TextStyle(color: Color(0xFF68708A)),
              ),
              const SizedBox(height: 22),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Өнөөдрийн зорилго', style: TextStyle(fontSize: 12)),
                  Text(
                    '18%',
                    style: TextStyle(fontSize: 12, color: Color(0xFF68708A)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: const LinearProgressIndicator(
                  value: .18,
                  minHeight: 8,
                  backgroundColor: Color(0xFFE9EAE4),
                  color: _red,
                ),
              ),
              const SizedBox(height: 22),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _ink,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x29070E26),
                      blurRadius: 24,
                      offset: Offset(0, 12),
                    ),
                  ],
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ӨНӨӨДРИЙН ХАНЗАА',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                        color: Color(0xFFF1BCC7),
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      '你好',
                      style: TextStyle(
                        fontSize: 48,
                        height: 1.15,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'nǐ hǎo · Сайн уу?',
                      style: TextStyle(fontSize: 14, color: Color(0xFFE1E2EC)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _DetailItem('Хэлний дадлага', '12 хичээл'),
              const SizedBox(height: 8),
              _DetailItem('Ханзын тренажер', '150 үг'),
              const SizedBox(height: 8),
              const _DetailItem('Сонсож ойлгох', ''),
              const SizedBox(height: 20),
              const Text(
                'СУРЧ БУЙ ХИЧЭЭЛИЙНХЭЭ ДУГААР СОНГОНО УУ',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: Color(0xFF858B84),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(_lessonCount, (index) {
                  final number = index + 1;
                  final selected = number == _lesson;
                  return SizedBox(
                    width: 68,
                    height: 48,
                    child: FilledButton(
                      onPressed: () => setState(() => _lesson = number),
                      style: FilledButton.styleFrom(
                        backgroundColor: selected ? _ink : Colors.white,
                        foregroundColor: selected ? Colors.white : _ink,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: selected ? _ink : const Color(0xFFDDDFE9),
                          ),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: Text('$number'),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: () => setState(() => _screen = 3),
                  style: FilledButton.styleFrom(
                    backgroundColor: _ink,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Хичээл үзэх',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLessonScreen() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _CircleBack(onTap: () => setState(() => _screen = 2)),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFEFF7),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$_level · ХИЧЭЭЛ $_lesson',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text('Хичээл $_lesson', style: _pageTitleStyle(fontSize: 40)),
            const SizedBox(height: 7),
            Text(
              _level == 'HSK1'
                  ? 'Шинэ үг, сонсгол, уншилт, бичих'
                  : 'Хичээл дэлгэрэнгүй',
              style: const TextStyle(color: Color(0xFF68708A)),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: _level == 'HSK1'
                  ? ListView.separated(
                      padding: const EdgeInsets.only(bottom: 18),
                      itemCount: _hsk1Sections().length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final section = _hsk1Sections()[index];
                        return _HskSectionCard(
                          section: section,
                          number: index + 1,
                          onTap: () => setState(() {
                            _selectedSection = index;
                            _screen = 4;
                          }),
                        );
                      },
                    )
                  : Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 84,
                            height: 84,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFEFA),
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(
                                color: const Color(0xFFDDDFE9),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              '文',
                              style: TextStyle(
                                fontFamily: 'serif',
                                fontSize: 34,
                                color: _red,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Энэ хичээлийн агуулга',
                            style: TextStyle(color: Color(0xFF68708A)),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionScreen() {
    final section = _hsk1Sections()[_selectedSection];
    final isVocabulary = section.title == 'Шинэ үгс';
    final isListening = section.title == 'Сонсгол';
    final accent = switch (_selectedSection) {
      0 => const Color(0xFFB34359),
      1 => const Color(0xFF3477A5),
      2 => const Color(0xFF3D8065),
      _ => const Color(0xFFB77831),
    };

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _CircleBack(onTap: () => setState(() => _screen = 3)),
                const SizedBox(width: 14),
                Text(
                  'HSK1  ·  ХИЧЭЭЛ $_lesson',
                  style: const TextStyle(
                    color: Color(0xFF68708A),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .18),
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: Icon(section.icon, color: Colors.white, size: 27),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    section.title,
                    style: _pageTitleStyle(fontSize: 32, color: Colors.white),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    section.subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .86),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              section.title == 'Уншилт'
                  ? '${section.tasks.length} мөртэй яриа'
                  : '${section.tasks.length} дасгал',
              style: const TextStyle(
                color: _ink,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: section.tasks.isEmpty
                  ? Center(
                      child: Text(
                        'Энэ хэсгийн материал удахгүй нэмэгдэнэ.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: accent, fontSize: 15),
                      ),
                    )
                  : section.title == 'Уншилт'
                  ? Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF0F2),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .82),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: .12),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.forum_rounded,
                                    color: accent,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '丽丽  ·  王明',
                                        style: TextStyle(
                                          color: _ink,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      SizedBox(height: 2),
                                      Text(
                                        'Харилцан яриа',
                                        style: TextStyle(
                                          color: Color(0xFF68708A),
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(Icons.more_horiz_rounded, color: accent),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: ListView.separated(
                              padding: const EdgeInsets.only(bottom: 8),
                              itemCount: section.tasks.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) => _DialogueBubble(
                                task: section.tasks[index],
                                speaker: index.isEven ? '丽丽' : '王明',
                                isRight: index.isOdd,
                                accent: accent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 12),
                      itemCount: section.tasks.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final task = section.tasks[index];
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFE5E8EF)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: .10),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  '${index + 1}'.padLeft(2, '0'),
                                  style: TextStyle(
                                    color: accent,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      task.hanzi,
                                      style: const TextStyle(
                                        color: _ink,
                                        fontFamily: 'serif',
                                        fontSize: 25,
                                        height: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Pinyin · галиг  ${task.pinyin}',
                                      style: TextStyle(
                                        color: accent,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    if (isVocabulary) ...[
                                      const Text(
                                        'МОНГОЛ УТГА',
                                        style: TextStyle(
                                          color: Color(0xFF68708A),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                    ],
                                    Text(
                                      task.meaning,
                                      style: const TextStyle(
                                        color: Color(0xFF68708A),
                                        fontSize: 14,
                                        height: 1.4,
                                      ),
                                    ),
                                    if (isVocabulary &&
                                        task.exampleHanzi != null) ...[
                                      const SizedBox(height: 12),
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: accent.withValues(alpha: .07),
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                          border: Border.all(
                                            color: accent.withValues(
                                              alpha: .14,
                                            ),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'ЖИШЭЭ ӨГҮҮЛБЭР',
                                              style: TextStyle(
                                                color: accent,
                                                fontSize: 10,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              task.exampleHanzi!,
                                              style: const TextStyle(
                                                color: _ink,
                                                fontFamily: 'serif',
                                                fontSize: 18,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              task.examplePinyin ?? '',
                                              style: TextStyle(
                                                color: accent,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              task.exampleMeaning ?? '',
                                              style: const TextStyle(
                                                color: Color(0xFF596579),
                                                fontSize: 13,
                                                height: 1.35,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (isListening) ...[
                                const SizedBox(width: 8),
                                IconButton.filledTonal(
                                  tooltip: 'Хятадаар сонсох',
                                  onPressed: () => _speakChinese(task.hanzi),
                                  style: IconButton.styleFrom(
                                    backgroundColor: accent.withValues(
                                      alpha: .12,
                                    ),
                                    foregroundColor: accent,
                                  ),
                                  icon: const Icon(Icons.volume_up_rounded),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogueBubble extends StatelessWidget {
  const _DialogueBubble({
    required this.task,
    required this.speaker,
    required this.isRight,
    required this.accent,
  });

  final _HskTask task;
  final String speaker;
  final bool isRight;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final bubbleColor = isRight ? const Color(0xFFD8F2E3) : Colors.white;
    final alignment = isRight
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start;

    return Align(
      alignment: isRight ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * .72,
        ),
        child: Column(
          crossAxisAlignment: alignment,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              child: Text(
                speaker,
                style: const TextStyle(
                  color: Color(0xFF68708A),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              decoration: BoxDecoration(
                color: bubbleColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isRight ? 18 : 5),
                  bottomRight: Radius.circular(isRight ? 5 : 18),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0C10172F),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.hanzi,
                    style: const TextStyle(
                      color: _ink,
                      fontFamily: 'serif',
                      fontSize: 21,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    task.pinyin,
                    style: TextStyle(
                      color: accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    task.meaning,
                    style: const TextStyle(
                      color: Color(0xFF596579),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LearningModeCard extends StatelessWidget {
  const _LearningModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF070E26);
    const red = Color(0xFF711F33);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 116,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: selected ? red : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? red : const Color(0xFFE2E2E9),
              width: selected ? 1.5 : 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: red.withValues(alpha: 0.18),
                      blurRadius: 20,
                      offset: const Offset(0, 7),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFF8A3B4D)
                      : const Color(0xFFF1F1F4),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  icon,
                  size: 28,
                  color: selected ? const Color(0xFFFFF6E7) : ink,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        color: selected ? const Color(0xFFFFF6E7) : ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: selected
                            ? const Color(0xFFEAD8DB)
                            : const Color(0xFF68708A),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFFFFF6E7)
                      : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected
                        ? const Color(0xFFFFF6E7)
                        : const Color(0xFFCACBD4),
                    width: 1.5,
                  ),
                ),
                child: selected
                    ? const Icon(Icons.check_rounded, size: 16, color: red)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QrScannerSheet extends StatefulWidget {
  const _QrScannerSheet({required this.onCode});

  final ValueChanged<String> onCode;

  @override
  State<_QrScannerSheet> createState() => _QrScannerSheetState();
}

class _QrScannerSheetState extends State<_QrScannerSheet> {
  bool _handled = false;

  void _handleCapture(BarcodeCapture capture) {
    if (_handled) return;
    final code = capture.barcodes.firstOrNull?.rawValue;
    if (code == null || code.isEmpty) return;
    _handled = true;
    widget.onCode(code);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(onDetect: _handleCapture),
          Positioned(
            top: 16,
            left: 16,
            child: IconButton.filledTonal(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close),
            ),
          ),
          const Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.only(top: 22),
              child: Text(
                'Номын QR кодыг сканнердэх',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  shadows: [Shadow(blurRadius: 8, color: Colors.black)],
                ),
              ),
            ),
          ),
          Center(
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white, width: 3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthField extends StatelessWidget {
  const _AuthField({
    required this.label,
    required this.hint,
    this.obscure = false,
    this.suffix,
    this.keyboardType,
    this.validator,
  });

  final String label;
  final String hint;
  final bool obscure;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              height: 18 / 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF070E26),
            ),
          ),
          const SizedBox(height: 5),
          TextFormField(
            keyboardType: keyboardType,
            obscureText: obscure,
            validator: validator,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                color: Color(0xFF6D605D),
                fontSize: 14,
              ),
              filled: true,
              fillColor: const Color(0xFFFFF9EE),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(color: Color(0xFFCEBCAD)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(color: Color(0xFFCEBCAD)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(color: Color(0xFF711F33)),
              ),
              suffixIcon: suffix,
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleBack extends StatelessWidget {
  const _CircleBack({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 42,
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFDDDFE9)),
          color: Colors.white,
        ),
        child: const Text(
          '←',
          style: TextStyle(fontSize: 22, color: Color(0xFF070E26)),
        ),
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  const _DetailItem(this.title, this.detail);
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .78),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDDFE9)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 14)),
          detail.isEmpty
              ? Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFE4A47B),
                  ),
                )
              : Text(
                  detail,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF68708A),
                  ),
                ),
        ],
      ),
    );
  }
}

class _HskTask {
  const _HskTask(
    this.hanzi,
    this.pinyin,
    this.meaning, {
    this.exampleHanzi,
    this.examplePinyin,
    this.exampleMeaning,
  });

  final String hanzi;
  final String pinyin;
  final String meaning;
  final String? exampleHanzi;
  final String? examplePinyin;
  final String? exampleMeaning;
}

class _HskSection {
  const _HskSection(this.title, this.subtitle, this.icon, this.tasks);

  final String title;
  final String subtitle;
  final IconData icon;
  final List<_HskTask> tasks;
}

class _HskSectionCard extends StatelessWidget {
  const _HskSectionCard({
    required this.section,
    required this.number,
    required this.onTap,
  });

  final _HskSection section;
  final int number;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = switch (number) {
      1 => const Color(0xFFB34359),
      2 => const Color(0xFF3477A5),
      3 => const Color(0xFF3D8065),
      _ => const Color(0xFFB77831),
    };

    return Material(
      color: Colors.white,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 116),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE5E8EF)),
          ),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: .11),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(section.icon, color: accent, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      section.title,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      section.subtitle,
                      style: const TextStyle(
                        color: Color(0xFF68708A),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${section.tasks.length} дасгал',
                      style: TextStyle(
                        color: accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_ios_rounded, color: accent, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _AssistantMessage {
  const _AssistantMessage(this.text, {required this.isUser});

  final String text;
  final bool isUser;
}

class _CharacterAssistantSheet extends StatefulWidget {
  const _CharacterAssistantSheet({
    required this.level,
    required this.lesson,
    required this.topic,
  });

  final String level;
  final int lesson;
  final String topic;

  @override
  State<_CharacterAssistantSheet> createState() =>
      _CharacterAssistantSheetState();
}

class _CharacterAssistantSheetState extends State<_CharacterAssistantSheet> {
  static const _names = ['Рyби', 'Бүжин'];
  static const _assets = [
    'assets/character_lili.png',
    'assets/character_xiaomei.png',
  ];
  static const _colors = [Color(0xFFB34359), Color(0xFF3477A5)];

  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  final _messages = <_AssistantMessage>[];
  int _characterIndex = 0;

  @override
  void initState() {
    super.initState();
    _messages.add(
      _AssistantMessage(
        'Сайн уу! Би ${_names[_characterIndex]} байна. ${widget.topic}-ийн талаар юу асуух вэ?',
        isUser: false,
      ),
    );
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _answerFor(String question) {
    final normalized = question.toLowerCase();
    if (normalized.contains('үг') || normalized.contains('ханз')) {
      return 'Шинэ үгээ эхлээд ханзаар нь хараад, пиньинь болон утгыг чангаар давтаарай. Дараа нь харахгүйгээр нэг удаа санахыг оролдоорой.';
    }
    if (normalized.contains('сонс')) {
      return 'Эхлээд өгүүлбэрийг бүтнээр нь сонсож, таньсан үгээ тэмдэглээрэй. Дараа нь пиньиньтэй нь тулгаж дахин сонсоход илүү амархан.';
    }
    if (normalized.contains('унш') || normalized.contains('яриа')) {
      return 'Яриаг зүүнээс баруун тийш ээлжээр уншаарай. Эхлээд ханзыг, дараа нь пиньинь ба орчуулгыг харж өгүүлбэрийн утгыг холбоорой.';
    }
    if (normalized.contains('бич')) {
      return 'Ханзны хэсгүүдийг ажиглаад нэг бүрчлэн бичиж давтаарай. Эхлээд загварыг дагаж, дараа нь харалгүй бичихийг оролдоорой.';
    }
    if (normalized.contains('тайлбар') || normalized.contains('энэ хэсэг')) {
      return switch (widget.topic) {
        'Шинэ үгс' => 'Энэ хэсэгт хичээлд хэрэгтэй үгс байна. Ханз бүрийн пиньинь, монгол утгыг хамтад нь цээжлээрэй.',
        'Сонсгол' => 'Энэ хэсэг сонсож ойлгох дадлага. Гол үгийг олж сонсоод, өгүүлбэрийн утгыг таамаглаарай.',
        'Уншилт' => 'Энэ бол богино харилцан яриа. Хоёр дүрийн ээлжийг дагаж уншаад, мөр бүрийн утгыг холбож ойлгоорой.',
        'Бичих' => 'Энэ хэсэгт ханзыг бичиж тогтооно. Загварыг ажиглан бичээд, дараа нь өөрөө сэргээн бичээрэй.',
        _ =>
          '${widget.level} түвшний ${widget.lesson}-р хичээл дээрээ нэг хэсгийг сонгоод эхлээрэй. Би үг, сонсгол, уншилт, бичих талаар тусалж чадна.',
      };
    }
    if (normalized.contains('дараа') || normalized.contains('эхлэх')) {
      return 'Эхлээд “Шинэ үгс”-ээ үзээд, дараа нь сонсгол болон уншилтаар сурсан үгээ бататгаарай. Эцэст нь бичих дасгалаа хийгээрэй.';
    }
    return 'Би ${widget.level} түвшний ${widget.lesson}-р хичээл болон “${widget.topic}” хэсэгт тань тусалж чадна. Шинэ үг, сонсгол, уншилт эсвэл бичих талаар асуугаарай.';
  }

  void _send([String? suggestion]) {
    final question = (suggestion ?? _inputController.text).trim();
    if (question.isEmpty) return;
    setState(() {
      _messages
        ..add(_AssistantMessage(question, isUser: true))
        ..add(_AssistantMessage(_answerFor(question), isUser: false));
      _inputController.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final sheetHeight = (media.size.height - media.viewInsets.bottom - 24)
        .clamp(360.0, media.size.height * .86)
        .toDouble();

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Container(
        height: sheetHeight,
        decoration: const BoxDecoration(
          color: _cream,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 12, 12),
              child: Row(
                children: [
                  _CharacterAvatar(characterIndex: _characterIndex, size: 48),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_names[_characterIndex]} · BunBun туслах',
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${widget.level} · ${widget.topic}',
                          style: const TextStyle(
                            color: Color(0xFF68708A),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Хаах',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: List.generate(2, (index) {
                  final selected = index == _characterIndex;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: index == 0 ? 8 : 0),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => setState(() => _characterIndex = index),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? _colors[index].withValues(alpha: .10)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: selected
                                  ? _colors[index]
                                  : const Color(0xFFE5E8EF),
                            ),
                          ),
                          child: Row(
                            children: [
                              _CharacterAvatar(characterIndex: index, size: 34),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _names[index],
                                  style: TextStyle(
                                    color: _ink,
                                    fontSize: 13,
                                    fontWeight: selected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (selected)
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 17,
                                  color: _colors[index],
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                itemCount: _messages.length,
                itemBuilder: (context, index) => _AssistantChatBubble(
                  message: _messages[index],
                  characterIndex: _characterIndex,
                ),
              ),
            ),
            SizedBox(
              height: 42,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                children: [
                  _AssistantSuggestion(
                    label: 'Энэ хэсгийг тайлбарла',
                    onTap: () => _send('Энэ хэсгийг тайлбарла'),
                  ),
                  const SizedBox(width: 8),
                  _AssistantSuggestion(
                    label: 'Үг яаж цээжлэх вэ?',
                    onTap: () => _send('Үг яаж цээжлэх вэ?'),
                  ),
                  const SizedBox(width: 8),
                  _AssistantSuggestion(
                    label: 'Дараа нь яах вэ?',
                    onTap: () => _send('Дараа нь яах вэ?'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
              child: TextField(
                controller: _inputController,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(
                  hintText: 'Асуултаа бичээрэй...',
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: IconButton.filled(
                    tooltip: 'Илгээх',
                    onPressed: _send,
                    icon: const Icon(Icons.arrow_upward_rounded),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CharacterAvatar extends StatelessWidget {
  const _CharacterAvatar({required this.characterIndex, required this.size});

  final int characterIndex;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = _CharacterAssistantSheetState._colors[characterIndex];
    final name = _CharacterAssistantSheetState._names[characterIndex];
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: .45), width: 1.5),
      ),
      child: ClipOval(
        child: Image.asset(
          _CharacterAssistantSheetState._assets[characterIndex],
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => ColoredBox(
            color: color.withValues(alpha: .13),
            child: Center(
              child: Text(
                name.characters.first,
                style: TextStyle(
                  color: color,
                  fontSize: size * .42,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AssistantChatBubble extends StatelessWidget {
  const _AssistantChatBubble({
    required this.message,
    required this.characterIndex,
  });

  final _AssistantMessage message;
  final int characterIndex;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            _CharacterAvatar(characterIndex: characterIndex, size: 28),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: isUser ? const Color(0xFFD8F2E3) : Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                message.text,
                style: const TextStyle(color: _ink, fontSize: 13, height: 1.45),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AssistantSuggestion extends StatelessWidget {
  const _AssistantSuggestion({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      onPressed: onTap,
      label: Text(label),
      labelStyle: const TextStyle(fontSize: 12, color: _ink),
      backgroundColor: Colors.white,
      side: const BorderSide(color: Color(0xFFE5E8EF)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }
}
