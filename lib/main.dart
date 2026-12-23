import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

late SharedPreferences sp;
Map<String, dynamic> db = {};
double font = 18;
bool night = true;

const names = ['The Laws of Human Nature', 'The Art of Persuasion', 'The Courage to Be Disliked',
  'Talking with Psychopaths and Savages', 'The 48 Laws of Power', 'The Psychology of Money',
  'Rich Dad Poor Dad', 'The Art of Public Speaking', 'How to Win Friends and Influence People',
  'Atomic Habits', 'Influence', 'RS BOOK: THE PSYCHOLOGY'];
const tint = [Colors.purpleAccent, Colors.amber, Colors.white70, Color(0xFFB00000),
  Colors.deepOrange, Colors.greenAccent, Color(0xFFD4AF37), Colors.yellow,
  Colors.blueAccent, Colors.white, Colors.pinkAccent, Colors.red];

String cover(int b) => b == 11 ? 'assets/b11.webp' : 'assets/b$b.jpg';
List chapters(int b) => db['${b + 1}'] ?? [];
void go(BuildContext c, Widget w) => Navigator.push(c, MaterialPageRoute(builder: (_) => w));

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  sp = await SharedPreferences.getInstance();
  db = jsonDecode(await rootBundle.loadString('assets/books.json'));
  font = sp.getDouble('font') ?? 18;
  night = sp.getBool('night') ?? true;
  runApp(MaterialApp(debugShowCheckedModeBanner: false,
    theme: ThemeData(brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0F0F1A)),
    home: const Intro()));
}

class Intro extends StatefulWidget {
  const Intro({super.key});
  @override
  State<Intro> createState() => _Intro();
}

class _Intro extends State<Intro> with SingleTickerProviderStateMixin {
  late final c = AnimationController(vsync: this, duration: const Duration(seconds: 13));
  bool done = false;
  void next() {
    if (done || !mounted) return;
    done = true;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Home()));
  }
  @override
  void initState() { super.initState(); c.forward().then((_) => next()); }
  @override
  void dispose() { c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    body: SafeArea(child: AnimatedBuilder(animation: c, builder: (_, __) {
      final i = (c.value * 13).floor().clamp(0, 12).toInt();
      final color = i == 0 ? Colors.pinkAccent : tint[i - 1];
      final glow = 8 + 12 * sin(c.value * 13 * 2 * pi).abs();
      final shake = i == 4 ? sin(c.value * 900) * 6 : 0.0;
      return Column(children: [
        Align(alignment: Alignment.topRight,
          child: TextButton(onPressed: next, child: const Text('Skip'))),
        Expanded(child: Padding(padding: const EdgeInsets.all(24),
          child: Image.asset(i == 0 ? 'assets/logo.png' : cover(i - 1)))),
        Text(i == 0 ? 'RS Book' : names[i - 1],
          textAlign: TextAlign.center, style: TextStyle(color: color, fontSize: 20)),
        Transform.translate(offset: Offset(shake, 0), child: Container(
          margin: const EdgeInsets.all(30),
          decoration: BoxDecoration(boxShadow: [BoxShadow(color: color, blurRadius: glow)]),
          child: LinearProgressIndicator(value: c.value, minHeight: 8,
            color: color, backgroundColor: Colors.white12))),
      ]);
    })));
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _Home();
}

