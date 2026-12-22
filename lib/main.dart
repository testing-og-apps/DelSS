import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(MaterialApp(
    title: 'DelSS',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1C2A4D), brightness: Brightness.dark)
            .copyWith(primary: const Color(0xFFADC2FF), surface: const Color(0xFF0F172E)),
        cardTheme: const CardThemeData(color: Color(0xFF1C2A4D))),
    home: const Splash()));

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with WidgetsBindingObserver {
  Map s = {};
  final live = ValueNotifier<Map>({});
  Future<void> call(String m, [Map? a]) async {
    final r = await const MethodChannel('delss').invokeMapMethod(m, a);
    if (mounted && r != null) {
      setState(() => s = r);
      live.value = r;
    }
  }

  Future<void> askPermissions() async {
    await call('state');
    const perms = {'files': 'All files access', 'overlay': 'Display over other apps', 'notify': 'Notifications', 'battery': 'Battery: No restriction'};
    if (!mounted || perms.keys.every((k) => s[k] == true)) return;
    await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (c) => ValueListenableBuilder<Map>(
            valueListenable: live,
            builder: (c, v, _) => AlertDialog(
                    title: const Text('Permissions'),
                    content: SingleChildScrollView(
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Text('DelSS needs these to detect and delete screenshots.'),
                      for (final e in perms.entries)
                        ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(e.value),
                            trailing: v[e.key] == true ? const Icon(Icons.check_circle, color: Colors.green) : TextButton(onPressed: () => call(e.key), child: const Text('Allow'))),
                    ])),
                    actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Continue'))])));
    if (s['on'] != true && s['files'] == true && s['overlay'] == true) call('toggle');
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    askPermissions();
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

  String label(int m) => m % 1440 == 0 ? '${m ~/ 1440} days' : m % 60 == 0 ? '${m ~/ 60} hours' : '$m minutes';

  Future<void> edit(int i) async {
    var text = '';
    var unit = 1;
    final m = await showDialog<int>(
        context: context,
        builder: (c) => StatefulBuilder(
            builder: (c, set) => AlertDialog(
                    title: const Text('Set time'),
                    content: Row(children: [
                      Expanded(child: TextField(autofocus: true, keyboardType: TextInputType.number, onChanged: (v) => text = v)),
                      DropdownButton<int>(
                          value: unit,
                          items: const [
                            DropdownMenuItem(value: 1, child: Text('minutes')),
                            DropdownMenuItem(value: 60, child: Text('hours')),
                            DropdownMenuItem(value: 1440, child: Text('days')),
                          ],
                          onChanged: (v) => set(() => unit = v!)),
                    ]),
                    actions: [
                      TextButton(
                          onPressed: () {
                            final n = int.tryParse(text) ?? 0;
                            Navigator.pop(c, n > 0 && n <= 999 ? n * unit : null);
                          },
                          child: const Text('Save'))
                    ])));
    if (m != null) call('time', {'i': i, 'm': m});
  }

  Future<void> push(bool list) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => Page(list)));
    call('state');
  }

  @override
  Widget build(BuildContext context) {
    if (s.isEmpty) return const Scaffold();
    final times = List<int>.from(s['times']);
    Widget card(List<Widget> c) => Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(children: c)));
    return Scaffold(
      appBar: AppBar(title: Row(children: [Image.asset('assets/mark.png', width: 40), const SizedBox(width: 6), const Text('DelSS')]), actions: [
        IconButton(icon: const Icon(Icons.settings), onPressed: () => push(false)),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        card([SwitchListTile(title: const Text('Screenshot watcher'), subtitle: const Text('Needs All files access and Overlay'), value: s['on'], onChanged: (_) => call('toggle'))]),
        card([
          const Text('Popup times (tap to change)'),
          const SizedBox(height: 10),
          Wrap(spacing: 8, children: [for (var i = 0; i < 3; i++) FilledButton.tonal(onPressed: () => edit(i), child: Text(label(times[i])))]),
        ]),
        card([ListTile(
            title: Text('${s['waiting']} scheduled · ${s['deleted']} deleted'),
            subtitle: Text('${(s['bytes'] / 1048576).toStringAsFixed(1)} MB freed · Tap to view scheduled'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => push(true))]),
      ]),
    );
  }
}

