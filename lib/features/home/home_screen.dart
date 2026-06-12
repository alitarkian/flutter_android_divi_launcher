import 'package:divi_launcher/features/home/home_controller.dart';
import 'package:divi_launcher/widgets/alpha_sidebar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'dart:async';

import '../../widgets/app_tile.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();

  // حرف فعال sidebar — null یعنی هیچ گروهی نمایش داده نمیشه
  String? _activeLetter;
  // لیست آخرین apps فیلترشده برای نمایش
  List<dynamic> _visibleApps = [];

  // انیمیشن fade/slide برای لیست
  late AnimationController _listAnim;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  // ساعت و تاریخ
  late Timer _clockTimer;
  DateTime _now = DateTime.now();

  // رنگ پس‌زمینه انتخاب‌شده
  Color _bgColor = Colors.black;

  static const List<Color> _bgOptions = [
    Colors.black,
    Color(0xFF0D1117),
    Color(0xFF0A0A2E),
    Color(0xFF1A0A00),
    Color(0xFF0A1A00),
    Color(0xFF1A001A),
    Color(0xFF001A1A),
  ];

  @override
  void initState() {
    super.initState();

    _listAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _fadeAnim = CurvedAnimation(parent: _listAnim, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0.08, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _listAnim, curve: Curves.easeOutCubic));

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _listAnim.dispose();
    _clockTimer.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _onLetterChanged(String letter, List<dynamic> allApps) {
    final group = allApps
        .where((a) => a.name.toUpperCase().startsWith(letter))
        .toList();

    setState(() {
      _activeLetter = letter;
      _visibleApps = group;
    });

    _listAnim.forward(from: 0);
  }

  void _onDragEnd() {
    _listAnim.reverse().then((_) {
      if (mounted) setState(() => _activeLetter = null);
    });
  }

  void _showBgPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1C1C1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'پس‌زمینه',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _bgOptions.map((color) {
                final selected = _bgColor == color;
                return GestureDetector(
                  onTap: () {
                    setState(() => _bgColor = color);
                    Navigator.pop(context);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color == Colors.black
                          ? const Color(0xFF111111)
                          : color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? Colors.white : Colors.white24,
                        width: selected ? 2.5 : 1,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appsAsync = ref.watch(homeControllerProvider);

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: appsAsync.when(
          data: (apps) {
            return Stack(
              children: [
                // ── محتوای اصلی ───────────────────────────────────────
                Positioned.fill(
                  right: 58,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),

                      // ── ساعت + تقویم ─────────────────────────────
                      GestureDetector(
                        onLongPress: _showBgPicker,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: _ClockWidget(now: _now),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // ── لیست برنامه‌ها ────────────────────────────
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: _activeLetter == null
                              ? const SizedBox.shrink()
                              : FadeTransition(
                                  key: ValueKey(_activeLetter),
                                  opacity: _fadeAnim,
                                  child: SlideTransition(
                                    position: _slideAnim,
                                    child: ListView.builder(
                                      controller: _scrollController,
                                      physics: const BouncingScrollPhysics(),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                      itemCount: _visibleApps.length,
                                      itemBuilder: (_, i) {
                                        final app = _visibleApps[i];
                                        return AppTile(
                                          title: app.name,
                                          packageName: app.packageName,
                                          favorite: app.favorite,
                                          onTap: () => ref
                                              .read(
                                                homeControllerProvider.notifier,
                                              )
                                              .launchApp(app),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Sidebar ────────────────────────────────────────────
                Positioned(
                  right: 6,
                  bottom: 60,
                  child: SizedBox(
                    height: 520,
                    child: AlphabetSidebar(
                      onLetterChanged: (letter) =>
                          _onLetterChanged(letter, apps),
                      onDragEnd: _onDragEnd,
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Text(
              e.toString(),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Clock + Calendar Widget ──────────────────────────────────────────────────

class _ClockWidget extends StatelessWidget {
  final DateTime now;
  const _ClockWidget({required this.now});

  @override
  Widget build(BuildContext context) {
    final timeStr = DateFormat('HH:mm').format(now);
    final dateStrEn = DateFormat('EEEE, MMMM d').format(now);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ساعت بزرگ
        Text(
          timeStr,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 72,
            fontWeight: FontWeight.w200,
            letterSpacing: -3,
            height: 1,
          ),
        ),
        const SizedBox(height: 6),
        // تاریخ
        Text(
          dateStrEn,
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 15,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 4),
        // راهنمای long press
        Text(
          'نگه دار برای تغییر پس‌زمینه',
          style: TextStyle(color: Colors.white.withOpacity(0.2), fontSize: 11),
        ),
      ],
    );
  }
}