class _Home extends State<Home> with SingleTickerProviderStateMixin {
  late final c = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  String q = '';
  @override
  void dispose() { c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final ids = [for (var i = 0; i < names.length; i++)
      if (names[i].toLowerCase().contains(q.toLowerCase())) i];
    final total = List.generate(12, (i) => chapters(i).length).fold<int>(0, (a, b) => a + b);
    return Scaffold(
      appBar: AppBar(title: Row(children: [
        ClipOval(child: Image.asset('assets/logo.png', width: 38)),
        const SizedBox(width: 10), const Text('RS Book')])),
      body: Column(children: [
        Text('12টা বই • $totalটা অধ্যায়'),
        Padding(padding: const EdgeInsets.all(12), child: TextField(
          decoration: const InputDecoration(hintText: 'বই খুঁজুন', prefixIcon: Icon(Icons.search)),
          onChanged: (v) => setState(() => q = v))),
        Expanded(child: GridView.builder(
          itemCount: ids.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, childAspectRatio: .6),
          itemBuilder: (_, n) {
            final i = ids[n];
            return GestureDetector(
              onTap: () => go(context, ChapterList(i)),
              child: AnimatedBuilder(animation: c,
                builder: (_, w) => Transform.translate(
                  offset: Offset(0, sin(c.value * 2 * pi + i) * 5), child: w),
                child: Column(children: [
                  Expanded(child: Container(
                    margin: const EdgeInsets.all(10),
                    decoration: BoxDecoration(boxShadow: [
                      BoxShadow(color: tint[i].withOpacity(.5), blurRadius: 16)]),
                    child: Image.asset(cover(i)))),
                  Text('${chapters(i).length}টা অধ্যায়'),
                ])));
          })),
      ]));
  }
}

class ChapterList extends StatefulWidget {
  final int book;
  const ChapterList(this.book, {super.key});
  @override
  State<ChapterList> createState() => _ChapterList();
}

class _ChapterList extends State<ChapterList> {
  String q = '';
  Future<void> open(int p) async {
    await Navigator.push(context,
      MaterialPageRoute(builder: (_) => Reader(widget.book, p)));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final list = chapters(widget.book);
    final last = sp.getInt('p${widget.book}') ?? 0;
    return Scaffold(
      appBar: AppBar(title: Text(names[widget.book], style: const TextStyle(fontSize: 15))),
      body: ListView(children: [
        SizedBox(height: 180, child: Image.asset(cover(widget.book))),
        if (last > 0 && last <= list.length)
          ListTile(leading: const Icon(Icons.bookmark, color: Colors.amber),
            title: const Text('পড়া চালিয়ে যান'), onTap: () => open(last)),
        Padding(padding: const EdgeInsets.all(12), child: TextField(
          decoration: const InputDecoration(hintText: 'অধ্যায় খুঁজুন'),
          onChanged: (v) => setState(() => q = v.toLowerCase()))),
        if (list.isEmpty) const Center(child: Text('অধ্যায় এখনো যোগ হয় নাই')),
        for (var i = 0; i < list.length; i++)
          if ('${list[i][1]} ${list[i][2]}'.toLowerCase().contains(q))
            Card(child: ListTile(
              leading: CircleAvatar(child: Text('${list[i][0]}')),
              title: Text(list[i][1], style: const TextStyle(fontSize: 18)),
              subtitle: Text(list[i][2]),
              onTap: () => open(i + 1))),
      ]));
  }
}

class Reader extends StatefulWidget {
  final int book, start;
  const Reader(this.book, this.start, {super.key});
  @override
  State<Reader> createState() => _Reader();
}

class _Reader extends State<Reader> with TickerProviderStateMixin {
  late int p = widget.start;
  late final turn = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
  late final pen = AnimationController(vsync: this);
  int dir = 0;
  bool busy = false;
  List get list => chapters(widget.book);

  @override
  void initState() { super.initState(); write(); }
  @override
  void dispose() { turn.dispose(); pen.dispose(); super.dispose(); }

  void write() {
    final words = p == 0 ? 1 : list[p - 1].join(' ').split(' ').length;
    pen.duration = Duration(milliseconds: words * 60);
    pen.forward(from: 0);
    sp.setInt('p${widget.book}', p);
  }

  Future<void> flip(int d) async {
    if (busy || p + d < 0 || p + d > list.length) return;
    busy = true;
    setState(() => dir = d);
    await turn.forward(from: 0);
    if (!mounted) return;
    setState(() { p += d; dir = 0; busy = false; pen.value = 0; });
    write();
  }

