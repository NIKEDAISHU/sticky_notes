import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/note.dart';
import '../themes/app_themes.dart';
import '../widgets/sidebar.dart';
import '../widgets/note_editor.dart';
import '../widgets/completion_animation.dart';

class FridgeBoardScreen extends StatelessWidget {
  final AppTheme theme;
  final List<Note> notes;
  final Function(Note) onSaveNote;
  final Function(String) onDeleteNote;
  final Function(String)? onArchiveNote;
  final Function(String)? onRestoreNote;
  final Function(bool, Note) onToggleComplete;
  final Function(String) onThemeSelected;
  final NavigationTab currentTab;
  final Function(NavigationTab)? onTabChanged;

  const FridgeBoardScreen({
    super.key,
    required this.theme,
    required this.notes,
    required this.onSaveNote,
    required this.onDeleteNote,
    this.onArchiveNote,
    this.onRestoreNote,
    required this.onToggleComplete,
    required this.onThemeSelected,
    this.currentTab = NavigationTab.board,
    this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFe6e2df),
      body: Row(
        children: [
          Sidebar(
            theme: theme,
            onAddNote: () => _showNoteEditor(context),
            onThemeSelected: onThemeSelected,
            currentThemeId: theme.name,
            currentTab: currentTab,
            onTabChanged: onTabChanged,
          ),
          Expanded(
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(child: _buildFridgeContent(context)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
      ),
      child: Row(
        children: [
          Text(
            '冰箱贴',
            style: GoogleFonts.epilogue(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF393836),
            ),
          ),
          const SizedBox(width: 32),
          _buildNavTab('厨房墙', isSelected: true),
          _buildNavTab('购物清单'),
          _buildNavTab('食谱'),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.push_pin_outlined),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 18,
            backgroundColor: const Color(0xFFd6d3d1),
            child: const Icon(Icons.person, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildNavTab(String label, {bool isSelected = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFfef3c7) : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: isSelected
            ? Border.all(color: const Color(0xFFf59e0b), width: 2)
            : null,
      ),
      child: Text(
        label,
        style: GoogleFonts.epilogue(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: isSelected ? const Color(0xFF92400e) : const Color(0xFF6b7280),
        ),
      ),
    );
  }

  Widget _buildFridgeContent(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFd6d3d1),
            const Color(0xFFa8a29e),
            const Color(0xFF78716c),
          ],
        ),
      ),
      child: Stack(
        children: [
          if (notes.isEmpty)
            Center(
              child: Text(
                '你的冰箱是空的！\n添加一些便签开始吧。',
                textAlign: TextAlign.center,
                style: GoogleFonts.gaegu(
                  fontSize: 24,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
            )
          else
            ...notes.asMap().entries.map((entry) {
              final positions = [
                {'left': 0.1, 'top': 0.15, 'rotation': -1.5},
                {'left': 0.25, 'top': 0.40, 'rotation': 1.0},
                {'left': 0.60, 'top': 0.20, 'rotation': 2.0},
                {'left': 0.15, 'top': 0.70, 'rotation': -0.5},
                {'left': 0.65, 'top': 0.65, 'rotation': 1.5},
              ];
              final pos = positions[entry.key % positions.length];
              return Positioned(
                left: MediaQuery.of(context).size.width * (pos['left'] as double) - 128,
                top: MediaQuery.of(context).size.height * (pos['top'] as double),
                child: _FridgeNoteCard(
                  note: entry.value,
                  rotation: (pos['rotation'] as double) * 3.14159 / 180,
                  index: entry.key,
                  onTap: () => _showNoteEditor(context, note: entry.value),
                  onDelete: () => onDeleteNote(entry.value.id),
                  onRestore: currentTab == NavigationTab.trash ? () => onRestoreNote?.call(entry.value.id) : null,
                  onToggleComplete: currentTab == NavigationTab.board ? (value) => onToggleComplete(value, entry.value) : (value) {},
                ),
              );
            }),
          Positioned(
            bottom: 24,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.delete_sweep, color: theme.textColor.withValues(alpha: 0.5)),
                    const SizedBox(width: 8),
                    Text(
                      '拖动到归档',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: theme.textColor.withValues(alpha: 0.5),
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showNoteEditor(BuildContext context, {Note? note}) {
    showDialog(
      context: context,
      builder: (context) => NoteEditor(
        note: note,
        theme: theme,
        onSave: onSaveNote,
      ),
    );
  }
}

/// Animated fridge note card with magnet pull-up effect
class _FridgeNoteCard extends StatefulWidget {
  final Note note;
  final double rotation;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback? onRestore;
  final Function(bool) onToggleComplete;

  const _FridgeNoteCard({
    required this.note,
    required this.rotation,
    required this.index,
    required this.onTap,
    required this.onDelete,
    this.onRestore,
    required this.onToggleComplete,
  });

  @override
  State<_FridgeNoteCard> createState() => _FridgeNoteCardState();
}

class _FridgeNoteCardState extends State<_FridgeNoteCard> {
  bool _isAnimatingCompletion = false;

  void _handleToggleComplete(bool newValue) {
    if (_isAnimatingCompletion) return;

    if (newValue) {
      setState(() => _isAnimatingCompletion = true);
    } else {
      widget.onToggleComplete(newValue);
    }
  }

  void _onAnimationComplete() {
    setState(() => _isAnimatingCompletion = false);
    widget.onToggleComplete(true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = [
      const Color(0xFFf7a48b),
      const Color(0xFFfec330),
      const Color(0xFFd1fae5),
      const Color(0xFFf7c7b7),
      const Color(0xFFddd6fe),
    ];
    final noteColor = colors[widget.index % colors.length];
    final magnetColors = [
      const Color(0xFFef4444),
      const Color(0xFF3b82f6),
      const Color(0xFFeab308),
      const Color(0xFFa855f7),
      const Color(0xFFf97316),
    ];
    final magnetColor = magnetColors[widget.index % magnetColors.length];

    Widget cardContent = Transform.rotate(
      angle: widget.rotation,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          width: 280,
          constraints: const BoxConstraints(minHeight: 160),
          decoration: BoxDecoration(
            color: noteColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Magnet (hidden during animation)
              if (!_isAnimatingCompletion)
                Positioned(
                  top: -12,
                  left: 40,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: magnetColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.note.title.isNotEmpty)
                      Text(
                        widget.note.title,
                        style: GoogleFonts.gaegu(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF393836),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      widget.note.content,
                      style: GoogleFonts.gaegu(
                        fontSize: 18,
                        color: const Color(0xFF393836).withValues(alpha: 0.8),
                        decoration:
                            widget.note.isCompleted ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatDate(widget.note.updatedAt),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            color: const Color(0xFF393836).withValues(alpha: 0.5),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.onRestore != null)
                              GestureDetector(
                                onTap: widget.onRestore,
                                child: Icon(
                                  Icons.restore,
                                  size: 20,
                                  color: const Color(0xFF393836).withValues(alpha: 0.5),
                                ),
                              ),
                            if (widget.onRestore == null && widget.onToggleComplete != null)
                              GestureDetector(
                                onTap: () => _handleToggleComplete(!widget.note.isCompleted),
                                child: Icon(
                                  widget.note.isCompleted
                                      ? Icons.check_circle
                                      : Icons.circle_outlined,
                                  size: 20,
                                  color: const Color(0xFF393836).withValues(alpha: 0.5),
                                ),
                              ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: widget.onDelete,
                              child: Icon(
                                widget.onRestore != null
                                    ? Icons.delete_forever
                                    : Icons.delete_outline,
                                size: 20,
                                color: const Color(0xFF393836).withValues(alpha: 0.5),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (_isAnimatingCompletion) {
      return FridgeCompletionAnimation(
        note: widget.note,
        child: cardContent,
        onAnimationComplete: _onAnimationComplete,
        startAnimation: true,
      );
    }

    return cardContent;
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
