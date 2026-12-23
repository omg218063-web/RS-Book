import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

late SharedPreferences sp;
Map<String, dynamic> db = {};
double font = 18;
const bg = Color(0xFF06251D), panel = Color(0xFF0C3328);
const gold = Color(0xFFE0B656), cream = Color(0xFFF5E9C8);

const names = ['The Laws of Human Nature', 'The Art of Persuasion', 'The Courage to Be Disliked',
  'Talking with Psychopaths and Savages', 'The 48 Laws of Power', 'The Psychology of Money',
  'Rich Dad Poor Dad', 'The Art of Public Speaking', 'How to Win Friends and Influence People',
  'Atomic Habits', 'Influence', 'RS BOOK: THE PSYCHOLOGY'];
const manga = ['family', 'friends', 'office', 'alone_thinking', 'crowd', 'mind_game',
  'manipulation_mask', 'dark_psychology', 'power', 'betrayal', 'secret_talk', 'enemy_smile',
  'alone_sad', 'alone_confident', 'teacher', 'argument', 'listening', 'helping', 'money',
  'habit', 'fear', 'anger_control', 'happy_talk', 'surprised', 'leader', 'reading',
  'success', 'failure', 'respect', 'silence'];

String cover(int b) => b == 11 ? 'assets/b11.webp' : 'assets/b$b.jpg';
List chapters(int b) => db['${b + 1}'] ?? [];

Widget art(int b, int i, {double? w, double? h}) => Image.asset(
  'assets/manga/${manga[(b * 7 + i) % manga.length]}.webp',
  width: w, height: h, fit: BoxFit.cover,
  errorBuilder: (_, __, ___) => Image.asset(cover(b), width: w, height: h, fit: BoxFit.cover));

Route<void> flip(Widget page) => PageRouteBuilder<void>(
  transitionDuration: const Duration(milliseconds: 700),
  pageBuilder: (_, __, ___) => page,
  transitionsBuilder: (_, a, __, child) => AnimatedBuilder(animation: a, child: child,
    builder: (_, w) => Transform(alignment: Alignment.centerLeft,
      transform: Matrix4.identity()..setEntry(3, 2, .001)
        ..rotateY((1 - Curves.easeInOut.transform(a.value)) * pi / 2),
      child: w)));
void go(BuildContext c, Widget w) => Navigator.push(c, flip(w));

Widget goldButton(String t, VoidCallback? f) => Padding(
  padding: const EdgeInsets.all(8),
  child: ElevatedButton(onPressed: f, style: ElevatedButton.styleFrom(
    backgroundColor: gold, foregroundColor: bg,
    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20)),
    child: Text(t, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))));

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  sp = await SharedPreferences.getInstance();
  db = jsonDecode(await rootBundle.loadString('assets/books.json'));
  font = sp.getDouble('font') ?? 18;
  runApp(MaterialApp(debugShowCheckedModeBanner: false,
    theme: ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: bg,
      appBarTheme: const AppBarTheme(backgroundColor: bg, foregroundColor: gold)),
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
    Navigator.pushReplacement(context, flip(const Home()));
  }
  @override
  void initState() { super.initState(); c.forward().then((_) => next()); }
  @override
  void dispose() { c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(body: SafeArea(child: AnimatedBuilder(
    animation: c, builder: (_, __) {
      final i = min(12, (c.value * 13).floor());
      return Column(children: [
        Align(alignment: Alignment.topRight,
          child: TextButton(onPressed: next, child: const Text('Skip'))),
        Expanded(child: Padding(padding: const EdgeInsets.all(24),
          child: Image.asset(i == 0 ? 'assets/logo.png' : cover(i - 1)))),
        Padding(padding: const EdgeInsets.all(30),
          child: LinearProgressIndicator(value: c.value, minHeight: 8, color: gold)),
      ]);
    })));
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _Home();
}

class _Home extends State<Home> {
  String q = '';
  @override
  Widget build(BuildContext context) {
    final ids = [for (var i = 0; i < names.length; i++)
      if (names[i].toLowerCase().contains(q.toLowerCase())) i];
    return Scaffold(
      appBar: AppBar(title: const Text('RS Book')),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(12), child: TextField(
          decoration: const InputDecoration(hintText: 'বই খুঁজুন', prefixIcon: Icon(Icons.search)),
          onChanged: (v) => setState(() => q = v))),
        Expanded(child: GridView.builder(
          itemCount: ids.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, childAspectRatio: .66),
          itemBuilder: (_, n) => GestureDetector(
            onTap: () => go(context, BookPage(ids[n])),
            child: Padding(padding: const EdgeInsets.all(10),
              child: Image.asset(cover(ids[n])))))),
      ]));
  }
}

