import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'more.dart';

late SharedPreferences sp;
final dark = ValueNotifier(false);
final fontSize = ValueNotifier(18.0);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  sp = await SharedPreferences.getInstance();
  dark.value = sp.getBool('dark') ?? false;
  fontSize.value = sp.getDouble('font') ?? 18;
  runApp(ValueListenableBuilder<bool>(
    valueListenable: dark,
    builder: (_, d, __) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.deepPurple,
          brightness: d ? Brightness.dark : Brightness.light),
      home: const Home(),
    ),
  ));
}

class Book {
  final String title, author, icon, font;
  final Color a, b, ink;
  final double spacing;
  final bool italic;
  const Book(this.title, this.author, this.icon, this.a, this.b, this.ink,
      this.font, this.spacing, [this.italic = false]);
}

const books = [
  Book('THE LAWS OF\nHUMAN NATURE', 'Robert Greene', '👁️', Color(0xFF1B0A2E), Color(0xFF6A1B9A), Color(0xFFFFD54F), 'serif', 1),
  Book('The Art of\nPERSUASION', 'Bob Burg', '🤝', Color(0xFF004D60), Color(0xFF00ACC1), Colors.white, 'serif', 0, true),
  Book('THE COURAGE\nTO BE\nDISLIKED', 'Kishimi & Koga', '🦁', Color(0xFFBF360C), Color(0xFFFF8F00), Color(0xFFFFF8E1), 'sans-serif-condensed', 2),
  Book('TALKING WITH\nPSYCHOPATHS\nAND SAVAGES', 'Christopher Berry-Dee', '🔪', Color(0xFF000000), Color(0xFF4A0000), Color(0xFFFF1744), 'monospace', 0),
  Book('THE 48\nLAWS OF\nPOWER', 'Robert Greene', '👑', Color(0xFF8E0000), Color(0xFF050505), Color(0xFFFFC107), 'serif', 3),
  Book('THE\nPSYCHOLOGY\nOF MONEY', 'Morgan Housel', '💰', Color(0xFF00391F), Color(0xFF2E7D32), Color(0xFFFFE082), 'serif', 0),
  Book('RICH DAD\nPOOR DAD', 'Robert Kiyosaki', '🏦', Color(0xFF4A148C), Color(0xFFD81B60), Color(0xFFFFEB3B), 'sans-serif-black', 1),
  Book('The Art of\nPublic\nSpeaking', 'Dale Carnegie', '🎤', Color(0xFF0D1B5E), Color(0xFF3949AB), Color(0xFFB3E5FC), 'cursive', 0),
  Book('How to Win\nFriends &\nInfluence', 'Dale Carnegie', '😊', Color(0xFFF9A825), Color(0xFFFFEE58), Color(0xFF4E2600), 'casual', 0),
  Book('Atomic\nHabits', 'James Clear', '⚛️', Color(0xFFECE4D4), Color(0xFFD7B87A), Color(0xFF1A1A1A), 'sans-serif-light', 1),
  Book('INFLUENCE', 'Robert Cialdini', '🧲', Color(0xFF01579B), Color(0xFF00897B), Color(0xFFFFFFFF), 'sans-serif-condensed', 4, true),
];