  Widget page(int n, double w) {
    final bg = night ? const Color(0xFF17141C) : const Color(0xFFFFF8E7);
    final ink = night ? Colors.white : Colors.black87;
    if (n == 0) {
      return Container(color: Colors.black, child: Center(child: Image.asset(cover(widget.book))));
    }
    final x = list[n - 1];
    const heads = ['📖 গল্প', '💡 মূল কথা', '🔍 বিস্তারিত', '🎯 উদাহরণ',
      '✅ জীবনে প্রয়োগ', '⚠️ সতর্কতা', '🏆 শেষ কথা'];
    var left = (x.join(' ').split(' ').length * w).ceil();
    Widget text(String s, double size, Color color) {
      final words = s.split(' ');
      final k = left.clamp(0, words.length).toInt();
      left -= k;
      return Text.rich(TextSpan(children: [
        TextSpan(text: words.take(k).join(' ')),
        TextSpan(text: '${k > 0 ? ' ' : ''}${words.skip(k).join(' ')}',
          style: const TextStyle(color: Colors.transparent)),
      ]), textAlign: TextAlign.center,
        style: TextStyle(fontSize: size, height: 1.6, color: color));
    }
    return Container(color: bg, child: ListView(
      key: ValueKey(n), padding: const EdgeInsets.all(16), children: [
        Text('অধ্যায় ${x[0]}', textAlign: TextAlign.center, style: TextStyle(color: ink)),
        text(x[1], font + 8, night ? const Color(0xFFD4AF37) : Colors.brown),
        text(x[2], font - 2, ink),
        for (var i = 0; i < 7; i++)
          Container(
            margin: const EdgeInsets.only(top: 12), padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20),
              color: (i == 4 ? Colors.green : i == 5 ? Colors.red : Colors.amber).withOpacity(.13)),
            child: Column(children: [
              Text(heads[i], style: TextStyle(color: ink, fontWeight: FontWeight.bold)),
              text(x[i + 3], i == 1 || i == 6 ? font + 4 : font, ink),
            ])),
      ]));
  }

  @override
  Widget build(BuildContext context) {
    void size(double d) {
      setState(() => font = (font + d).clamp(14.0, 28.0).toDouble());
      sp.setDouble('font', font);
    }
    return Scaffold(
      appBar: AppBar(actions: [
        TextButton(onPressed: () => size(-2), child: const Text('A-')),
        TextButton(onPressed: () => size(2), child: const Text('A+')),
        IconButton(icon: const Icon(Icons.dark_mode), onPressed: () {
          setState(() => night = !night); sp.setBool('night', night); }),
      ]),
      body: Column(children: [
        Expanded(child: LayoutBuilder(builder: (_, box) => GestureDetector(
          onTapUp: (t) {
            if (p > 0 && pen.value < 1) { pen.value = 1; return; }
            flip(t.localPosition.dx > box.maxWidth / 2 ? 1 : -1);
          },
          onHorizontalDragEnd: (t) {
            final v = t.primaryVelocity ?? 0;
            if (v != 0) flip(v < 0 ? 1 : -1);
          },
          child: AnimatedBuilder(animation: Listenable.merge([turn, pen]), builder: (_, __) {
            if (dir == 0) return SizedBox.expand(child: page(p, pen.value));
            final t = dir == 1 ? turn.value : 1 - turn.value;
            return Stack(fit: StackFit.expand, children: [
              dir == 1 ? page(p + 1, 0) : page(p, 1),
              Transform(alignment: Alignment.centerLeft,
                transform: Matrix4.identity()..setEntry(3, 2, .001)..rotateY(t * pi / 2),
                child: dir == 1 ? page(p, 1) : page(p - 1, 0)),
            ]);
          })))),
        Padding(padding: const EdgeInsets.all(8), child: Text('${p + 1} / ${list.length + 1}')),
      ]));
  }
}