class Page extends StatefulWidget {
  const Page(this.list, {super.key});
  final bool list;
  @override
  State<Page> createState() => _PageState();
}

class _PageState extends State<Page> with WidgetsBindingObserver {
  static const channel = MethodChannel('delss');
  Map s = {};
  Future<void> call(String m, [Map? a]) async {
    final r = await channel.invokeMapMethod(m, a);
    if (mounted && r != null) setState(() => s = r);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    call('state');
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

  String left(int at) {
    final d = DateTime.fromMillisecondsSinceEpoch(at).difference(DateTime.now());
    if (d.inDays > 0) return 'Deletes in ${d.inDays}d ${d.inHours % 24}h';
    if (d.inHours > 0) return 'Deletes in ${d.inHours}h ${d.inMinutes % 60}m';
    return 'Deletes in ${d.inMinutes < 0 ? 0 : d.inMinutes} min';
  }

  Future<void> pick() async {
    final r = await channel.invokeMapMethod('folders');
    if (!mounted) return;
    final path = await showDialog<String>(
        context: context,
        builder: (c) => SimpleDialog(title: const Text('Screenshot folder'), children: [
              for (final f in ['', ...List<String>.from(r!['folders'])])
                SimpleDialogOption(
                    onPressed: () => Navigator.pop(c, f),
                    child: Text(f.isEmpty ? 'Auto (recommended)' : f.replaceFirst('/storage/emulated/0/', ''))),
            ]));
    if (path != null) call('folder', {'path': path});
  }

  List<Widget> scheduled() => [
        if ((s['list'] as List).isEmpty) const ListTile(title: Text('Nothing scheduled')),
        for (final e in s['list'])
          Card(
              child: ListTile(
                  leading: Image.file(File(e['path']), width: 44, fit: BoxFit.cover, cacheWidth: 120,
                      errorBuilder: (_, __, ___) => const Icon(Icons.broken_image)),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Viewer(e['path']))),
                  title: Text(left(e['at'])),
                  subtitle: Text((e['path'] as String).split('/').last, maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    TextButton(onPressed: () => call('keep', {'path': e['path']}), child: const Text('Keep')),
                    IconButton(icon: const Icon(Icons.delete), onPressed: () => call('delete', {'path': e['path']})),
                  ]))),
      ];

  List<Widget> settings() {
    const perms = {'files': 'All files access', 'overlay': 'Display over other apps', 'notify': 'Notifications', 'battery': 'Battery: No restriction'};
    const links = {
      'Telegram': 'https://t.me/zeroex_0x',
      'Facebook': 'https://www.facebook.com/zeroex.0X',
      'GitHub': 'https://github.com/Zeroex-0X',
      'Website': 'https://zeroex-0x.github.io/',
    };
    return [
      ListTile(
          leading: const Icon(Icons.folder),
          title: const Text('Screenshot folder'),
          subtitle: Text(s['folder'] == '' ? 'Auto: ${s['auto']}' : s['folder']),
          onTap: pick),
      const Divider(),
      for (final e in perms.entries)
        ListTile(
            title: Text(e.value),
            trailing: s[e.key] ? const Icon(Icons.check_circle, color: Colors.green) : OutlinedButton(onPressed: () => call(e.key), child: const Text('Allow'))),
      const Divider(),
      ListTile(leading: Image.asset('assets/zeroex.png', width: 30), title: const Text('About developer'), subtitle: const Text('Zeroex')),
      for (final e in links.entries)
        ListTile(
            leading: e.key == 'Website' ? const Icon(Icons.language) : Image.asset('assets/${e.key.toLowerCase()}.png', width: 24),
            title: Text(e.key), trailing: const Icon(Icons.open_in_new), onTap: () => call('open', {'url': e.value})),
    ];
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(widget.list ? 'Scheduled' : 'Settings')),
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
    a.forward().then((_) {
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Home()));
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
                      child: const Column(children: [
                        Text('DelSS', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                        Text('Screenshots that clean themselves'),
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
      body: Center(child: InteractiveViewer(maxScale: 5, child: Image.file(File(path), errorBuilder: (_, __, ___) => const Text('Image not found')))));
}