const atomic = 9;
// নাম | কি শিখলা | বাস্তবে কাজ | মনে রাখার লাইন
const data = [
  "ছোট অভ্যাসের বিশাল শক্তি|রোজ ১% উন্নতি সময়ের সাথে বিরাট হয়।|দিনে ২ পাতা পড়া দিয়া শুরু করো।|ফল দেরিতে আসে, কিন্তু জমতে থাকে।",
  "অভ্যাস আর পরিচয়|লক্ষ্যের চেয়ে 'আমি কে হমু' বড়।|কও: আমি পড়ুয়া মানুষ, তারপর সেই মতো চলো।|প্রত্যেক কাজ নতুন পরিচয়ের পক্ষে ভোট।",
  "৪ ধাপে ভালো অভ্যাস|সংকেত, আকাঙ্ক্ষা, কাজ, পুরস্কার।|একটা অভ্যাসের ৪টা ধাপ খাতায় লেখো।|স্পষ্ট, আকর্ষণীয়, সহজ, তৃপ্তিদায়ক করো।",
  "যে লোকটারে ঠিক লাগে নাই|অনেক অভ্যাস না বুইঝাই চলে।|সারাদিনের অভ্যাস লেইখা ভালো-খারাপ দাগ দাও।|আগে খেয়াল, পরে বদল।",
  "নতুন অভ্যাস শুরুর সেরা উপায়|সময়, জায়গা ঠিক করো; পুরান অভ্যাসের সাথে জোড়ো।|'চা খাওয়ার পর ৫ মিনিট পড়মু'।|পুরান অভ্যাসই নতুনটার অ্যালার্ম।",
  "পরিবেশ বড়, অনুপ্রেরণা ছোট|চোখের সামনে যা থাকে তাই বেশি করি।|বই বালিশে রাখো, ফোন দূরে।|ঘর সাজাও, অভ্যাস সাজবে।",
  "আত্মনিয়ন্ত্রণের রহস্য|লোভের সাথে লড়ার চেয়ে এড়ানো সহজ।|ঘুমের ঘরে ফোন নিও না।|খারাপ সংকেত লুকাও।",
  "অভ্যাসরে লোভনীয় করো|পছন্দের কাজের সাথে দরকারি কাজ জোড়ো।|হাঁটার সময়ই শুধু প্রিয় অডিও শোনো।|আগ্রহ থাকলে কাজ টানে।",
  "পরিবার-বন্ধুর প্রভাব|আশেপাশের মানুষের অভ্যাস আমরা নকল করি।|যে দলে ভালো অভ্যাস স্বাভাবিক, সেখানে ভিড়ো।|সঙ্গই অভ্যাস গড়ে।",
  "খারাপ অভ্যাসের কারণ|পিছনে লুকানো চাহিদা থাকে।|বিরক্তিতে স্ক্রল না কইরা একটু হাঁটো।|চাহিদা একই, উপায় বদলাও।",
  "ধীরে চলো, পিছাইও না|পরিকল্পনা আর কাজ এক না; বারবার করলে অভ্যাস হয়।|কোর্স খোঁজা বাদ, আজই ১টা অনুশীলন।|সংখ্যা গোনো, দিন না।",
  "কম কষ্টের সূত্র|মানুষ সহজ পথ নেয়।|রাতেই কাপড়-বই গুছাইয়া রাখো।|ভালো কাজের বাধা কমাও।",
  "দুই মিনিটের নিয়ম|নতুন অভ্যাস ২ মিনিটে শুরু হওয়ার মতো ছোট করো।|'১ ঘণ্টা ব্যায়াম' না, 'জুতা পরা'।|আগে হাজির হও।",
  "ভালোটা অবধারিত, খারাপটা অসম্ভব|একবারের সিদ্ধান্ত বারবার সাহায্য করে।|বেতন পাইলেই অটো সঞ্চয়।|ভবিষ্যতের নিজেরে বাঁইধা রাখো।",
  "আচরণ বদলের মূল নিয়ম|যাতে সাথে সাথে আনন্দ, তা আবার করি।|কাজ শেষে নিজেরে ছোট পুরস্কার দাও।|পুরস্কার পাইলে পুনরাবৃত্তি।",
  "রোজ টিকে থাকা|হিসাব রাখলে উৎসাহ বাড়ে।|ক্যালেন্ডারে টিক দাও।|একদিন বাদ গেলেও পরপর দুইদিন না।",
  "জবাবদিহির সঙ্গী|কেউ দেখলে ফাঁকি কমে।|বন্ধুরে রোজ রিপোর্ট দাও।|ফাঁকির দাম থাকলে ফাঁকি কমে।",
  "প্রতিভার আসল কথা|নিজের স্বভাবের সাথে মানানসই কাজে সুবিধা বেশি।|কোন কাজ তোমার কাছে মজা, পরীক্ষা করো।|নিজের মাঠ বাছো।",
  "গোল্ডিলকস নিয়ম|খুব সহজও না, খুব কঠিনও না—তাতে আগ্রহ থাকে।|অল্প অল্প কইরা কঠিন করো।|বিরক্তিতেও চালাইয়া যাও।",
  "ভালো অভ্যাসের খারাপ দিক|অটো হইয়া গেলে ভুল চোখে পড়ে না।|মাসে একবার নিজেরে যাচাই করো।|অভ্যাস আর চর্চা ও পর্যালোচনা চাই।",
];

List<String>? chaptersOf(int i) => i == atomic ? data : more[i];
int count(int i) => (chaptersOf(i)?.length ?? 1) + 1;

