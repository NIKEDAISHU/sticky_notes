import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/note.dart';
import '../themes/app_themes.dart';
import '../widgets/sidebar.dart';
import '../widgets/note_editor.dart';
import '../widgets/completion_animation.dart';

class MinimalistTechScreen extends StatelessWidget {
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

  const MinimalistTechScreen({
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
      backgroundColor: const Color(0xFF1a1a1a),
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
                Expanded(child: _buildBentoContent(context)),
                _buildArchiveFooter(),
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
        color: Colors.white.withValues(alpha: 0.05),
      ),
      child: Row(
        children: [
          Text(
            '工作区_01',
            style: GoogleFonts.epilogue(
              fontSize: 36,
              fontWeight: FontWeight.w900,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            '环境层: 活跃',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              color: const Color(0xFFbcb9b7),
              letterSpacing: 3,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: Icon(Icons.palette_outlined, color: Colors.white.withValues(alpha: 0.5)),
            onPressed: () {},
          ),
          IconButton(
            icon: Icon(Icons.settings_outlined, color: Colors.white.withValues(alpha: 0.5)),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 16,
            backgroundColor: Colors.white.withValues(alpha: 0.1),
            child: Icon(Icons.person, size: 18, color: Colors.white.withValues(alpha: 0.5)),
          ),
        ],
      ),
    );
  }

  Widget _buildBentoContent(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1a1a1a),
        gradient: RadialGradient(
          center: const Alignment(0, 0),
          radius: 1,
          colors: [
            Colors.white.withValues(alpha: 0.05),
            Colors.transparent,
          ],
        ),
      ),
      child: notes.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.grid_view_rounded,
                    size: 64,
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '暂无便签',
                    style: GoogleFonts.epilogue(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Wrap(
                spacing: 24,
                runSpacing: 24,
                children: notes.asMap().entries.map((entry) {
                  return _MinimalistTechNoteCard(
                    note: entry.value,
                    index: entry.key,
                    onTap: () => _showNoteEditor(context, note: entry.value),
                    onRestore: currentTab == NavigationTab.trash ? () => onRestoreNote?.call(entry.value.id) : null,
                    onToggleComplete: currentTab == NavigationTab.board ? (value) => onToggleComplete(value, entry.value) : (value) {},
                  );
                }).toList(),
              ),
            ),
    );
  }

  Widget _buildArchiveFooter() {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: 0.4),
          ],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.delete_outline,
                  color: const Color(0xFFb92902).withValues(alpha: 0.8),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  '拖动到归档',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    color: const Color(0xFFbcb9b7),
                    letterSpacing: 2,
                  ),
                ),
              ],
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

/// Animated minimalist tech note card with pixel dissolve effect
class _MinimalistTechNoteCard extends StatefulWidget {
  final Note note;
  final int index;
  final VoidCallback onTap;
  final VoidCallback? onRestore;
  final Function(bool) onToggleComplete;

  const _MinimalistTechNoteCard({
    required this.note,
    required this.index,
    required this.onTap,
    this.onRestore,
    required this.onToggleComplete,
  });

  @override
  State<_MinimalistTechNoteCard> createState() => _MinimalistTechNoteCardState();
}

class _MinimalistTechNoteCardState extends State<_MinimalistTechNoteCard> {
  bool _isAnimatingCompletion = false;

  void _handleToggleComplete() {
    if (_isAnimatingCompletion) return;
    setState(() => _isAnimatingCompletion = true);
  }

  void _onAnimationComplete() {
    setState(() => _isAnimatingCompletion = false);
    widget.onToggleComplete(true);
  }

  @override
  Widget build(BuildContext context) {
    final glassColor = Colors.white.withValues(alpha: 0.1);
    final isLarge = widget.index == 0;

    Widget cardContent = GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: isLarge ? 400 : 280,
        constraints: BoxConstraints(minHeight: isLarge ? 300 : 180),
        decoration: BoxDecoration(
          color: glassColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 15,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: const Color(0xFFfec330),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Primary Sprint',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFfec330),
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (widget.note.title.isNotEmpty)
              Text(
                widget.note.title,
                style: GoogleFonts.epilogue(
                  fontSize: isLarge ? 28 : 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            const SizedBox(height: 12),
            Text(
              widget.note.content,
              style: GoogleFonts.courierPrime(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.7),
                height: 1.6,
              ),
              maxLines: isLarge ? 6 : 4,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    if (widget.onRestore != null)
                      GestureDetector(
                        onTap: widget.onRestore,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.2),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Icon(
                            Icons.restore,
                            size: 12,
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                        ),
                      )
                    else ...[
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.2),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.1),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  'DUE: ${_formatDate(widget.note.updatedAt)}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    color: const Color(0xFFbcb9b7),
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (_isAnimatingCompletion) {
      return MinimalistTechCompletionAnimation(
        note: widget.note,
        child: cardContent,
        onAnimationComplete: _onAnimationComplete,
        startAnimation: true,
      );
    }

    return cardContent;
  }

  String _formatDate(DateTime date) {
    final months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
                    'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
    return '${months[date.month - 1]} ${date.day}';
  }
}
