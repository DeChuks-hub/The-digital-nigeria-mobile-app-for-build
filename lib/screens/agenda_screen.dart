// lib/screens/agenda_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;
import 'package:shared_preferences/shared_preferences.dart';

import '../data/agenda_service.dart';
import '../data/agenda_models.dart';
import '../widgets/fixed_bottom_nav.dart';

class AgendaScreen extends HookWidget {
  const AgendaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Brand palette
    const Color primaryGreen = Color(0xFF00A651);
    const Color darkGreen = Color(0xFF006837);
    const Color accentGold = Color(0xFFFDB913);
    const Color navyBlue = Color(0xFF1A1F3A);
    const Color lightGrey = Color(0xFFF5F5F5);
    const Color pureWhite = Color(0xFFFFFFFF);

    final parallax = useAnimationController(duration: const Duration(milliseconds: 2500))..repeat(reverse: true);
    final cardAnim = useAnimationController(duration: const Duration(milliseconds: 1800))..repeat(reverse: true);
    final pulse = useAnimationController(duration: const Duration(milliseconds: 1500))..repeat(reverse: true);

    final fade = useAnimationController(duration: const Duration(milliseconds: 1500));
    final slide = useAnimationController(duration: const Duration(milliseconds: 1200));
    useEffect(() { fade.forward(); slide.forward(); return null; }, []);

    // State
    final currentTab = useState(0); // 0..N-1 = days, N = My Schedule
    final starred = useState<Set<String>>({});
    final isModalOpen = useState(false);
    final selectedAgenda = useState<Agenda?>(null);
    final loading = useState<bool>(true);
    final errorText = useState<String?>(null);
    final agendas = useState<List<Agenda>>([]);
    final tabsDates = useState<List<DateTime>>([]);

    // Starred
    useEffect(() {
      Future<void> loadStarred() async {
        final prefs = await SharedPreferences.getInstance();
        final saved = prefs.getStringList('starred_sessions') ?? [];
        starred.value = Set<String>.from(saved);
      }
      loadStarred();
      return null;
    }, []);

    // Fetch
    Future<void> fetch({bool force = false}) async {
      try {
        loading.value = true;
        errorText.value = null;
        final list = await AgendaService.fetchAgendas(forceRefresh: force);
        agendas.value = list;

        final ds = list
            .map((a) => AgendaDateFmt.parseYMD(a.date))
            .whereType<DateTime>()
            .toSet()
            .toList()
          ..sort((a,b) => a.compareTo(b));
        tabsDates.value = ds;

        final lastIndex = ds.length; // +1 later (my schedule)
        if (currentTab.value > lastIndex) currentTab.value = 0;
      } catch (e) {
        errorText.value = e.toString();
      } finally {
        loading.value = false;
      }
    }

    useEffect(() { fetch(force: false); return null; }, []);

    Future<void> toggleStar(String id) async {
      final next = Set<String>.from(starred.value);
      next.contains(id) ? next.remove(id) : next.add(id);
      starred.value = next;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('starred_sessions', next.toList());
    }

    Color _trackColor(Agenda a) {
      final label = a.speaker?.org ?? 'General';
      final lower = label.toLowerCase();
      if (lower.contains('fintech')) return const Color(0xFF2196F3);
      if (lower.contains('gov')) return const Color(0xFF9C27B0);
      if (lower.contains('security')) return const Color(0xFFF44336);
      if (lower.contains('innovation')) return accentGold;
      return primaryGreen;
    }

    String _timeText(Agenda a) {
      final s = a.startTime; final e = a.endTime;
      if (s == null && e == null) return 'Time TBA';
      if (s != null && e != null) return '$s - $e';
      return s ?? e!;
    }

    List<_SessionVM> _sessionsForTab() {
      if (agendas.value.isEmpty) return [];
      final myScheduleIndex = tabsDates.value.length;
      if (currentTab.value == myScheduleIndex) {
        return agendas.value
            .where((a) => starred.value.contains(a.id.toString()))
            .map((a) => _SessionVM.fromAgenda(a, _trackColor(a), _timeText(a)))
            .toList();
      }
      if (tabsDates.value.isEmpty) return [];
      final date = tabsDates.value[currentTab.value];
      final dateStr = AgendaDateFmt.formatYMD(date);
      return agendas.value
          .where((a) => a.date == dateStr)
          .map((a) => _SessionVM.fromAgenda(a, _trackColor(a), _timeText(a)))
          .toList();
    }

