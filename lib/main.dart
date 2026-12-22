import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(MaterialApp(
    title: 'DelSS',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: const Color(0xFFF23847), brightness: Brightness.dark),
    home: const Splash()));

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with WidgetsBindingObserver {
  Map s = {};
  Future<void> call(String m, [Map? a]) async {
    final r = await const MethodChannel('delss').invokeMapMethod(m, a);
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

  String label(int m) => m % 1440 == 0 ? '${m ~/ 1440} days' : m % 60 == 0 ? '${m ~/ 60} hours' : '$m minutes';

  Future<void> edit(int i) async {
    var text = '';
    var unit = 1;
    final m = await showDialog<int>(
        context: context,
        builder: (c) => StatefulBuilder(
            builder: (c, set) => AlertDialog(
                    title: const Text('সময় সেট করো'),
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

  @override
  Widget build(BuildContext context) {
    if (s.isEmpty) return const Scaffold();
    final times = List<int>.from(s['times']);
    const perms = {'files': 'All files access', 'overlay': 'Overlay (popup)', 'notify': 'Notification', 'battery': 'Battery: No restriction'};
    Widget card(List<Widget> c) => Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(children: c)));
    return Scaffold(
      appBar: AppBar(title: const Text('DelSS')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        card([SwitchListTile(title: const Text('Screenshot watcher'), subtitle: const Text('আগে Files ও Overlay permission দাও'), value: s['on'], onChanged: (_) => call('toggle'))]),
        card([
          const Text('Popup-এর সময় (বদলাতে ট্যাপ করো)'),
          const SizedBox(height: 10),
          Wrap(spacing: 8, children: [for (var i = 0; i < 3; i++) FilledButton.tonal(onPressed: () => edit(i), child: Text(label(times[i])))]),
        ]),
        card([ListTile(title: Text('${s['waiting']} waiting · ${s['deleted']} deleted'), subtitle: Text('${(s['bytes'] / 1048576).toStringAsFixed(1)} MB freed'))]),
        card([
          for (final e in perms.entries)
            ListTile(title: Text(e.value), trailing: s[e.key] ? const Icon(Icons.check_circle, color: Colors.green) : OutlinedButton(onPressed: () => call(e.key), child: const Text('Allow')))
        ]),
        const Padding(padding: EdgeInsets.all(20), child: Text('From Zeroex', textAlign: TextAlign.center)),
      ]),
    );
  }
}

class Splash extends StatefulWidget {
  const Splash({super.key});
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Home()));
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
          body: SafeArea(
              child: Column(children: [
        const Spacer(),
        Center(child: Image.asset('assets/logo.png', width: 140)),
        const Text('DelSS', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
        const Text('Screenshots that clean themselves'),
        const Spacer(),
        const Padding(padding: EdgeInsets.all(20), child: Text('From Zeroex')),
      ])));
}
