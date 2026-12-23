import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show PlatformDispatcher, FontFeature;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const codes = ['en', 'bn', 'hi', 'es', 'fr'];
const names = ['English', 'বাংলা', 'हिन्दी', 'Español', 'Français'];
const version = String.fromEnvironment('VERSION', defaultValue: 'v1.0.10');
const repo = String.fromEnvironment('REPO');
const words = {
  'd_files': ['Find and delete screenshots', 'স্ক্রিনশট খুঁজে ডিলেট করতে', 'स्क्रीनशॉट खोजने और हटाने के लिए', 'Buscar y borrar capturas', 'Trouver et supprimer les captures'],
  'd_overlay': ['Show the popup after a screenshot', 'স্ক্রিনশটের পর পপআপ দেখাতে', 'स्क्रीनशॉट के बाद पॉपअप के लिए', 'Mostrar la ventana tras capturar', 'Afficher la fenêtre après capture'],
  'd_notify': ['Show that DelSS is running', 'DelSS চালু আছে তা দেখাতে', 'DelSS चालू है यह दिखाने के लिए', 'Indicar que DelSS está activo', 'Indiquer que DelSS est actif'],
  'd_battery': ['Keep working in the background', 'ব্যাকগ্রাউন্ডে চালু রাখতে', 'बैकग्राउंड में चालू रखने के लिए', 'Seguir en segundo plano', 'Continuer en arrière-plan'],
  'home': ['Home', 'হোম', 'होम', 'Inicio', 'Accueil'],
  'shots': ['Screenshots', 'স্ক্রিনশট', 'स्क्रीनशॉट', 'Capturas', 'Captures'],
  'after': ['Delete screenshots after', 'স্ক্রিনশট ডিলেট হবে', 'स्क्रीनशॉट हटाने का समय', 'Borrar capturas en', 'Supprimer les captures après'],
  'update': ['App update', 'অ্যাপ আপডেট', 'ऐप अपडेट', 'Actualización', 'Mise à jour'],
  'latest': ['You’re up to date', 'আপনার অ্যাপ আপ টু ডেট', 'ऐप अप टू डेट है', 'Está al día', 'Application à jour'],
  'newv': ['New version available', 'নতুন ভার্সন এসেছে', 'नया संस्करण उपलब्ध', 'Nueva versión disponible', 'Nouvelle version disponible'],
  'checking': ['Checking…', 'চেক করা হচ্ছে…', 'जाँच हो रही है…', 'Comprobando…', 'Vérification…'],
  'failed': ['Couldn’t check. Tap to retry', 'চেক করা যায়নি। আবার ট্যাপ করুন', 'जाँच नहीं हुई। फिर टैप करें', 'Error. Toca para reintentar', 'Échec. Touchez pour réessayer'],
  'later': ['Later', 'পরে', 'बाद में', 'Más tarde', 'Plus tard'],
  'now': ['Update', 'আপডেট করুন', 'अपडेट करें', 'Actualizar', 'Mettre à jour'],
  'slogan': ['Screenshots that clean themselves', 'স্ক্রিনশট নিজেই পরিষ্কার হবে', 'स्क्रीनशॉट खुद साफ़ होंगे', 'Capturas que se limpian solas', 'Des captures qui se nettoient seules'],
  'watch': ['Screenshot watcher', 'স্ক্রিনশট ওয়াচার', 'स्क्रीनशॉट वॉचर', 'Vigilar capturas', 'Surveillance des captures'],
  'needs': ['Needs file access and overlay', 'ফাইল অ্যাক্সেস ও ওভারলে লাগবে', 'फ़ाइल एक्सेस और ओवरले चाहिए', 'Requiere archivos y superposición', 'Accès fichiers et superposition requis'],
  'times': ['Tap a time to edit it', 'বদলাতে সময়ে ট্যাপ করুন', 'बदलने के लिए समय पर टैप करें', 'Toca un tiempo para editarlo', 'Touchez une durée pour la modifier'],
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

Route<T> fade<T>(Widget page) => MaterialPageRoute<T>(builder: (_) => page);

const bgColor = Color(0xFF0B1224);
const panel = Color(0xFF131C33);
const panel2 = Color(0xFF1B2643);
const line = Color(0xFF26324F);
const accent = Color(0xFF7AA2FF);
const muted = Color(0xFF93A0BF);

void main() => runApp(MaterialApp(
    title: 'DelSS',
    debugShowCheckedModeBanner: false,
    builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: const TextScaler.linear(.9)), child: child!),
    theme: ThemeData(
        visualDensity: VisualDensity.compact,
        scaffoldBackgroundColor: bgColor,
        colorScheme: const ColorScheme.dark(primary: accent, onPrimary: bgColor, surface: bgColor, outline: line),
        cardTheme: const CardThemeData(color: panel, elevation: 0, shape: RoundedRectangleBorder(side: BorderSide(color: line), borderRadius: BorderRadius.all(Radius.circular(16)))),
        appBarTheme: const AppBarTheme(backgroundColor: bgColor, scrolledUnderElevation: 0, toolbarHeight: 52, titleTextStyle: TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
        dialogTheme: const DialogThemeData(backgroundColor: panel, shape: RoundedRectangleBorder(side: BorderSide(color: line), borderRadius: BorderRadius.all(Radius.circular(20))))),
    home: const Splash()));

