import 'dart:io';
import 'dart:ui' show PlatformDispatcher;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const codes = ['en', 'bn', 'hi', 'es', 'fr'];
const names = ['English', 'বাংলা', 'हिन्दी', 'Español', 'Français'];
const words = {
  'slogan': ['Screenshots that clean themselves', 'স্ক্রিনশট নিজেই পরিষ্কার হবে', 'स्क्रीनशॉट खुद साफ़ होंगे', 'Capturas que se limpian solas', 'Des captures qui se nettoient seules'],
  'watch': ['Screenshot watcher', 'স্ক্রিনশট ওয়াচার', 'स्क्रीनशॉट वॉचर', 'Vigilar capturas', 'Surveillance des captures'],
  'needs': ['Needs file access and overlay', 'ফাইল অ্যাক্সেস ও ওভারলে লাগবে', 'फ़ाइल एक्सेस और ओवरले चाहिए', 'Requiere archivos y superposición', 'Accès fichiers et superposition requis'],
  'times': ['Popup times (tap to change)', 'পপআপের সময় (বদলাতে ট্যাপ করুন)', 'पॉपअप समय (बदलने के लिए टैप करें)', 'Tiempos (toca para cambiar)', 'Durées (touchez pour modifier)'],
  'sched': ['Scheduled', 'শিডিউল করা', 'शेड्यूल किए गए', 'Programadas', 'Programmées'],
  'deleted': ['Deleted', 'ডিলেট হয়েছে', 'हटाए गए', 'Borradas', 'Supprimées'],
  'freed': ['MB freed', 'MB খালি হয়েছে', 'MB खाली', 'MB liberados', 'Mo libérés'],
  'empty': ['Nothing scheduled', 'কিছু শিডিউল করা নেই', 'कुछ शेड्यूल नहीं', 'Nada programado', 'Rien de programmé'],
  'in': ['Deletes in', 'ডিলেট হতে বাকি', 'हटने में बाकी', 'Se borra en', 'Suppression dans'],
  'keep': ['Keep', 'রেখে দিন', 'रखें', 'Conservar', 'Garder'],
  'set': ['Set time', 'সময় সেট করুন', 'समय सेट करें', 'Fijar tiempo', 'Régler la durée'],
  'save': ['Save', 'সেভ', 'सेव करें', 'Guardar', 'Enregistrer'],
  'min': ['minutes', 'মিনিট', 'मिनट', 'minutos', 'minutes'],
  'hour': ['hours', 'ঘণ্টা', 'घंटे', 'horas', 'heures'],
  'day': ['days', 'দিন', 'दिन', 'días', 'jours'],
  'title': ['Delete this screenshot after', 'স্ক্রিনশটটি ডিলেট হবে', 'स्क्रीनशॉट कब हटाएँ', 'Borrar esta captura en', 'Supprimer cette capture après'],
  'run': ['DelSS is running', 'DelSS চালু আছে', 'DelSS चालू है', 'DelSS está activo', 'DelSS est actif'],
  'perm': ['Permissions', 'পারমিশন', 'अनुमतियाँ', 'Permisos', 'Autorisations'],
  'files': ['All files access', 'সব ফাইল অ্যাক্সেস', 'सभी फ़ाइल एक्सेस', 'Acceso a archivos', 'Accès aux fichiers'],
  'overlay': ['Display over other apps', 'অন্য অ্যাপের উপরে দেখানো', 'अन्य ऐप के ऊपर दिखाएँ', 'Mostrar sobre otras apps', 'Affichage par-dessus'],
  'notify': ['Notifications', 'নোটিফিকেশন', 'सूचनाएँ', 'Notificaciones', 'Notifications'],
  'battery': ['Battery: No restriction', 'ব্যাটারি: কোনো বাধা নেই', 'बैटरी: कोई रोक नहीं', 'Batería sin restricción', 'Batterie sans restriction'],
  'allow': ['Allow', 'অনুমতি দিন', 'अनुमति दें', 'Permitir', 'Autoriser'],
  'next': ['Continue', 'এগিয়ে যান', 'जारी रखें', 'Continuar', 'Continuer'],
  'settings': ['Settings', 'সেটিংস', 'सेटिंग्स', 'Ajustes', 'Paramètres'],
  'folder': ['Screenshot folder', 'স্ক্রিনশট ফোল্ডার', 'स्क्रीनशॉट फ़ोल्डर', 'Carpeta de capturas', 'Dossier des captures'],
  'auto': ['Auto', 'অটো', 'ऑटो', 'Auto', 'Auto'],
  'lang': ['Language', 'ভাষা', 'भाषा', 'Idioma', 'Langue'],
  'device': ['Device default', 'ডিভাইসের ভাষা', 'डिवाइस की भाषा', 'Del dispositivo', 'Langue de l’appareil'],
  'about': ['About developer', 'ডেভেলপার সম্পর্কে', 'डेवलपर के बारे में', 'Desarrollador', 'Développeur'],
  'web': ['Website', 'ওয়েবসাইট', 'वेबसाइट', 'Sitio web', 'Site web'],
  'support': ['Support developer', 'ডেভেলপারকে সাপোর্ট করুন', 'डेवलपर को सपोर्ट करें', 'Apoyar al desarrollador', 'Soutenir le développeur'],
};