class Cover extends StatelessWidget {
  final Book k;
  const Cover(this.k, {super.key});
  @override
  Widget build(BuildContext context) => FittedBox(
        child: Container(
          width: 200, height: 300, padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [k.a, k.b], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: k.ink.withOpacity(.6), width: 5),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Expanded(child: Center(child: FittedBox(child: Text(k.title,
              textAlign: TextAlign.center,
              style: TextStyle(color: k.ink, fontSize: 30, height: 1.15,
                fontFamily: k.font, letterSpacing: k.spacing, fontWeight: FontWeight.w900,
                fontStyle: k.italic ? FontStyle.italic : FontStyle.normal,
                decoration: TextDecoration.none,
                shadows: const [Shadow(color: Colors.black54, offset: Offset(2, 3), blurRadius: 4)]))))),
            Text(k.icon, style: const TextStyle(fontSize: 72, decoration: TextDecoration.none)),
            const SizedBox(height: 14),
            Text(k.author, style: TextStyle(color: k.ink, fontSize: 14, decoration: TextDecoration.none)),
          ]),
        ),
      );
}

void openBook(BuildContext c, int i, [int? page]) => Navigator.push(c, PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (_, __, ___) => Reader(i, page ?? sp.getInt('p$i') ?? 0),
      transitionsBuilder: (_, a, __, w) => FadeTransition(opacity: a,
          child: ScaleTransition(scale: Tween(begin: .6, end: 1.0)
              .animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)), child: w)),
    ));

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with SingleTickerProviderStateMixin {
  late final c = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  @override
  void dispose() { c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('📚 RS Book', style: TextStyle(fontWeight: FontWeight.w900)), actions: [
          IconButton(icon: const Icon(Icons.search),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Search()))),
          IconButton(icon: const Icon(Icons.dark_mode),
              onPressed: () { dark.value = !dark.value; sp.setBool('dark', dark.value); }),
        ]),
        body: GridView.builder(
          padding: const EdgeInsets.all(8),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: .58),
          itemCount: books.length,
          itemBuilder: (_, i) => GestureDetector(
            onTap: () => openBook(context, i),
            child: Column(children: [
              Expanded(child: Padding(padding: const EdgeInsets.all(8),
                child: AnimatedBuilder(animation: c,
                  builder: (_, child) => Transform.translate(
                      offset: Offset(0, sin(c.value * 2 * pi + i) * 6), child: child),
                  child: Cover(books[i])))),
              Container(height: 12, decoration: const BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Color(0xFFA1683A), Color(0xFF4E2C14)]),
                boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 4))])),
            ]),
          ),
        ),
      );
}

class Reader extends StatefulWidget {
  final int book, start;
  const Reader(this.book, this.start, {super.key});
  @override
  State<Reader> createState() => _ReaderState();
}

class _ReaderState extends State<Reader> with SingleTickerProviderStateMixin {
  late int p = widget.start;
  late final c = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
  int dir = 0;
  bool busy = false;
  double startX = 0;
  int get total => count(widget.book);
  bool can(int d) => p + d >= 0 && p + d < total;
  @override
  void dispose() { c.dispose(); super.dispose(); }

  Future<void> finish(bool turn) async {
    if (dir == 0) return;
    busy = true;
    await c.animateTo(turn ? 1 : 0, curve: Curves.easeInOut);
    if (!mounted) return;
    setState(() { if (turn) p += dir; dir = 0; c.value = 0; busy = false; });
    sp.setInt('p${widget.book}', p);
  }

  void flip(int d) {
    if (busy || !can(d)) return;
    setState(() => dir = d);
    finish(true);
  }

