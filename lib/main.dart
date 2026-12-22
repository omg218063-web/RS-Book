import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'more.dart';
import 'old.dart' show data;

late SharedPreferences sp;
final dark = ValueNotifier(false);
double font = 18;

const names = ['The Laws of Human Nature', 'The Art of Persuasion', 'The Courage to Be Disliked',
  'Talking with Psychopaths and Savages', 'The 48 Laws of Power', 'The Psychology of Money',
  'Rich Dad Poor Dad', 'The Art of Public Speaking', 'How to Win Friends and Influence People',
  'Atomic Habits', 'Influence'];
const glow = [Colors.purpleAccent, Colors.amber, Colors.orangeAccent, Colors.redAccent,
  Colors.deepOrange, Colors.greenAccent, Colors.yellow, Colors.amberAccent,
  Colors.blueAccent, Colors.orange, Colors.red];

List<String>? chapters(int b) => b == 9 ? data : more[b];
int total(int b) => (chapters(b)?.length ?? 0) + 1;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  sp = await SharedPreferences.getInstance();
  dark.value = sp.getBool('dark') ?? true;
  font = sp.getDouble('font') ?? 18;
  runApp(ValueListenableBuilder<bool>(
    valueListenable: dark,
    builder: (_, d, __) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: d ? Brightness.dark : Brightness.light),
      home: const Home())));
}

void open(BuildContext c, int b, [int? p]) => Navigator.push(c, PageRouteBuilder(
  transitionDuration: const Duration(milliseconds: 600),
  pageBuilder: (_, __, ___) => Reader(b, p ?? sp.getInt('p$b') ?? 0),
  transitionsBuilder: (_, a, __, w) => ScaleTransition(
    scale: CurvedAnimation(parent: a, curve: Curves.easeOutBack), child: w)));

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _Home();
}