class BookPage extends StatelessWidget {
  final int b;
  const BookPage(this.b, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: SafeArea(child: Column(children: [
      Expanded(child: Padding(padding: const EdgeInsets.all(20), child: Image.asset(cover(b)))),
      Text(names[b], textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 24, color: cream)),
      const SizedBox(height: 8),
      Text('${chapters(b).length}টা অধ্যায় • নিজে পড়ো', style: const TextStyle(color: gold)),
      SizedBox(width: double.infinity,
        child: goldButton('📖 পড়া শুরু করো', () => go(context, Contents(b)))),
    ])));
}

class Contents extends StatefulWidget {
  final int b;
  const Contents(this.b, {super.key});
  @override
  State<Contents> createState() => _Contents();
}

class _Contents extends State<Contents> {
  String q = '';
  Future<void> open(int i) async {
    await Navigator.push(context, flip(ChapterPage(widget.b, i)));
    if (mounted) setState(() {});
  }
  @override
  Widget build(BuildContext context) {
    final b = widget.b;
    final list = chapters(b);
    final last = sp.getInt('p$b') ?? -1;
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text('সূচিপত্র')),
      body: ListView(padding: const EdgeInsets.all(10), children: [
        Text(names[b], textAlign: TextAlign.center, style: const TextStyle(color: cream)),
        TextField(decoration: const InputDecoration(hintText: 'অধ্যায় খুঁজুন'),
          onChanged: (v) => setState(() => q = v.toLowerCase())),
        if (last >= 0 && last < list.length)
          goldButton('পড়া চালিয়ে যাও', () => open(last)),
        if (list.isEmpty) const Padding(padding: EdgeInsets.all(30),
          child: Text('অধ্যায় এখনো যোগ হয় নাই', textAlign: TextAlign.center)),
        for (var i = 0; i < list.length; i++)
          if ('${list[i][1]} ${list[i][2]}'.toLowerCase().contains(q))
            GestureDetector(onTap: () => open(i), child: Container(
              margin: const EdgeInsets.only(top: 10), padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: panel,
                border: Border.all(color: gold), borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                ClipRRect(borderRadius: BorderRadius.circular(10),
                  child: art(b, i, w: 80, h: 80)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('অধ্যায় ${list[i][0]}', style: const TextStyle(color: gold)),
                  Text(list[i][1], style: const TextStyle(fontSize: 19, color: cream)),
                  const Text('📖 নিজে পড়ো', style: TextStyle(color: gold)),
                ])),
                const Icon(Icons.arrow_forward, color: gold),
              ]))),
      ]));
  }
}

class ChapterPage extends StatefulWidget {
  final int b, i;
  const ChapterPage(this.b, this.i, {super.key});
  @override
  State<ChapterPage> createState() => _ChapterPage();
}

class _ChapterPage extends State<ChapterPage> {
  @override
  void initState() { super.initState(); sp.setInt('p${widget.b}', widget.i); }
  void size(double d) {
    setState(() => font = (font + d).clamp(14.0, 28.0).toDouble());
    sp.setDouble('font', font);
  }
  Widget para(String s) => Padding(padding: const EdgeInsets.only(bottom: 16),
    child: Text(s, style: TextStyle(fontSize: font, height: 1.8, color: cream)));
  Widget head(String s) => Padding(padding: const EdgeInsets.symmetric(vertical: 14),
    child: Text('— $s —', textAlign: TextAlign.center,
      style: TextStyle(fontSize: font + 4, color: gold, fontWeight: FontWeight.bold)));

  @override
  Widget build(BuildContext context) {
    final b = widget.b, i = widget.i;
    final list = chapters(b);
    final x = list[i];
    void move(int n) => Navigator.pushReplacement(context, flip(ChapterPage(b, n)));
    return Scaffold(
      appBar: AppBar(actions: [
        TextButton(onPressed: () => size(-2), child: const Text('A-')),
        TextButton(onPressed: () => size(2), child: const Text('A+')),
      ]),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Text('অধ্যায় ${x[0]}', textAlign: TextAlign.center, style: const TextStyle(color: gold)),
        Text(x[1], textAlign: TextAlign.center,
          style: TextStyle(fontSize: font + 11, color: gold, fontWeight: FontWeight.bold)),
        Text('📖 নিজে পড়ো • ${names[b]}', textAlign: TextAlign.center,
          style: const TextStyle(color: cream)),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(border: Border.all(color: gold, width: 2),
            borderRadius: BorderRadius.circular(16)),
          child: ClipRRect(borderRadius: BorderRadius.circular(14),
            child: art(b, i, h: 250, w: double.infinity))),
        const SizedBox(height: 18),
        para(x[3]), para(x[5]), para(x[6]),
        head('গল্পের মানে'), para(x[4]),
        head('আজকের অনুশীলন'), para(x[7]),
        head('মনে রাখার কথা'), para(x[8]), para(x[9]),
        if (i + 1 < list.length) goldButton('পরের অধ্যায় →', () => move(i + 1)),
        if (i > 0) goldButton('← আগের অধ্যায়', () => move(i - 1)),
        Text('অধ্যায় ${i + 1} / ${list.length}', textAlign: TextAlign.center),
      ]));
  }
}