class Appear extends StatelessWidget {
  const Appear(this.i, this.child, {super.key});
  final int i;
  final Widget child;
  @override
  Widget build(BuildContext context) => child;
}

class Press extends StatelessWidget {
  const Press(this.child, this.onTap, {super.key});
  final Widget child;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: child);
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
bool asked = false;

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;
  void go(int i) => setState(() => tab = i);
  @override
  Widget build(BuildContext context) => Scaffold(
      body: KeyedSubtree(key: ValueKey(tab), child: tab == 0 ? Home(go) : Page(tab == 1, go)),
      bottomNavigationBar: SafeArea(
          child: Container(
              margin: const EdgeInsets.fromLTRB(36, 6, 36, 10),
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(color: panel, border: Border.all(color: line), borderRadius: BorderRadius.circular(40)),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                navItem(0, Icons.home_rounded, t('home')),
                navItem(1, Icons.photo_library_rounded, t('shots')),
                navItem(2, Icons.tune_rounded, t('settings')),
              ]))));

  Widget navItem(int i, IconData icon, String name) {
    final on = tab == i;
    final item = Press(
        Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(color: on ? accent : Colors.transparent, borderRadius: BorderRadius.circular(30)),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 21, color: on ? bgColor : muted),
              if (on) const SizedBox(width: 6),
              if (on) Flexible(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: bgColor, fontWeight: FontWeight.w600))),
            ])),
        () => go(i));
    return on ? Flexible(child: item) : item;
  }
}