String choice = '';
int get li {
  final i = codes.indexOf(choice.isEmpty ? PlatformDispatcher.instance.locale.languageCode : choice);
  return i < 0 ? 0 : i;
}

String t(String k) => words[k]![li];
String label(int m) => m % 1440 == 0 ? '${m ~/ 1440} ${t('day')}' : m % 60 == 0 ? '${m ~/ 60} ${t('hour')}' : '$m ${t('min')}';
Future<Map?> native(String m, [Map? a]) => const MethodChannel('delss').invokeMapMethod(m, a);
Future<Map?> sendLang() => native('lang', {'code': choice, 'text': {for (final k in ['title', 'keep', 'run', 'min', 'hour', 'day']) k: t(k)}});

Route<T> fade<T>(Widget page) => PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, a, __, child) {
      final c = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
      return FadeTransition(opacity: c, child: SlideTransition(position: Tween(begin: const Offset(.08, 0), end: Offset.zero).animate(c), child: child));
    });

void main() => runApp(MaterialApp(
    title: 'DelSS',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1C2A4D), brightness: Brightness.dark)
            .copyWith(primary: const Color(0xFFADC2FF), surface: const Color(0xFF0F172E)),
        cardTheme: const CardThemeData(color: Color(0xFF1C2A4D))),
    home: const Splash()));

class Appear extends StatelessWidget {
  const Appear(this.i, this.child, {super.key});
  final int i;
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + 90 * i.clamp(0, 8)),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (_, v, c) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 30 * (1 - v)), child: c)));
}

class Press extends StatefulWidget {
  const Press(this.child, this.onTap, {super.key});
  final Widget child;
  final VoidCallback onTap;
  @override
  State<Press> createState() => _PressState();
}

class _PressState extends State<Press> {
  bool down = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
      onTapDown: (_) => setState(() => down = true),
      onTapCancel: () => setState(() => down = false),
      onTapUp: (_) => setState(() => down = false),
      onTap: () {
        HapticFeedback.lightImpact();
        widget.onTap();
      },
      child: AnimatedScale(scale: down ? .93 : 1, duration: const Duration(milliseconds: 110), child: widget.child));
}