    final listForTab = _sessionsForTab();

    List<String> _tabs() {
      if (tabsDates.value.isEmpty) return const ['Day 1', 'My Schedule'];
      final base = List<String>.generate(tabsDates.value.length, (i) => 'Day ${i+1}');
      return [...base, 'My Schedule'];
    }

    final tabs = _tabs();

    return Scaffold(
      backgroundColor: lightGrey,
      body: FadeTransition(
        opacity: fade,
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  // HEADER
                  SlideTransition(
                    position: Tween<Offset>(begin: const Offset(0, -1.5), end: Offset.zero)
                        .animate(CurvedAnimation(parent: slide, curve: Curves.elasticOut)),
                    child: AnimatedBuilder(
                      animation: Listenable.merge([parallax, cardAnim, pulse]),
                      builder: (context, _) {
                        final p = parallax.value;
                        final c = cardAnim.value;
                        final s = pulse.value;

                        return Container(
                          height: 100,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft, end: Alignment.bottomRight,
                              colors: [
                                Color.lerp(primaryGreen, accentGold, p * 0.15)!,
                                Color.lerp(primaryGreen, darkGreen, p)!,
                                Color.lerp(darkGreen, primaryGreen, c * 0.2)!,
                              ],
                              stops: [0.0, p, 1.0],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: primaryGreen.withOpacity( 0.35 + s * 0.25),
                                blurRadius: 20 + s * 15,
                                spreadRadius: 3 + s * 2,
                                offset: Offset(0, 6 + s * 4),
                              ),
                              BoxShadow(
                                color: accentGold.withOpacity( 0.2 * p),
                                blurRadius: 30,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _HeaderPatternPainter(
                                    animationValue: p, pulseValue: s,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                child: Row(
                                  children: [
                                    Transform.rotate(
                                      angle: math.sin(c * math.pi) * 0.1,
                                      child: Transform.scale(
                                        scale: 1.0 + s * 0.12,
                                        child: Container(
                                          width: 48, height: 48,
                                          decoration: BoxDecoration(
                                            color: pureWhite.withOpacity( 0.2),
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: pureWhite.withOpacity( 0.4 + s * 0.3),
                                                blurRadius: 15 + s * 10,
                                                spreadRadius: 2 + s * 2,
                                              ),
                                            ],
                                          ),
                                          child: Icon(Icons.event_note, color: pureWhite, size: 26, shadows: [
                                            Shadow(color: accentGold.withOpacity( 0.8), blurRadius: 10, offset: const Offset(0,2)),
                                          ]),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          ShaderMask(
                                            shaderCallback: (bounds) => LinearGradient(
                                              begin: Alignment.centerLeft, end: Alignment.centerRight,
                                              colors: [
                                                pureWhite,
                                                Color.lerp(pureWhite, accentGold, p * 0.6)!,
                                                pureWhite, pureWhite,
                                              ],
                                              stops: [0.0, p, math.min(1.0, p + 0.3), 1.0],
                                            ).createShader(bounds),
                                            child: Text(
                                              'CONFERENCE AGENDA',
                                              style: GoogleFonts.inter(
                                                fontSize: 24, fontWeight: FontWeight.w900, color: pureWhite, letterSpacing: 1.8,
                                                shadows: [
                                                  Shadow(color: primaryGreen.withOpacity( 0.8), blurRadius: 15, offset: const Offset(0,3)),
                                                  Shadow(color: accentGold.withOpacity( 0.4 * s), blurRadius: 20),
                                                ],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Opacity(
                                            opacity: 0.85 + s * 0.15,
                                            child: Text(
                                              tabsDates.value.isNotEmpty
                                                  ? AgendaDateFmt.humanRange(tabsDates.value)
                                                  : 'Loading…',
                                              style: GoogleFonts.inter(
                                                fontSize: 13, fontWeight: FontWeight.w600, color: pureWhite, letterSpacing: 0.5,
                                                shadows: [Shadow(color: Colors.black.withOpacity( 0.3), blurRadius: 8, offset: const Offset(0,2))],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Transform.scale(
                                      scale: 1.0 + math.sin(s * math.pi) * 0.08,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(colors: [accentGold.withOpacity( 0.9), accentGold]),
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(color: pureWhite.withOpacity( 0.5 + s * 0.3), width: 2),
                                          boxShadow: [
                                            BoxShadow(color: accentGold.withOpacity( 0.5 + s * 0.3), blurRadius: 15 + s * 10, spreadRadius: 1 + s),
                                          ],
                                        ),
                                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                                          Icon(Icons.star, color: navyBlue, size: 14, shadows: [
                                            Shadow(color: pureWhite.withOpacity( 0.6), blurRadius: 5),
                                          ]),
                                          const SizedBox(width: 6),
                                          Text('LIVE', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w900, color: navyBlue, letterSpacing: 1.2)),
                                        ]),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  // Tabs
                  AnimatedBuilder(
                    animation: pulse,
                    builder: (context, _) {
                      return Container(
                        height: 70,
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: pureWhite,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity( 0.08), blurRadius: 15, spreadRadius: 2, offset: const Offset(0,4)),
                          ],
                        ),
                        child: Row(
                          children: List.generate(tabs.length, (index) {
                            final isSelected = currentTab.value == index;
                            return Expanded(
                              child: GestureDetector(
                                onTap: () => currentTab.value = index,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  margin: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    gradient: isSelected
                                        ? LinearGradient(colors: [primaryGreen, primaryGreen.withOpacity( 0.8)])
                                        : null,
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: isSelected
                                        ? [
                                      BoxShadow(
                                        color: primaryGreen.withOpacity( 0.4 + pulse.value * 0.2),
                                        blurRadius: 10, spreadRadius: 2, offset: const Offset(0,3),
                                      ),
                                    ]
                                        : null,
                                  ),
                                  child: Center(
                                    child: Text(
                                      tabs[index],
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                        color: isSelected ? pureWhite : navyBlue.withOpacity( 0.7),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      );
                    },
                  ),

                  // List / Loading / Error
                  Expanded(
                    child: loading.value
                        ? const Center(child: CircularProgressIndicator())
                        : errorText.value != null
                        ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          'Failed to load agenda.\n${errorText.value}',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(fontSize: 14),
                        ),
                      ),
                    )
                        : RefreshIndicator(
                      onRefresh: () => fetch(force: true),
                      child: Builder(
                        builder: (context) {
                          if (listForTab.isEmpty) {
                            final isMySchedule = currentTab.value == tabsDates.value.length;
                            return ListView(
                              children: [
                                const SizedBox(height: 120),
                                Icon(
                                  isMySchedule ? Icons.star_border : Icons.event_busy,
                                  size: 80,
                                  color: navyBlue.withOpacity( 0.3),
                                ),
                                const SizedBox(height: 20),
                                Center(
                                  child: Text(
                                    isMySchedule
                                        ? 'No sessions in your schedule yet'
                                        : 'No sessions available',
                                    style: GoogleFonts.inter(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: navyBlue.withOpacity( 0.6),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }

                          return AnimatedBuilder(
                            animation: Listenable.merge([cardAnim, parallax]),
                            builder: (context, _) {
                              return ListView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                itemCount: listForTab.length,
                                itemBuilder: (context, index) {
                                  final s = listForTab[index];
                                  final trackColor = s.trackColor;
                                  final isStarred = starred.value.contains(s.id);

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 20),
                                    decoration: BoxDecoration(
                                      color: pureWhite,
                                      borderRadius: BorderRadius.circular(24),
                                      boxShadow: [
                                        BoxShadow(color: Colors.white.withOpacity( 0.7), offset: const Offset(-6, -6), blurRadius: 12),
                                        BoxShadow(color: Colors.black.withOpacity( 0.15 + cardAnim.value * 0.05), offset: const Offset(6,6), blurRadius: 12),
                                        BoxShadow(color: trackColor.withOpacity( 0.2 + parallax.value * 0.1), blurRadius: 20, offset: const Offset(0,4)),
                                      ],
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: () { selectedAgenda.value = s.raw; isModalOpen.value = true; },
                                        borderRadius: BorderRadius.circular(24),
                                        child: Padding(
                                          padding: const EdgeInsets.all(20),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                                    decoration: BoxDecoration(
                                                      gradient: LinearGradient(colors: [trackColor.withOpacity( 0.15), trackColor.withOpacity( 0.08)]),
                                                      borderRadius: BorderRadius.circular(12),
                                                      border: Border.all(color: trackColor.withOpacity( 0.3), width: 1.5),
                                                    ),
                                                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                                                      Icon(Icons.access_time, size: 14, color: trackColor),
                                                      const SizedBox(width: 6),
                                                      Text(s.time, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: trackColor)),
                                                    ]),
                                                  ),
                                                  const Spacer(),
                                                  IconButton(
                                                    onPressed: () => toggleStar(s.id),
                                                    icon: Icon(
                                                      isStarred ? Icons.star : Icons.star_border,
                                                      color: isStarred ? accentGold : navyBlue.withOpacity( 0.4),
                                                      size: 28,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 16),
                                              Text(
                                                s.title,
                                                style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800, color: navyBlue, height: 1.3),
                                                maxLines: 2, overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 12),
                                              if (s.speakerName != null)
                                                Row(children: [
                                                  Icon(Icons.person, size: 16, color: navyBlue.withOpacity( 0.6)),
                                                  const SizedBox(width: 8),
                                                  Text(s.speakerName!, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: navyBlue.withOpacity( 0.7))),
                                                ]),
                                              if (s.room != null) ...[
                                                const SizedBox(height: 8),
                                                Row(children: [
                                                  Icon(Icons.location_on, size: 16, color: navyBlue.withOpacity( 0.6)),
                                                  const SizedBox(width: 8),
                                                  Text(s.room!, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: navyBlue.withOpacity( 0.7))),
                                                ]),
                                              ],
                                              const SizedBox(height: 12),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                                decoration: BoxDecoration(
                                                  color: trackColor.withOpacity( 0.15),
                                                  borderRadius: BorderRadius.circular(8),
                                                  border: Border.all(color: trackColor.withOpacity( 0.3)),
                                                ),
                                                child: Row(mainAxisSize: MainAxisSize.min, children: [
                                                  Container(width: 8, height: 8, decoration: BoxDecoration(color: trackColor, shape: BoxShape.circle)),
                                                  const SizedBox(width: 8),
                                                  Text(s.trackLabel, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: trackColor)),
                                                ]),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Modal
            if (isModalOpen.value && selectedAgenda.value != null)
              GestureDetector(
                onTap: () => isModalOpen.value = false,
                child: Container(
                  color: Colors.black.withOpacity( 0.7),
                  child: Center(
                    child: GestureDetector(
                      onTap: () {},
                      child: _AgendaModal(
                        agenda: selectedAgenda.value!,
                        color: _trackColor(selectedAgenda.value!),
                        onClose: () => isModalOpen.value = false,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: const FixedBottomNav(currentIndex: 1),
    );
  }
}

// ===== VM =====
class _SessionVM {
  final String id;
  final String title;
  final String time;
  final String trackLabel;
  final Color trackColor;
  final String? speakerName;
  final String? room;
  final Agenda raw;

  _SessionVM({
    required this.id,
    required this.title,
    required this.time,
    required this.trackLabel,
    required this.trackColor,
    required this.raw,
    this.speakerName,
    this.room,
  });

  factory _SessionVM.fromAgenda(Agenda a, Color color, String timeText) {
    final speakerName = a.speaker?.name;
    final trackLabel  = a.speaker?.org ?? 'General';
    return _SessionVM(
      id: a.id.toString(),
      title: a.title,
      time: timeText,
      trackLabel: trackLabel,
      trackColor: color,
      room: a.room,
      speakerName: speakerName,
      raw: a,
    );
  }
}

// ===== Modal =====
class _AgendaModal extends StatelessWidget {
  final Agenda agenda;
  final Color color;
  final VoidCallback onClose;

  const _AgendaModal({super.key, required this.agenda, required this.color, required this.onClose});

  @override
  Widget build(BuildContext context) {
    const pureWhite = Color(0xFFFFFFFF);
    const navyBlue  = Color(0xFF1A1F3A);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
      constraints: const BoxConstraints(maxWidth: 600),
      decoration: BoxDecoration(
        color: pureWhite,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(color: color.withOpacity( 0.4), blurRadius: 40, spreadRadius: 8),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [color, color.withOpacity( 0.7)]),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(agenda.title,
                              style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w900, color: pureWhite, height: 1.3)),
                          const SizedBox(height: 12),
                          Text(_composeTime(agenda),
                              style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: pureWhite)),
                        ],
                      ),
                    ),
                    IconButton(onPressed: onClose, icon: const Icon(Icons.close, color: Colors.white, size: 28)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (agenda.speaker?.name != null) Row(children: [
                      const Icon(Icons.person, size: 20, color: navyBlue),
                      const SizedBox(width: 12),
                      Text(agenda.speaker!.name!, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800, color: navyBlue)),
                    ]),
                    if (agenda.room != null) ...[
                      const SizedBox(height: 12),
                      Row(children: [
                        const Icon(Icons.location_on, size: 20, color: navyBlue),
                        const SizedBox(width: 12),
                        Text(agenda.room!, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: navyBlue.withOpacity( 0.7))),
                      ]),
                    ],
                    const SizedBox(height: 24),
                    Text('Description', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800, color: navyBlue)),
                    const SizedBox(height: 12),
                    Text(agenda.description ?? '—',
                        style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: navyBlue.withOpacity( 0.8), height: 1.6)),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity, height: 54,
                      child: ElevatedButton(
                        onPressed: onClose,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: color, foregroundColor: pureWhite, elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Text('Close', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _composeTime(Agenda a) {
    final s = a.startTime, e = a.endTime;
    if (s == null && e == null) return a.date ?? '';
    if (s != null && e != null) return '${a.date ?? ''} • $s - $e';
    return '${a.date ?? ''} • ${s ?? e!}';
  }
}

// ===== Header painter =====
class _HeaderPatternPainter extends CustomPainter {
  final double animationValue;
  final double pulseValue;

  _HeaderPatternPainter({required this.animationValue, required this.pulseValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 2.0;
    final spacing = 40.0 + (pulseValue * 5);
    for (double i = 0; i < size.width + spacing; i += spacing) {
      for (double j = 0; j < size.height + spacing; j += spacing) {
        final offset = Offset(
          i + math.sin((animationValue * math.pi * 2) + (j / 30)) * 8,
          j + math.cos((animationValue * math.pi * 2) + (i / 30)) * 8,
        );
        paint.color = const Color(0xFFFFFFFF).withOpacity( 0.08 + pulseValue * 0.06);
        canvas.drawCircle(offset, 3 + (pulseValue * 2), paint);
      }
    }

    final linePaint = Paint()
      ..color = const Color(0xFFFDB913).withOpacity( 0.12 + animationValue * 0.08)
      ..strokeWidth = 1.5;

    for (int i = 0; i < 4; i++) {
      final y = (size.height / 4) * i + (animationValue * 15);
      final path = Path()..moveTo(0, y);
      for (double x = 0; x <= size.width; x += 10) {
        final waveY = y + math.sin((x / 30) + (animationValue * math.pi * 2)) * 4;
        path.lineTo(x, waveY);
      }
      canvas.drawPath(path, linePaint);
    }
  }

  @override
  bool shouldRepaint(_HeaderPatternPainter old) => old.animationValue != animationValue || old.pulseValue != pulseValue;
}

// ===== Date helpers (namespaced to avoid duplicates) =====
class AgendaDateFmt {
  static DateTime? parseYMD(String? ymd) {
    if (ymd == null) return null;
    try {
      final p = ymd.split('-');
      if (p.length != 3) return null;
      return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
    } catch (_) {
      return null;
    }
  }

  static String formatYMD(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static String humanRange(List<DateTime> ds) {
    if (ds.isEmpty) return '';
    final first = ds.first, last = ds.last;
    if (formatYMD(first) == formatYMD(last)) {
      return '${_month(first.month)} ${first.day}, ${first.year}';
    }
    return '${_month(first.month)} ${first.day}–${_month(last.month)} ${last.day}, ${last.year}';
  }

  static String _month(int m) {
    const names = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return names[(m - 1).clamp(0, 11)];
  }
}

