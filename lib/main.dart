import 'dart:async';
import 'dart:io';

import 'package:alarm/alarm.dart';
import 'package:alarm/utils/alarm_set.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import 'screens/home_screen.dart';
import 'screens/ring_screen.dart';
import 'store.dart';
import 'theme.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Alarm.init();
  await store.load();
  await store.rescheduleAll();
  runApp(const DespertadorApp());
}

class DespertadorApp extends StatefulWidget {
  const DespertadorApp({super.key});

  @override
  State<DespertadorApp> createState() => _DespertadorAppState();
}

class _DespertadorAppState extends State<DespertadorApp> {
  StreamSubscription<AlarmSet>? _sub;
  bool _ringOpen = false;

  @override
  void initState() {
    super.initState();
    // "ringing" avisa quando um alarme começa a tocar — inclusive se o app
    // foi aberto pelo próprio alarme.
    _sub = Alarm.ringing.listen((set) {
      if (set.alarms.isNotEmpty) _onRing(set.alarms.first);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _askPermissions());
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  /// Quando um alarme começa a tocar, abre a tela "WAKE UP!".
  void _onRing(AlarmSettings settings) {
    if (_ringOpen) return;
    final nav = navigatorKey.currentState;
    if (nav == null) return;
    _ringOpen = true;
    nav
        .push(MaterialPageRoute(builder: (_) => RingScreen(settings: settings)))
        .whenComplete(() => _ringOpen = false);
  }

  /// Pede as permissões que o Android exige para despertar na hora certa.
  Future<void> _askPermissions() async {
    if (!Platform.isAndroid) return;
    try {
      if (await Permission.notification.isDenied) {
        await Permission.notification.request();
      }
      if (await Permission.scheduleExactAlarm.isDenied) {
        await Permission.scheduleExactAlarm.request();
      }
    } catch (_) {
      // Se algo falhar aqui o app continua; o Android mostra os avisos depois.
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Despertador Retrô',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: Retro.theme(),
      home: const HomeScreen(),
    );
  }
}