class Home extends StatefulWidget {
  const Home(this.go, {super.key});
  final void Function(int) go;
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
    if (!mounted || asked || permKeys.every((k) => s[k] == true)) return;
    asked = true;
    await permissions();
  }

  Future<void> permissions() async {
    const icons = [Icons.folder, Icons.picture_in_picture, Icons.notifications, Icons.battery_charging_full];
    final turnOn = await showDialog<bool>(
        context: context,
        builder: (c) => ValueListenableBuilder<Map>(
            valueListenable: live,
            builder: (c, v, _) {
              final done = permKeys.where((k) => v[k] == true).length;
              return Dialog(
                  insetPadding: const EdgeInsets.all(20),
                  child: SingleChildScrollView(
                  padding: const EdgeInsets.all(18),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text('${t('perm')}  $done/4', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(value: done / 4, minHeight: 5, borderRadius: BorderRadius.circular(8), color: accent),
                    const SizedBox(height: 14),
                    for (var i = 0; i < 4; i++)
                      Card(
                          color: panel2,
                          child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                              leading: Icon(icons[i], color: accent),
                              title: Text(t(permKeys[i])),
                              subtitle: Text(t('d_${permKeys[i]}'), style: const TextStyle(fontSize: 12)),
                              trailing: v[permKeys[i]] == true
                                  ? const Icon(Icons.check_circle, color: Color(0xFF5CE08A))
                                  : FilledButton(onPressed: () => call(permKeys[i]), child: Text(t('allow'))))),
                    const SizedBox(height: 10),
                    FilledButton(onPressed: done == 4 ? () => Navigator.pop(c, true) : null, child: Text(t('next'))),
                  ])));
            }));
    if (turnOn == true && s['on'] != true) call('toggle');
  }

  Future<void> toggle() async {
    await call('state');
    if (s['on'] != true && !permKeys.every((k) => s[k] == true)) return permissions();
    await call('toggle');
  }

  Future<void> edit(int i) async {
    var text = '';
    var unit = 1;
    final m = await showGeneralDialog<int>(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'close',
        transitionDuration: const Duration(milliseconds: 120),
        transitionBuilder: (_, a, __, child) => ScaleTransition(scale: CurvedAnimation(parent: a, curve: Curves.easeOut), child: FadeTransition(opacity: a, child: child)),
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

  Widget tile(int i, int m) {
    final parts = label(m).split(' ');
    return Expanded(
        child: Press(
            Container(
                height: 86,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(color: panel2, border: Border.all(color: line), borderRadius: BorderRadius.circular(14)),
                child: Stack(children: [
                  const Positioned(top: 7, right: 7, child: Icon(Icons.edit_outlined, size: 14, color: accent)),
                  Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(parts[0], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
                    Text(parts.sublist(1).join(' '), style: const TextStyle(fontSize: 12, color: muted)),
                  ])),
                ])),
            () => edit(i)));
  }

  Widget stat(String value, String name, IconData icon, [VoidCallback? tap]) => Press(
      Card(
          margin: const EdgeInsets.all(4),
          child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [Icon(icon, size: 20, color: accent), const Spacer(), if (tap != null) const Icon(Icons.chevron_right, size: 18, color: muted)]),
                const SizedBox(height: 10),
                FittedBox(child: Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600))),
                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: muted)),
              ]))),
      tap ?? () {});

  @override
  Widget build(BuildContext context) {
    if (s.isEmpty) return const Scaffold();
    final times = List<int>.from(s['times']);
    final on = s['on'] == true;
    return Scaffold(
      appBar: AppBar(title: Row(children: [Image.asset('assets/mark.png', width: 28), const SizedBox(width: 6), const Text('DelSS')])),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 16), children: [
        Card(
            margin: const EdgeInsets.only(bottom: 14),
            child: SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                secondary: Icon(on ? Icons.visibility : Icons.visibility_off, color: on ? accent : muted),
                title: Text(t('watch'), style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(on ? t('run') : t('needs'), style: const TextStyle(fontSize: 12, color: muted)),
                value: on,
                onChanged: (_) => toggle())),
        Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t('after'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(t('times'), style: const TextStyle(fontSize: 13, color: muted)),
                  const SizedBox(height: 16),
                  Row(children: [for (var i = 0; i < 3; i++) tile(i, times[i])]),
                ]))),
        Row(children: [
          Expanded(child: stat('${s['waiting']}', t('sched'), Icons.schedule, () => widget.go(1))),
          Expanded(child: stat('${s['deleted']}', t('deleted'), Icons.delete_outline)),
          Expanded(child: stat((s['bytes'] / 1048576).toStringAsFixed(2), t('freed'), Icons.sd_storage_outlined)),
        ]),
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
  const Page(this.list, this.go, {super.key});
  final bool list;
  final void Function(int) go;
  @override
  State<Page> createState() => _PageState();
}

class _PageState extends Live<Page> {
  @override
  void initState() {
    super.initState();
    call('state');
    if (widget.list) {
      timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
    } else {
      check();
    }
  }