  Widget page(int n) {
    final k = books[widget.book];
    final bg = dark.value ? const Color(0xFF1E1B22) : const Color(0xFFFFF9EC);
    Widget body;
    if (n == 0) {
      body = Cover(k);
    } else if (chaptersOf(widget.book) == null) {
      body = const Center(child: Text('অধ্যায় শীঘ্রই আসছে ✍️', style: TextStyle(fontSize: 22)));
    } else {
      final x = chaptersOf(widget.book)![n - 1].split('|');
      Widget part(String h, String t, Color col) => Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 14), padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: col.withOpacity(.15), borderRadius: BorderRadius.circular(14)),
            child: Text('$h\n$t', style: TextStyle(fontSize: fontSize.value, height: 1.6)));
      body = SingleChildScrollView(key: ValueKey(n), child: Column(children: [
        Text('অধ্যায় $n\n${x[0]}', textAlign: TextAlign.center,
            style: TextStyle(fontSize: fontSize.value + 5, fontWeight: FontWeight.bold)),
        part('💡 কি শিখলা', x[1], Colors.blue),
        part('🛠️ বাস্তবে কাজে লাগাও', x[2], Colors.green),
        part('⭐ মনে রাখো', x[3], Colors.orange),
      ]));
    }
    return Container(color: bg, padding: const EdgeInsets.all(18), child: Column(children: [
      Expanded(child: body),
      Text('${n + 1} / $total'),
    ]));
  }

  @override
  Widget build(BuildContext context) {
    final key = '${widget.book}:$p';
    final marks = sp.getStringList('marks') ?? [];
    void size(double d) {
      setState(() => fontSize.value = (fontSize.value + d).clamp(14.0, 30.0));
      sp.setDouble('font', fontSize.value);
    }
    return Scaffold(
      appBar: AppBar(actions: [
        IconButton(icon: const Icon(Icons.text_decrease), onPressed: () => size(-2)),
        IconButton(icon: const Icon(Icons.text_increase), onPressed: () => size(2)),
        IconButton(icon: Icon(marks.contains(key) ? Icons.bookmark : Icons.bookmark_border),
          onPressed: () {
            marks.contains(key) ? marks.remove(key) : marks.add(key);
            sp.setStringList('marks', marks);
            setState(() {});
          }),
      ]),
      body: SafeArea(child: LayoutBuilder(builder: (_, box) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (t) => flip(t.localPosition.dx > box.maxWidth / 2 ? 1 : -1),
        onHorizontalDragStart: (t) => startX = t.localPosition.dx,
        onHorizontalDragUpdate: (t) {
          if (busy) return;
          final dx = t.localPosition.dx - startX;
          if (dir == 0 && dx != 0 && can(dx < 0 ? 1 : -1)) setState(() => dir = dx < 0 ? 1 : -1);
          if (dir != 0) c.value = (-dx * dir / box.maxWidth).clamp(0.0, 1.0);
        },
        onHorizontalDragEnd: (t) {
          if (!busy) finish(c.value > .25 || -(t.primaryVelocity ?? 0) * dir > 500);
        },
        child: AnimatedBuilder(animation: c, builder: (_, __) {
          if (dir == 0) return SizedBox.expand(child: page(p));
          final turn = dir == 1 ? c.value : 1 - c.value;
          return Stack(fit: StackFit.expand, children: [
            page(dir == 1 ? p + 1 : p),
            Transform(
              alignment: Alignment.centerLeft,
              transform: Matrix4.identity()..setEntry(3, 2, .001)..rotateY(turn * pi / 2),
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(gradient: LinearGradient(
                    colors: [Colors.transparent, Colors.black.withOpacity(.4 * turn)])),
                child: page(dir == 1 ? p : p - 1))),
          ]);
        }),
      ))),
    );
  }
}

class Search extends StatefulWidget {
  const Search({super.key});
  @override
  State<Search> createState() => _SearchState();
}

class _SearchState extends State<Search> {
  String q = '';
  @override
  Widget build(BuildContext context) {
    final marks = sp.getStringList('marks') ?? [];
    final s = q.toLowerCase();
    final items = <Widget>[];
    void add(int b, int p, String title) => items.add(ListTile(
        leading: Text(books[b].icon, style: const TextStyle(fontSize: 28)),
        title: Text(title),
        subtitle: Text(books[b].title.replaceAll('\n', ' ')),
        onTap: () => openBook(context, b, p)));
    if (s.isEmpty) {
      for (final m in marks) {
        final v = m.split(':').map(int.parse).toList();
        add(v[0], v[1], '🔖 পাতা ${v[1] + 1}');
      }
    } else {
      for (var b = 0; b < books.length; b++) {
        if (books[b].title.replaceAll('\n', ' ').toLowerCase().contains(s)) add(b, 0, 'বই খুলো');
        final list = chaptersOf(b) ?? [];
        for (var i = 0; i < list.length; i++) {
          if (list[i].toLowerCase().contains(s)) add(b, i + 1, list[i].split('|')[0]);
        }
      }
    }
    return Scaffold(
      appBar: AppBar(title: TextField(autofocus: true,
          decoration: const InputDecoration(hintText: 'খুঁজো...'),
          onChanged: (v) => setState(() => q = v))),
      body: ListView(children: items),
    );
  }
}
