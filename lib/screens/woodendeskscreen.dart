import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/note.dart';
import '../themes/app_themes.dart';
import '../widgets/sidebar.dart';
import '../widgets/note_editor.dart';
import '../widgets/completion_animation.dart';

class WoodenDeskScreen extends StatelessWidget {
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

  const WoodenDeskScreen({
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
      backgroundColor: const Color(0xFF2a1b0a),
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
                Expanded(child: _buildDeskContent(context)),
                _buildArchiveZone(),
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
            '木质桌面',
            style: GoogleFonts.epilogue(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF92400e),
            ),
          ),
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
            backgroundColor: const Color(0xFFebe7e5),
            child: const Icon(Icons.person, size: 18, color: Color(0xFF6b7280)),
          ),
        ],
      ),
    );
  }

  Widget _buildDeskContent(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF2a1b0a),
            const Color(0xFF1a0f05),
          ],
        ),
      ),
      child: Stack(
        children: [
          Center(
            child: notes.isEmpty
                ? Text(
                    '你的桌面很干净。\n添加一个便签开始吧。',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.reenieBeanie(
                      fontSize: 32,
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                  )
                : _WoodenDeskMainNoteCard(
                    note: notes.first,
                    onTap: () => _showNoteEditor(context, note: notes.first),
                    onRestore: currentTab == NavigationTab.trash ? () => onRestoreNote?.call(notes.first.id) : null,
                    onToggleComplete: currentTab == NavigationTab.board ? (value) => onToggleComplete(value, notes.first) : (value) {},
                  ),
          ),
          if (notes.length > 1) ...[
            Positioned(
              top: 80,
              right: 80,
              child: _WoodenDeskFloatingNoteCard(
                note: notes[1],
                rotation: 3,
                color: const Color(0xFFf7c7b7),
                onTap: () => _showNoteEditor(context, note: notes[1]),
              ),
            ),
          ],
          if (notes.length > 2)
            Positioned(
              bottom: 100,
              left: 40,
              child: _WoodenDeskFloatingNoteCard(
                note: notes[2],
                rotation: -6,
                color: const Color(0xFFf7a48b),
                onTap: () => _showNoteEditor(context, note: notes[2]),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildArchiveZone() {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: const Color(0xFFebe7e5),
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.archive_outlined,
              color: theme.textColor.withValues(alpha: 0.4),
            ),
            const SizedBox(width: 8),
            Text(
              '拖动便签到这里归档',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: theme.textColor.withValues(alpha: 0.4),
                letterSpacing: 2,
              ),
            ),
          ],
        ),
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

/// Animated wooden desk main note card with wind blow effect
class _WoodenDeskMainNoteCard extends StatefulWidget {
  final Note note;
  final VoidCallback onTap;
  final VoidCallback? onRestore;
  final Function(bool) onToggleComplete;

  const _WoodenDeskMainNoteCard({
    required this.note,
    required this.onTap,
    this.onRestore,
    required this.onToggleComplete,
  });

  @override
  State<_WoodenDeskMainNoteCard> createState() => _WoodenDeskMainNoteCardState();
}

class _WoodenDeskMainNoteCardState extends State<_WoodenDeskMainNoteCard> {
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
      angle: -0.01,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          width: 500,
          constraints: const BoxConstraints(minHeight: 400),
          decoration: BoxDecoration(
            color: const Color(0xFFfdf8f6),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 40,
                offset: const Offset(15, 15),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Push pin (hidden during animation)
              if (!_isAnimatingCompletion)
                Positioned(
                  top: -12,
                  left: 230,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: const Color(0xFFf95630),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.only(bottom: 16),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Color(0xFFfec330),
                            width: 2,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Detailed Planning Phase',
                              style: GoogleFonts.epilogue(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF393836).withValues(alpha: 0.6),
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFfec330),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFf7a48b),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatDate(widget.note.updatedAt),
                          style: GoogleFonts.reenieBeanie(
                            fontSize: 24,
                            color: const Color(0xFF815c4e),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    ...widget.note.content.split('\n').asMap().entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () => _handleToggleComplete(!widget.note.isCompleted),
                              child: Icon(
                                widget.note.isCompleted
                                    ? Icons.check_circle
                                    : Icons.circle_outlined,
                                size: 20,
                                color: widget.note.isCompleted
                                    ? const Color(0xFFbe2d06).withValues(alpha: 0.6)
                                    : const Color(0xFF393836).withValues(alpha: 0.3),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                entry.value,
                                style: GoogleFonts.reenieBeanie(
                                  fontSize: 28,
                                  color: widget.note.isCompleted
                                      ? const Color(0xFF393836).withValues(alpha: 0.4)
                                      : const Color(0xFF393836).withValues(alpha: 0.9),
                                  decoration: widget.note.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Document #482-TTP',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            color: const Color(0xFF393836).withValues(alpha: 0.3),
                            letterSpacing: 1,
                          ),
                        ),
                        Row(
                          children: [
                            if (widget.onRestore != null)
                              GestureDetector(
                                onTap: widget.onRestore,
                                child: Icon(
                                  Icons.restore,
                                  size: 20,
                                  color: const Color(0xFF393836).withValues(alpha: 0.3),
                                ),
                              ),
                            Icon(
                              Icons.share,
                              size: 20,
                              color: const Color(0xFF393836).withValues(alpha: 0.3),
                            ),
                            const SizedBox(width: 12),
                            Icon(
                              Icons.more_vert,
                              size: 20,
                              color: const Color(0xFF393836).withValues(alpha: 0.3),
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
      return WoodenDeskCompletionAnimation(
        note: widget.note,
        child: cardContent,
        onAnimationComplete: _onAnimationComplete,
        startAnimation: true,
      );
    }

    return cardContent;
  }

  String _formatDate(DateTime date) {
    final months = ['January', 'February', 'March', 'April', 'May', 'June',
                    'July', 'August', 'September', 'October', 'November', 'December'];
    return '${months[date.month - 1]} ${date.day}th, ${date.year}';
  }
}

/// Animated wooden desk floating note card
class _WoodenDeskFloatingNoteCard extends StatefulWidget {
  final Note note;
  final double rotation;
  final Color color;
  final VoidCallback onTap;

  const _WoodenDeskFloatingNoteCard({
    required this.note,
    required this.rotation,
    required this.color,
    required this.onTap,
  });

  @override
  State<_WoodenDeskFloatingNoteCard> createState() => _WoodenDeskFloatingNoteCardState();
}

class _WoodenDeskFloatingNoteCardState extends State<_WoodenDeskFloatingNoteCard> {
  bool _isAnimatingCompletion = false;

  void _handleToggleComplete() {
    if (_isAnimatingCompletion) return;
    setState(() => _isAnimatingCompletion = true);
  }

  void _onAnimationComplete() {
    setState(() => _isAnimatingCompletion = false);
  }

  @override
  Widget build(BuildContext context) {
    Widget cardContent = Transform.rotate(
      angle: widget.rotation * 3.14159 / 180,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          width: 200,
          height: 120,
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 15,
                offset: const Offset(5, 5),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.note.title.isNotEmpty)
                Text(
                  widget.note.title,
                  style: GoogleFonts.reenieBeanie(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF393836),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: 8),
              Expanded(
                child: Text(
                  widget.note.content,
                  style: GoogleFonts.reenieBeanie(
                    fontSize: 16,
                    color: const Color(0xFF393836).withValues(alpha: 0.8),
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (_isAnimatingCompletion) {
      return WoodenDeskCompletionAnimation(
        note: widget.note,
        child: cardContent,
        onAnimationComplete: _onAnimationComplete,
        startAnimation: true,
      );
    }

    return cardContent;
  }
}