abstract class Live<T extends StatefulWidget> extends State<T> with WidgetsBindingObserver {
  Map s = {};
  final live = ValueNotifier<Map>({});
  Future<void> call(String m, [Map? a]) async {
    final r = await native(m, a);
    if (mounted && r != null) {
      choice = r['lang'] ?? '';
      setState(() => s = r);
      live.value = r;
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState st) {
    if (st == AppLifecycleState.resumed) call('state');
  }
}

const permKeys = ['files', 'overlay', 'notify', 'battery'];

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends Live<Home> {
  @override
  void initState() {
    super.initState();
    start();
  }

  Future<void> start() async {
    await call('state');
    await sendLang();
    if (!mounted || permKeys.every((k) => s[k] == true)) return;
    await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (c) => ValueListenableBuilder<Map>(
            valueListenable: live,
            builder: (c, v, _) => Appear(
                0,
                AlertDialog(
                    title: Text(t('perm')),
                    content: SingleChildScrollView(
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                      for (final k in permKeys) permTile(k, v, call),
                    ])),
                    actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(t('next')))]))));
    if (s['on'] != true && s['files'] == true && s['overlay'] == true) call('toggle');
  }

  Future<void> edit(int i) async {
    var text = '';
    var unit = 1;
    final m = await showGeneralDialog<int>(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'close',
        transitionDuration: const Duration(milliseconds: 300),
        transitionBuilder: (_, a, __, child) => ScaleTransition(scale: CurvedAnimation(parent: a, curve: Curves.easeOutBack), child: FadeTransition(opacity: a, child: child)),
        pageBuilder: (c, _, __) => StatefulBuilder(
            builder: (c, set) => AlertDialog(
                    title: Text(t('set')),
                    content: Row(children: [
                      Expanded(child: TextField(autofocus: true, keyboardType: TextInputType.number, onChanged: (v) => text = v)),
                      DropdownButton<int>(
                          value: unit,
                          items: [for (final e in {1: 'min', 60: 'hour', 1440: 'day'}.entries) DropdownMenuItem(value: e.key, child: Text(t(e.value)))],
                          onChanged: (v) => set(() => unit = v!)),
                    ]),
                    actions: [
                      TextButton(
                          onPressed: () {
                            final n = int.tryParse(text) ?? 0;
                            Navigator.pop(c, n > 0 && n <= 999 ? n * unit : null);
                          },
                          child: Text(t('save')))
                    ])));
    if (m != null) call('time', {'i': i, 'm': m});
  }

  Future<void> push(bool list) async {
    await Navigator.push(context, fade(Page(list)));
    call('state');
  }

  Widget stat(num value, String name, IconData icon, VoidCallback? tap) => Expanded(
      child: Press(
          Card(
              child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(children: [
                    Icon(icon),
                    TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: value.toDouble()),
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, __) => Text('${v.round()}', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold))),
                    Text(name, textAlign: TextAlign.center),
                  ]))),
          tap ?? () {}));

  @override
  Widget build(BuildContext context) {
    if (s.isEmpty) return const Scaffold();
    final times = List<int>.from(s['times']);
    final on = s['on'] == true;
    return Scaffold(
      appBar: AppBar(title: Row(children: [Image.asset('assets/mark.png', width: 28), const SizedBox(width: 6), const Text('DelSS')]), actions: [
        IconButton(icon: const Icon(Icons.settings), onPressed: () => push(false)),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Appear(
            0,
            AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: const Color(0xFFADC2FF).withOpacity(on ? .35 : 0), blurRadius: on ? 18 : 0)]),
                child: Card(
                    margin: EdgeInsets.zero,
                    child: SwitchListTile(
                        contentPadding: const EdgeInsets.all(16),
                        secondary: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 350),
                            transitionBuilder: (c, a) => ScaleTransition(scale: a, child: RotationTransition(turns: a, child: c)),
                            child: Icon(on ? Icons.visibility : Icons.visibility_off, key: ValueKey(on))),
                        title: Text(t('watch')),
                        subtitle: on ? Text(t('run')) : Text(t('needs')),
                        value: on,
                        onChanged: (_) {
                          HapticFeedback.mediumImpact();
                          call('toggle');
                        })))),
        const SizedBox(height: 12),
        Appear(
            1,
            Card(
                child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(children: [
                      Text(t('times')),
                      const SizedBox(height: 14),
                      Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
                        for (var i = 0; i < 3; i++)
                          Press(
                              AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 300),
                                  transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                                  child: Chip(key: ValueKey(times[i]), padding: const EdgeInsets.all(10), shape: const StadiumBorder(), label: Text(label(times[i])))),
                              () => edit(i)),
                      ]),
                    ])))),
        Appear(
            2,
            Row(children: [
              stat(s['waiting'], t('sched'), Icons.schedule, () => push(true)),
              stat(s['deleted'], t('deleted'), Icons.cleaning_services, null),
            ])),
        Appear(3, Padding(padding: const EdgeInsets.all(12), child: Text('${(s['bytes'] / 1048576).toStringAsFixed(1)} ${t('freed')}', textAlign: TextAlign.center))),
      ]),
    );
  }
}

