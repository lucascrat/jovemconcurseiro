import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../domain/providers/curriculum_provider.dart';
import '../../theme.dart';
import 'study_player_screen.dart';

class TopicsListScreen extends ConsumerWidget {
  final String subjectId;
  final String subjectName;

  const TopicsListScreen({
    super.key,
    required this.subjectId,
    required this.subjectName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topicsAsync = ref.watch(topicsProvider(subjectId));

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(
          subjectName,
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, color: AppTheme.onSurface, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.onSurface, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: AppTheme.background,
        elevation: 0,
        centerTitle: true,
      ),
      body: topicsAsync.when(
        data: (topics) => topics.isEmpty
            ? const Center(child: Text('Nenhum tópico cadastrado para esta matéria.'))
            : ListView.builder(
                padding: const EdgeInsets.all(24),
                itemCount: topics.length,
                itemBuilder: (context, index) {
                  final topic = topics[index];
                  final isExtra = topic.id.startsWith('pdf-');

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isExtra ? AppTheme.secondary.withOpacity(0.1) : AppTheme.primary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isExtra ? Icons.menu_book_rounded : Icons.play_circle_outline_rounded,
                          color: isExtra ? AppTheme.secondary : AppTheme.primary,
                        ),
                      ),
                      title: Text(
                        topic.title,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      subtitle: Text(
                        isExtra ? 'Material PDF Extraído' : 'Vídeo-aula',
                        style: GoogleFonts.manrope(
                          fontSize: 12,
                          color: AppTheme.outline,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppTheme.outlineVariant),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => StudyPlayerScreen(topicId: topic.id),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Erro ao carregar tópicos: $err')),
      ),
    );
  }
}
