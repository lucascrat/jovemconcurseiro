import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../../domain/providers/curriculum_provider.dart';
import '../../theme.dart';

class StudyPlayerScreen extends ConsumerStatefulWidget {
  final String? topicId;
  const StudyPlayerScreen({super.key, this.topicId});

  @override
  ConsumerState<StudyPlayerScreen> createState() => _StudyPlayerScreenState();
}

class _StudyPlayerScreenState extends ConsumerState<StudyPlayerScreen> {
  YoutubePlayerController? _controller;
  bool _isPlayerReady = false;

  void _setupController(String videoUrl) {
    if (_controller != null) return;
    
    final videoId = YoutubePlayer.convertUrlToId(videoUrl);
    if (videoId == null) return;

    _controller = YoutubePlayerController(
      initialVideoId: videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: false,
      ),
    )..addListener(() {
      if (mounted && _controller!.value.isReady && !_isPlayerReady) {
        setState(() {
          _isPlayerReady = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.topicId == null) {
      return const Scaffold(
        body: Center(child: Text('Selecione um tópico no Dashboard para começar.')),
      );
    }

    final topicAsync = ref.watch(topicDetailProvider(widget.topicId!));

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(
          'Módulo de Estudo',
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
      body: topicAsync.when(
        data: (topic) {
          if (topic.videoUrl != null) {
            _setupController(topic.videoUrl!);
          }

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Video Player Section
                if (topic.videoUrl != null && _controller != null)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 8)),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: YoutubePlayer(
                        controller: _controller!,
                        showVideoProgressIndicator: true,
                        progressIndicatorColor: AppTheme.primary,
                      ),
                    ),
                  )
                else
                  Container(
                    height: 200,
                    margin: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.video_library_outlined, size: 48, color: AppTheme.outline),
                          SizedBox(height: 12),
                          Text('Vídeo indisponível para este tópico'),
                        ],
                      ),
                    ),
                  ),
                
                // Content Info
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        topic.title,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.onSurface,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      // Action Tools
                      Row(
                        children: [
                          _actionChip(Icons.psychology_rounded, 'Perguntar à IA'),
                          const SizedBox(width: 12),
                          _actionChip(Icons.file_download_outlined, 'Apostila PDF'),
                        ],
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // Extracted Content (PDF Reading Material)
                      if (topic.content != null && topic.content!.isNotEmpty) ...[
                        Text(
                          'Material de Leitura',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppTheme.outlineVariant.withOpacity(0.5)),
                          ),
                          child: Text(
                            topic.content!,
                            style: GoogleFonts.manrope(
                              fontSize: 15,
                              color: const Color(0xFF424654),
                              height: 1.6,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                      
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Erro ao carregar conteúdo: $err')),
      ),
    );
  }

  Widget _actionChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: AppTheme.primary),
          const SizedBox(width: 8),
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppTheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