Widget permTile(String k, Map v, Function(String) call) => ListTile(
    title: Text(t(k)),
    trailing: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
        child: v[k] == true ? const Icon(Icons.check_circle, color: Colors.green) : TextButton(onPressed: () => call(k), child: Text(t('allow')))));

class Page extends StatefulWidget {
  const Page(this.list, {super.key});
  final bool list;
  @override
  State<Page> createState() => _PageState();
}

class _PageState extends Live<Page> {
  @override
  void initState() {
    super.initState();
    call('state');
  }

  String left(int at) {
    final d = DateTime.fromMillisecondsSinceEpoch(at).difference(DateTime.now());
    final m = d.isNegative ? 0 : d.inMinutes;
    return '${t('in')}: ${label(m >= 1440 ? m ~/ 1440 * 1440 : m >= 60 ? m ~/ 60 * 60 : m == 0 ? 1 : m)}';
  }

  Future<T?> choose<T>(String title, Map<T, String> options) => showDialog<T>(
      context: context,
      builder: (c) => Appear(0, SimpleDialog(title: Text(title), children: [
            for (final e in options.entries) SimpleDialogOption(onPressed: () => Navigator.pop(c, e.key), child: Text(e.value)),
          ])));

  Future<void> pickFolder() async {
    final r = await native('folders');
    if (!mounted || r == null) return;
    final path = await choose<String>(t('folder'), {'': t('auto'), for (final f in r['folders']) f as String: f.replaceFirst('/storage/emulated/0/', '')});
    if (path != null) call('folder', {'path': path});
  }

  Future<void> pickLang() async {
    final code = await choose<String>(t('lang'), {'': t('device'), for (var i = 0; i < codes.length; i++) codes[i]: names[i]});
    if (code == null) return;
    setState(() => choice = code);
    await sendLang();
    call('state');
  }

