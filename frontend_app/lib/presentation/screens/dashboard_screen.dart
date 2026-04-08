import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/providers/curriculum_provider.dart';
import '../../domain/models/subject.dart';
import '../../theme.dart';
import 'topics_list_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjectsAsync = ref.watch(subjectsProvider);
    final selectedLevel = ref.watch(selectedLevelProvider);
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            backgroundColor: AppTheme.background,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              title: Text(
                'Visão Geral',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  fontSize: 24,
                  color: AppTheme.onSurface,
                  letterSpacing: -1,
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications_none_rounded, color: AppTheme.onSurface),
                onPressed: () {},
              ),
              const SizedBox(width: 8),
              const CircleAvatar(
                radius: 18,
                backgroundColor: AppTheme.primary,
                child: Text(
                  'JC',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
              const SizedBox(width: 16),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  _buildChartCard(),
                  const SizedBox(height: 48),
                  
                  // Level Selector
                  _buildLevelSelector(ref, selectedLevel),
                  
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Matérias Disponíveis',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Dynamic Subjects List
                  subjectsAsync.when(
                    data: (subjects) => subjects.isEmpty 
                      ? const Center(child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Text('Nenhuma matéria encontrada para este nível.'),
                        ))
                      : Column(
                          children: subjects.map((subject) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _buildSubjectCard(
                              title: subject.name,
                              level: subject.level,
                              progress: 0.0,
                              color: _getSubjectColor(subject.name),
                              icon: _getSubjectIcon(subject.name),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => TopicsListScreen(
                                      subjectId: subject.id,
                                      subjectName: subject.name,
                                    ),
                                  ),
                                );
                              },
                            ),
                          )).toList(),
                        ),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => Center(child: Text('Erro: $err')),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildStatContainer(
            'Horas Hoje', 
            '2h 15m', 
            Icons.timer_rounded, 
            const Color(0xFF6C63FF),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: _buildStatContainer(
            'Sua Posição', 
            'Top 3%', 
            Icons.leaderboard_rounded, 
            const Color(0xFFFB7800),
          ),
        ),
      ],
    );
  }

  Widget _buildStatContainer(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 20),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 24, 
              fontWeight: FontWeight.w800, 
              color: AppTheme.onSurface,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 13, 
              color: AppTheme.outline, 
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartCard() {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.04),
            blurRadius: 40,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 8,
              centerSpaceRadius: 70,
              sections: [
                PieChartSectionData(
                  color: AppTheme.primary, 
                  value: 40, 
                  radius: 20,
                  showTitle: false,
                ),
                PieChartSectionData(
                  color: const Color(0xFFFB7800), 
                  value: 30, 
                  radius: 16,
                  showTitle: false,
                ),
                PieChartSectionData(
                  color: const Color(0xFF00C2FF), 
                  value: 15, 
                  radius: 14,
                  showTitle: false,
                ),
                PieChartSectionData(
                  color: const Color(0xFFC3C6D6), 
                  value: 15, 
                  radius: 12,
                  showTitle: false,
                ),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '85%',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.onSurface,
                  letterSpacing: -1,
                ),
              ),
              Text(
                'Concluído',
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  color: const Color(0xFF737785),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLevelSelector(WidgetRef ref, String? selectedLevel) {
    const levels = ['Fundamental', 'Médio', 'Superior'];
    
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _levelChip(ref, 'Todos', null, selectedLevel == null),
          ...levels.map((level) => Padding(
            padding: const EdgeInsets.only(left: 8),
            child: _levelChip(ref, level, level, selectedLevel == level),
          )),
        ],
      ),
    );
  }

  Widget _levelChip(WidgetRef ref, String label, String? value, bool isSelected) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        ref.read(selectedLevelProvider.notifier).state = value;
      },
      selectedColor: AppTheme.primary.withOpacity(0.2),
      backgroundColor: AppTheme.surfaceContainerLowest,
      labelStyle: GoogleFonts.plusJakartaSans(
        color: isSelected ? AppTheme.primary : AppTheme.outline,
        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
        fontSize: 13,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      side: BorderSide(color: isSelected ? AppTheme.primary.withOpacity(0.2) : Colors.transparent),
    );
  }

  Color _getSubjectColor(String name) {
    final n = name.toLowerCase();
    if (n.contains('portugu')) return Colors.blueAccent;
    if (n.contains('matem') || n.contains('rlm')) return Colors.orangeAccent;
    if (n.contains('direit')) return Colors.greenAccent;
    if (n.contains('inform')) return Colors.purpleAccent;
    if (n.contains('adminis')) return Colors.tealAccent;
    return Colors.indigoAccent;
  }

  IconData _getSubjectIcon(String name) {
    final n = name.toLowerCase();
    if (n.contains('portugu')) return Icons.language_rounded;
    if (n.contains('matem') || n.contains('rlm')) return Icons.calculate_rounded;
    if (n.contains('direit')) return Icons.gavel_rounded;
    if (n.contains('inform')) return Icons.laptop_rounded;
    if (n.contains('adminis')) return Icons.business_center_rounded;
    return Icons.book_rounded;
  }

  Widget _buildSubjectCard({
    required String title,
    required String level,
    required double progress,
    required Color color,
    required IconData icon,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1), 
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18, 
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  level,
                  style: GoogleFonts.manrope(
                    fontSize: 14, 
                    color: const Color(0xFF737785),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: AppTheme.surfaceContainer,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          const Icon(
            Icons.chevron_right_rounded, 
            color: Color(0xFFC3C6D6), 
            size: 32,
          ),
        ],
      ),
    );
  }
}