class _Home extends State<Home> with SingleTickerProviderStateMixin {
  late final c = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  @override
  void dispose() { c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.pinkAccent,
      title: Row(children: [
        ClipOval(child: Image.asset('assets/logo.png', width: 40)),
        const SizedBox(width: 10), const Text('RS Book')]),
      actions: [
        IconButton(icon: const Icon(Icons.search), onPressed: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const Search()))),
        IconButton(icon: const Icon(Icons.dark_mode), onPressed: () {
          dark.value = !dark.value; sp.setBool('dark', dark.value); }),
        IconButton(icon: const Icon(Icons.info_outline), onPressed: () => showAboutDialog(
          context: context, applicationName: 'RS Book v2 - 11 Books')),
      ]),
    body: GridView.builder(
      itemCount: names.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3, childAspectRatio: .58),
      itemBuilder: (_, i) => GestureDetector(
        onTap: () => open(context, i),
        child: Column(children: [
          Expanded(child: Center(child: AnimatedBuilder(
            animation: c,
            builder: (_, w) => Transform.translate(
              offset: Offset(0, sin(c.value * 2 * pi + i) * 6), child: w),
            child: Container(
              margin: const EdgeInsets.all(9),
              decoration: BoxDecoration(boxShadow: [
                BoxShadow(color: glow[i].withOpacity(.6), blurRadius: 16)]),
              child: Image.asset('assets/b$i.jpg'))))),
          Container(height: 10, color: const Color(0xFF6D4020)),
        ]))));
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
  double startX = 0;

  @override
  void initState() { super.initState(); write(); }
  @override
  void dispose() { turn.dispose(); pen.dispose(); super.dispose(); }

  void write() {
    final list = chapters(widget.book);
    final words = p == 0 || list == null ? 1 : list[p - 1].split(RegExp(r'[ |]')).length + 8;
    pen.duration = Duration(milliseconds: words * 110);
    pen.forward(from: 0);
  }

  bool can(int d) => p + d >= 0 && p + d < total(widget.book);

  Future<void> finish(bool go) async {
    if (dir == 0) return;
    busy = true;
    await turn.animateTo(go ? 1 : 0, curve: Curves.easeInOut);
    if (!mounted) return;
    setState(() {
      if (go) { p += dir; pen.value = 0; }
      dir = 0; turn.value = 0; busy = false;
    });
    if (go) { sp.setInt('p${widget.book}', p); write(); }
  }

  void tap(bool right) {
    if (busy) return;
    if (p > 0 && pen.value < 1) { pen.value = 1; return; }
    final d = right ? 1 : -1;
    if (!can(d)) return;
    setState(() => dir = d);
    finish(true);
  }

  Widget page(int n, double w) {
    final night = dark.value;
    final bg = night ? const Color(0xFF17141C) : const Color(0xFFFFF8E7);
    if (n == 0) {
      return Container(color: Colors.black, padding: const EdgeInsets.all(12),
        child: Column(children: [
          Expanded(child: Image.asset('assets/b${widget.book}.jpg')),
          Text(chapters(widget.book) == null ? 'অধ্যায় এখনো যোগ হয় নাই'
              : '1 / ${total(widget.book)}', style: const TextStyle(color: Colors.white)),
        ]));
    }
    final x = chapters(widget.book)![n - 1].split('|');
    final texts = ['অধ্যায় $n: ${x[0]}', '💡 কি শিখলা\n${x[1]}',
      '🛠️ বাস্তবে কাজে লাগাও\n${x[2]}', '⭐ মনে রাখো\n${x[3]}'];
    final colors = [Colors.pinkAccent, night ? Colors.lightBlueAccent : Colors.blue.shade800,
      night ? Colors.lightGreenAccent : Colors.green.shade800,
      night ? Colors.amberAccent : Colors.deepOrange];
    var left = (texts.join(' ').split(' ').length * w).ceil();
    Widget line(int i) {
      final words = texts[i].split(' ');
      final k = left.clamp(0, words.length).toInt();
      left -= k;
      return Text.rich(
        TextSpan(children: [
          TextSpan(text: words.take(k).join(' ')),
          TextSpan(text: '${k > 0 ? ' ' : ''}${words.skip(k).join(' ')}',
            style: const TextStyle(color: Colors.transparent)),
        ]),
        textAlign: TextAlign.center,
        style: TextStyle(color: colors[i], height: 1.7,
          fontSize: i == 0 ? font + 9 : font + 2,
          fontWeight: i == 0 ? FontWeight.bold : FontWeight.w500));
    }
    return Container(color: bg, padding: const EdgeInsets.all(20), child: Column(children: [
      Expanded(child: LayoutBuilder(builder: (_, box) => SingleChildScrollView(
        key: ValueKey(n),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight, minWidth: box.maxWidth),
          child: Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [for (var i = 0; i < 4; i++) line(i)]))))),
      Text('${n + 1} / ${total(widget.book)}'),
    ]));
  }

  @override
  Widget build(BuildContext context) {
    final key = '${widget.book}:$p';
    final marks = sp.getStringList('marks') ?? [];
    void size(double d) {
      setState(() => font = (font + d).clamp(14.0, 28.0).toDouble());
      sp.setDouble('font', font);
    }
    return Scaffold(
      appBar: AppBar(title: Text(names[widget.book], style: const TextStyle(fontSize: 14)), actions: [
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
        onTapUp: (t) => tap(t.localPosition.dx > box.maxWidth / 2),
        onHorizontalDragStart: (t) => startX = t.localPosition.dx,
        onHorizontalDragUpdate: (t) {
          if (busy) return;
          final dx = t.localPosition.dx - startX;
          if (dir == 0 && dx != 0 && can(dx < 0 ? 1 : -1)) setState(() => dir = dx < 0 ? 1 : -1);
          if (dir != 0) turn.value = (-dx * dir / box.maxWidth).clamp(0.0, 1.0).toDouble();
        },
        onHorizontalDragEnd: (_) { if (!busy) finish(turn.value > .2); },
        child: AnimatedBuilder(animation: Listenable.merge([turn, pen]), builder: (_, __) {
          if (dir == 0) return SizedBox.expand(child: page(p, pen.value));
          final t = dir == 1 ? turn.value : 1 - turn.value;
          return Stack(fit: StackFit.expand, children: [
            dir == 1 ? page(p + 1, 0) : page(p, pen.value),
            Transform(
              alignment: Alignment.centerLeft,
              transform: Matrix4.identity()..setEntry(3, 2, .001)..rotateY(t * pi / 2),
              child: dir == 1 ? page(p, pen.value) : page(p - 1, 0)),
          ]);
        })))));
  }
}

class Search extends StatefulWidget {
  const Search({super.key});
  @override
  State<Search> createState() => _Search();
}

class _Search extends State<Search> {
  String q = '';
  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    void add(int b, int p, String t) => items.add(ListTile(
      leading: Image.asset('assets/b$b.jpg', width: 36),
      title: Text(t), subtitle: Text(names[b]), onTap: () => open(context, b, p)));
    final s = q.toLowerCase();
    if (s.isEmpty) {
      for (final m in sp.getStringList('marks') ?? <String>[]) {
        final v = m.split(':').map(int.parse).toList();
        add(v[0], v[1], '🔖 পাতা ${v[1] + 1}');
      }
    } else {
      for (var b = 0; b < names.length; b++) {
        if (names[b].toLowerCase().contains(s)) add(b, 0, 'বই খুলো');
        final list = chapters(b) ?? [];
        for (var i = 0; i < list.length; i++) {
          if (list[i].toLowerCase().contains(s)) add(b, i + 1, list[i].split('|')[0]);
        }
      }
    }
    return Scaffold(
      appBar: AppBar(title: TextField(autofocus: true,
        decoration: const InputDecoration(hintText: 'খুঁজো...'),
        onChanged: (v) => setState(() => q = v))),
      body: ListView(children: items));
  }
}