  List<Widget> scheduled() => [
        if ((s['list'] as List).isEmpty)
          Appear(1, Padding(padding: const EdgeInsets.only(top: 120), child: Column(children: [const Icon(Icons.inbox, size: 64), const SizedBox(height: 8), Text(t('empty'))]))),
        for (final (i, e) in (s['list'] as List).indexed)
          Appear(
              i,
              key: ValueKey(e['path']),
              Card(
                  child: ListTile(
                      onTap: () => Navigator.push(context, fade(Viewer(e['path']))),
                      leading: Hero(tag: e['path'], child: Image.file(File(e['path']), width: 44, fit: BoxFit.cover, cacheWidth: 120, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image))),
                      title: Text(left(e['at'])),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        TextButton(onPressed: () => call('keep', {'path': e['path']}), child: Text(t('keep'))),
                        IconButton(icon: const Icon(Icons.delete), onPressed: () => call('delete', {'path': e['path']})),
                      ])))),
      ];

  Widget link(IconData icon, String name, String url) => ListTile(leading: Icon(icon), title: Text(t(name)), trailing: const Icon(Icons.open_in_new, size: 20), onTap: () => call('open', {'url': url}));

  List<Widget> settings() => [
        Appear(
            0,
            Card(
                child: Column(children: [
              ListTile(leading: const Icon(Icons.folder), title: Text(t('folder')), subtitle: Text(s['folder'] == '' ? '${t('auto')}: ${(s['auto'] as String).replaceFirst('/storage/emulated/0/', '')}' : s['folder']), onTap: pickFolder),
              ListTile(leading: const Icon(Icons.translate), title: Text(t('lang')), subtitle: Text(choice == '' ? t('device') : names[li]), onTap: pickLang),
            ]))),
        Appear(1, Card(child: Column(children: [for (final k in permKeys) permTile(k, s, call)]))),
        Appear(
            2,
            Card(
                child: Column(children: [
              ListTile(leading: Image.asset('assets/zeroex.png', width: 48), title: const Text('Zeroex', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)), subtitle: Text(t('about'))),
              link(Icons.language, 'web', 'https://zeroex-0x.github.io/'),
              link(Icons.favorite_border, 'support', 'https://zeroex-0x.github.io/support.html'),
              Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    for (final e in {'telegram': 'https://t.me/zeroex_0x', 'facebook': 'https://www.facebook.com/zeroex.0X', 'github': 'https://github.com/Zeroex-0X'}.entries)
                      Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Press(CircleAvatar(radius: 28, backgroundColor: Colors.white10, child: Image.asset('assets/${e.key}.png', width: 26)), () => call('open', {'url': e.value}))),
                  ])),
            ]))),
      ];

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(t(widget.list ? 'sched' : 'settings'))),
      body: s.isEmpty ? null : ListView(padding: const EdgeInsets.all(12), children: widget.list ? scheduled() : settings()));
}

class Splash extends StatefulWidget {
  const Splash({super.key});
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with SingleTickerProviderStateMixin {
  late final AnimationController a = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));

  @override
  void initState() {
    super.initState();
    native('state').then((r) => choice = r?['lang'] ?? '');
    a.forward().then((_) {
      if (mounted) Navigator.pushReplacement(context, fade(const Home()));
    });
  }

  @override
  void dispose() {
    a.dispose();
    super.dispose();
  }

  double part(double from, double to) => Curves.easeInOut.transform(((a.value - from) / (to - from)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) => Scaffold(
      body: SafeArea(
          child: AnimatedBuilder(
              animation: a,
              builder: (_, __) {
                return Column(children: [
                  const Spacer(),
                  Center(
                      child: Opacity(
                          opacity: part(0, .3),
                          child: SizedBox(
                              width: 180,
                              height: 180,
                              child: Stack(children: [
                                Image.asset('assets/phone.png'),
                                ClipRect(clipper: Reveal(part(.4, .75)), child: Image.asset('assets/swoosh.png')),
                              ])))),
                  const SizedBox(height: 24),
                  Opacity(
                      opacity: part(.6, .85),
                      child: Column(children: [
                        const Text('DelSS', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                        Text(t('slogan')),
                      ])),
                  const Spacer(),
                  const Text('From', style: TextStyle(letterSpacing: 2, color: Colors.white60)),
                  const SizedBox(height: 6),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Image.asset('assets/zeroex.png', height: 24),
                    const SizedBox(width: 10),
                    const Text('Zeroex', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 2, color: Color(0xFFADC2FF))),
                  ]),
                  const SizedBox(height: 24),
                ]);
              })));
}

class Reveal extends CustomClipper<Rect> {
  Reveal(this.amount);
  final double amount;
  @override
  Rect getClip(Size z) => Rect.fromLTWH(0, 0, z.width * amount, z.height);

  @override
  bool shouldReclip(Reveal old) => old.amount != amount;
}

class Viewer extends StatelessWidget {
  const Viewer(this.path, {super.key});
  final String path;
  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black),
      body: Center(child: InteractiveViewer(maxScale: 5, child: Hero(tag: path, child: Image.file(File(path), errorBuilder: (_, __, ___) => const Icon(Icons.broken_image))))));
}