  String status = 'checking';
  Map? release;
  Future<void> check() async {
    setState(() => status = 'checking');
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    var next = 'failed';
    try {
      final req = await client.getUrl(Uri.parse('https://api.github.com/repos/$repo/releases/latest'));
      req.headers.set('User-Agent', 'DelSS');
      final res = await req.close();
      if (res.statusCode == 200) {
        release = jsonDecode(await res.transform(utf8.decoder).join());
        List<int> nums(String v) => [for (final x in RegExp(r'\d+').allMatches(v)) int.parse(x[0]!)];
        final a = nums(release!['tag_name']), b = nums(version);
        next = 'latest';
        for (var i = 0; i < a.length && i < b.length; i++) {
          if (a[i] != b[i]) {
            if (a[i] > b[i]) next = 'newv';
            break;
          }
        }
      }
    } catch (_) {
    } finally {
      client.close();
    }
    if (mounted) setState(() => status = next);
  }

  Future<void> update() async {
    if (status != 'newv') return check();
    final assets = release!['assets'] as List;
    final match = assets.where((x) => (x['name'] as String).endsWith('.apk'));
    final url = match.isEmpty ? release!['html_url'] : match.first['browser_download_url'];
    final yes = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
                title: Text('DelSS ${release!['tag_name']}'),
                content: SingleChildScrollView(child: Text(release!['body'] ?? '')),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(c), child: Text(t('later'))),
                  FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(t('now'))),
                ]));
    if (yes == true) call('open', {'url': url});
  }

  Timer? timer;
  bool busy = false;

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> tick() async {
    if (!mounted || s.isEmpty || busy) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    if ((s['list'] as List).any((e) => e['at'] <= now)) {
      busy = true;
      await call('state');
      busy = false;
    } else {
      setState(() {});
    }
  }

  String left(int at) {
    var sec = (at - DateTime.now().millisecondsSinceEpoch) ~/ 1000;
    if (sec < 0) sec = 0;
    String two(int n) => n.toString().padLeft(2, '0');
    final d = sec ~/ 86400;
    final clock = '${two(sec % 86400 ~/ 3600)}:${two(sec % 3600 ~/ 60)}:${two(sec % 60)}';
    return d > 0 ? '$d ${t('day')}  $clock' : clock;
  }

  Future<T?> choose<T>(String title, IconData icon, Map<T, String> options, T current) => showDialog<T>(
      context: context,
      builder: (c) => Dialog(
          insetPadding: const EdgeInsets.all(28),
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 440),
              child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Row(children: [Icon(icon, color: accent), const SizedBox(width: 10), Expanded(child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)))]),
                    const SizedBox(height: 10),
                    Flexible(
                        child: ListView(shrinkWrap: true, children: [
                      for (final e in options.entries)
                        Press(
                            Container(
                                margin: const EdgeInsets.symmetric(vertical: 3),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(color: panel2, border: Border.all(color: e.key == current ? accent : line), borderRadius: BorderRadius.circular(12)),
                                child: Row(children: [
                                  Expanded(child: Text(e.value)),
                                  Icon(e.key == current ? Icons.radio_button_checked : Icons.radio_button_off, size: 18, color: e.key == current ? accent : muted),
                                ])),
                            () => Navigator.pop(c, e.key)),
                    ])),
                  ])))));

  Future<void> pickFolder() async {
    final r = await native('folders');
    if (!mounted || r == null) return;
    final path = await choose<String>(t('folder'), Icons.folder_outlined, {'': t('auto'), for (final f in r['folders']) f as String: f.replaceFirst('/storage/emulated/0/', '')}, s['folder']);
    if (path != null) call('folder', {'path': path});
  }

  Future<void> pickLang() async {
    final code = await choose<String>(t('lang'), Icons.translate, {'': t('device'), for (var i = 0; i < codes.length; i++) codes[i]: names[i]}, choice);
    if (code == null) return;
    setState(() => choice = code);
    await sendLang();
    call('state');
    widget.go(2);
  }

  Widget scheduled() {
    final list = s['list'] as List;
    if (list.isEmpty) return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.photo_library_outlined, size: 64, color: Colors.white38), const SizedBox(height: 8), Text(t('empty'))]));
    return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        itemCount: list.length,
        itemBuilder: (_, i) {
          final e = list[i];
          return Card(
              key: ValueKey(e['path']),
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(children: [
                    Press(
                        ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Hero(tag: e['path'], child: Image.file(File(e['path']), width: 58, height: 84, fit: BoxFit.cover, cacheWidth: 180, errorBuilder: (_, __, ___) => const SizedBox(width: 58, height: 84, child: Icon(Icons.broken_image))))),
                        () => Navigator.push(context, fade(Viewer(e['path'])))),
                    const SizedBox(width: 14),
                    Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t('in'), style: const TextStyle(fontSize: 12, color: muted)),
                      const SizedBox(height: 4),
                      Text(left(e['at']), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600, fontFeatures: [FontFeature.tabularFigures()])),
                    ])),
                    TextButton(onPressed: () => call('keep', {'path': e['path']}), child: Text(t('keep'))),
                    IconButton(icon: const Icon(Icons.delete_outline, color: Color(0xFFF23847)), onPressed: () => call('delete', {'path': e['path']})),
                  ])));
        });
  }

  Widget link(IconData icon, String name, String url) => ListTile(leading: Icon(icon), title: Text(t(name)), trailing: const Icon(Icons.open_in_new, size: 20), onTap: () => call('open', {'url': url}));

  List<Widget> settings() => [
        Appear(
            0,
            Card(
            margin: const EdgeInsets.only(bottom: 14),
            clipBehavior: Clip.antiAlias,
            
                child: Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Column(children: [
              ListTile(leading: const Icon(Icons.folder), title: Text(t('folder')), subtitle: Text(s['folder'] == '' ? '${t('auto')}: ${(s['auto'] as String).replaceFirst('/storage/emulated/0/', '')}' : s['folder']), onTap: pickFolder),
              ListTile(leading: const Icon(Icons.translate), title: Text(t('lang')), subtitle: Text(choice == '' ? t('device') : names[li]), onTap: pickLang),
            ])))),
        Card(
            margin: const EdgeInsets.only(bottom: 14),
            clipBehavior: Clip.antiAlias,
            child: Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Column(children: [for (final k in permKeys) permTile(k, s, call)]))),
        Card(
            margin: const EdgeInsets.only(bottom: 14),
            clipBehavior: Clip.antiAlias,
            
            child: ListTile(
                leading: Icon(status == 'newv' ? Icons.system_update : Icons.verified_outlined),
                title: Text('${t('update')} · $version'),
                subtitle: Text(t(status)),
                onTap: status == 'checking' ? null : update)),
        Appear(
            2,
            Card(
            margin: const EdgeInsets.only(bottom: 14),
            clipBehavior: Clip.antiAlias,
            
                child: Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Column(children: [
              ListTile(leading: Image.asset('assets/zeroex.png', width: 38), title: const Text('Zeroex', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)), subtitle: Text(t('about'))),
              link(Icons.language, 'web', 'https://zeroex-0x.github.io/'),
              link(Icons.favorite_border, 'support', 'https://zeroex-0x.github.io/support.html'),
              Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    for (final e in {'telegram': 'https://t.me/zeroex_0x', 'facebook': 'https://www.facebook.com/zeroex.0X', 'github': 'https://github.com/Zeroex-0X'}.entries)
                      Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Press(CircleAvatar(radius: 22, backgroundColor: panel2, child: Image.asset('assets/${e.key}.png', width: 21)), () => call('open', {'url': e.value}))),
                  ])),
            ])))),
      ];

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(t(widget.list ? 'shots' : 'settings'))),
      body: s.isEmpty ? null : widget.list ? scheduled() : ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 16), children: settings()));
}

class Splash extends StatefulWidget {
  const Splash({super.key});
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with SingleTickerProviderStateMixin {
  late final AnimationController a = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void initState() {
    super.initState();
    native('state').then((r) => choice = r?['lang'] ?? '');
    a.forward().then((_) {
      if (mounted) Navigator.pushReplacement(context, fade(const Shell()));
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
