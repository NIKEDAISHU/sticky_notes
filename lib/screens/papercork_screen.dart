import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/note.dart';
import '../themes/app_themes.dart';
import '../widgets/sidebar.dart';
import '../widgets/note_editor.dart';
import '../widgets/completion_animation.dart';

class PaperCorkScreen extends StatelessWidget {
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

  const PaperCorkScreen({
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
      backgroundColor: const Color(0xFFfdf8f6),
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
                Expanded(child: _buildPaperContent(context)),
                _buildFooter(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
      ),
      child: Row(
        children: [
          Text(
            '纸贴',
            style: GoogleFonts.epilogue(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF815f00),
            ),
          ),
          const SizedBox(width: 32),
          _buildNavItem('面板', isSelected: true),
          _buildNavItem('归档'),
          _buildNavItem('模板'),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.palette_outlined, color: Color(0xFF6b7280)),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Color(0xFF6b7280)),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 16,
            backgroundColor: const Color(0xFFfec330),
            child: const Icon(Icons.person, size: 18, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(String label, {bool isSelected = false}) {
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

  Widget _buildPaperContent(BuildContext context) {
    return Container(
      color: const Color(0xFFfdf8f6),
      child: notes.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.sticky_note_2_outlined,
                    size: 80,
                    color: const Color(0xFFfec330).withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    '你的纸贴板是空的',
                    style: GoogleFonts.indieFlower(
                      fontSize: 32,
                      color: const Color(0xFF393836).withValues(alpha: 0.5),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '点击"添加便签"创建你的第一个便签',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: const Color(0xFF393836).withValues(alpha: 0.4),
                    ),
                  ),
                ],
              ),
            )
          : Center(
              child: Wrap(
                spacing: 24,
                runSpacing: 24,
                alignment: WrapAlignment.center,
                children: notes.asMap().entries.map((entry) {
                  final rotations = [-1.0, 0.5, -1.5, 1.0, 0.0, -0.5];
                  final rotation = rotations[entry.key % rotations.length];
                  final colors = [
                    const Color(0xFFfec330),
                    const Color(0xFFf7c7b7),
                    const Color(0xFFf7a48b),
                    const Color(0xFFd1fae5),
                    const Color(0xFFbfdbfe),
                    const Color(0xFFddd6fe),
                  ];
                  return _PaperCorkNoteCard(
                    note: entry.value,
                    rotation: rotation,
                    color: colors[entry.key % colors.length],
                    onTap: () => _showNoteEditor(context, note: entry.value),
                    onDelete: () => onDeleteNote(entry.value.id),
                    onRestore: currentTab == NavigationTab.trash ? () => onRestoreNote?.call(entry.value.id) : null,
                    onToggleComplete: currentTab == NavigationTab.board ? (value) => onToggleComplete(value, entry.value) : (value) {},
                  );
                }).toList(),
              ),
            ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.5),
        border: Border(
          top: BorderSide(
            color: const Color(0xFFbcb9b7).withValues(alpha: 0.2),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            '© 2024 触感计划. 为专注而打造.',
            style: GoogleFonts.beVietnamPro(
              fontSize: 12,
              color: const Color(0xFF393836).withValues(alpha: 0.4),
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: () {},
            child: Text(
              'Privacy',
              style: GoogleFonts.beVietnamPro(
                fontSize: 12,
                color: const Color(0xFF393836).withValues(alpha: 0.4),
              ),
            ),
          ),
          TextButton(
            onPressed: () {},
            child: Text(
              'Terms',
              style: GoogleFonts.beVietnamPro(
                fontSize: 12,
                color: const Color(0xFF393836).withValues(alpha: 0.4),
              ),
            ),
          ),
          TextButton(
            onPressed: () {},
            child: Text(
              'Feedback',
              style: GoogleFonts.beVietnamPro(
                fontSize: 12,
                color: const Color(0xFF393836).withValues(alpha: 0.4),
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

/// Animated paper cork note card with corner tear effect
class _PaperCorkNoteCard extends StatefulWidget {
  final Note note;
  final double rotation;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback? onRestore;
  final Function(bool) onToggleComplete;

  const _PaperCorkNoteCard({
    required this.note,
    required this.rotation,
    required this.color,
    required this.onTap,
    required this.onDelete,
    this.onRestore,
    required this.onToggleComplete,
  });

  @override
  State<_PaperCorkNoteCard> createState() => _PaperCorkNoteCardState();
}

class _PaperCorkNoteCardState extends State<_PaperCorkNoteCard> {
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
    Widget cardContent = Transform.rotate(
      angle: widget.rotation * 3.14159 / 180,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          width: 300,
          constraints: const BoxConstraints(minHeight: 200),
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF393836).withValues(alpha: 0.08),
                blurRadius: 2,
                offset: const Offset(1, 1),
              ),
              BoxShadow(
                color: const Color(0xFF393836).withValues(alpha: 0.04),
                blurRadius: 15,
                offset: const Offset(10, 15),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Push pin (hidden during animation)
              if (!_isAnimatingCompletion)
                Positioned(
                  top: -6,
                  left: 140,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: const Color(0xFFf95630),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.note.title.isNotEmpty)
                      Text(
                        widget.note.title,
                        style: GoogleFonts.epilogue(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF393836),
                          decoration: widget.note.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    const SizedBox(height: 12),
                    Text(
                      widget.note.content,
                      style: GoogleFonts.indieFlower(
                        fontSize: 22,
                        color: const Color(0xFF393836).withValues(
                          alpha: widget.note.isCompleted ? 0.5 : 0.9,
                        ),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatDate(widget.note.updatedAt),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            color: const Color(0xFF393836).withValues(alpha: 0.4),
                            letterSpacing: 1,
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
                                  color: const Color(0xFF393836).withValues(alpha: 0.4),
                                ),
                              ),
                            if (widget.onRestore == null && widget.onToggleComplete != null)
                              GestureDetector(
                                onTap: () =>
                                    _handleToggleComplete(!widget.note.isCompleted),
                                child: Icon(
                                  widget.note.isCompleted
                                      ? Icons.check_circle
                                      : Icons.circle_outlined,
                                  size: 20,
                                  color:
                                      const Color(0xFF393836).withValues(alpha: 0.4),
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
                                color:
                                    const Color(0xFF393836).withValues(alpha: 0.4),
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
      return PaperCorkCompletionAnimation(
        note: widget.note,
        child: cardContent,
        onAnimationComplete: _onAnimationComplete,
        startAnimation: true,
      );
    }

    return cardContent;
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
