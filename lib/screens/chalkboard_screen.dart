import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/note.dart';
import '../themes/app_themes.dart';
import '../widgets/sidebar.dart';
import '../widgets/note_editor.dart';
import '../widgets/completion_animation.dart';

class ChalkboardScreen extends StatelessWidget {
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

  const ChalkboardScreen({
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
      backgroundColor: const Color(0xFF2D3436),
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
                Expanded(
                  child: _buildChalkboardContent(context),
                ),
                _buildChalkTray(context),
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
      decoration: const BoxDecoration(
        color: Color(0xFF2D3436),
        border: Border(
          bottom: BorderSide(
            color: Color(0xFF5D4037),
            width: 4,
          ),
        ),
      ),
      child: Row(
        children: [
          Text(
            '黑板',
            style: GoogleFonts.epilogue(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 4,
              shadows: [
                Shadow(
                  color: const Color(0xFFF4D03F).withValues(alpha: 0.5),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
          const SizedBox(width: 48),
          _buildHeaderNav('课堂', isSelected: true),
          _buildHeaderNav('作业'),
          _buildHeaderNav('归档'),
          const Spacer(),
          Icon(
            Icons.history,
            color: Colors.white.withValues(alpha: 0.7),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.settings,
            color: Colors.white.withValues(alpha: 0.7),
          ),
          const SizedBox(width: 16),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFF4D03F),
                width: 2,
              ),
            ),
            child: const Icon(
              Icons.person,
              color: Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderNav(String label, {bool isSelected = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        label.toUpperCase(),
        style: GoogleFonts.epilogue(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 2,
          color: isSelected
              ? const Color(0xFFF4D03F)
              : Colors.white.withValues(alpha: 0.7),
          shadows: isSelected
              ? [
                  Shadow(
                    color: const Color(0xFFF4D03F).withValues(alpha: 0.8),
                    blurRadius: 5,
                  ),
                ]
              : null,
        ),
      ),
    );
  }

  Widget _buildChalkboardContent(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF2D3436),
      ),
      child: notes.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.edit_note,
                    size: 64,
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '黑板上还没有粉笔字...',
                    style: GoogleFonts.gochiHand(
                      fontSize: 28,
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '点击"新建便签"开始!',
                    style: GoogleFonts.gochiHand(
                      fontSize: 20,
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(48),
              child: Wrap(
                spacing: 32,
                runSpacing: 32,
                children: notes.asMap().entries.map((entry) {
                  final index = entry.key;
                  final note = entry.value;
                  final rotations = [-0.017, 0.035, -0.035, 0.018, -0.026, 0.044];
                  final rotation = rotations[index % rotations.length];

                  // Some notes have erased effect
                  final hasEraserEffect = index == 2;

                  return Transform.rotate(
                    angle: rotation,
                    child: _ChalkNoteCard(
                      note: note,
                      rotation: rotation,
                      hasEraserEffect: hasEraserEffect,
                      onTap: () => _showNoteEditor(context, note: note),
                      onDelete: () => onDeleteNote(note.id),
                      onRestore: currentTab == NavigationTab.trash ? () => onRestoreNote?.call(note.id) : null,
                      onToggleComplete: currentTab == NavigationTab.board ? (value) => onToggleComplete(value, note) : (value) {},
                    ),
                  );
                }).toList(),
              ),
            ),
    );
  }

  Widget _buildChalkTray(BuildContext context) {
    return Container(
      height: 80,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF5D4037),
            Color(0xFF4E342E),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x4D000000),
            blurRadius: 10,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 48),
          // Eraser
          Container(
            width: 100,
            height: 44,
            decoration: const BoxDecoration(
              color: Color(0xFF8D6E63),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
              border: Border(
                bottom: BorderSide(
                  color: Color(0xFF5D4037),
                  width: 6,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD7CCC8),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    '品牌',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      color: Colors.white.withValues(alpha: 0.5),
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 32),
          // Chalk sticks
          _buildChalk(color: Colors.white, rotation: 12, height: 64),
          _buildChalk(color: const Color(0xFFFFF59D), rotation: -3, height: 64),
          _buildChalk(color: const Color(0xFFFFCDD2), rotation: 6, height: 56),
          _buildChalk(color: const Color(0xFFBBDEFB), rotation: -12, height: 64),
          _buildChalk(color: const Color(0xFFC8E6C9), rotation: 4, height: 48),
          const Spacer(),
          // Clear Board button
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '清空黑板',
              style: GoogleFonts.gochiHand(
                fontSize: 18,
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Add button
          GestureDetector(
            onTap: () => _showNoteEditor(context),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF5D4037),
                border: Border.all(
                  color: const Color(0xFFF4D03F),
                  width: 2,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x4D000000),
                    blurRadius: 8,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.add,
                color: Color(0xFFF4D03F),
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildChalk({required Color color, required double rotation, required double height}) {
    return Transform.rotate(
      angle: rotation * 3.14159 / 180,
      child: Container(
        width: 10,
        height: height,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 4,
              offset: Offset(2, 2),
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

/// Chalk-style note card with chalk border, strike-through effect, and eraser effect
class _ChalkNoteCard extends StatefulWidget {
  final Note note;
  final double rotation;
  final bool hasEraserEffect;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onRestore;
  final Function(bool)? onToggleComplete;

  const _ChalkNoteCard({
    required this.note,
    required this.rotation,
    required this.hasEraserEffect,
    this.onTap,
    this.onDelete,
    this.onRestore,
    this.onToggleComplete,
  });

  @override
  State<_ChalkNoteCard> createState() => _ChalkNoteCardState();
}

class _ChalkNoteCardState extends State<_ChalkNoteCard> {
  bool _isHovered = false;
  bool _isAnimatingCompletion = false;

  void _handleToggleComplete(bool newValue) {
    if (_isAnimatingCompletion) return;

    if (newValue) {
      // Start completion animation
      setState(() => _isAnimatingCompletion = true);
    } else {
      widget.onToggleComplete?.call(newValue);
    }
  }

  void _onAnimationComplete() {
    setState(() => _isAnimatingCompletion = false);
    widget.onToggleComplete?.call(true);
  }

  @override
  Widget build(BuildContext context) {
    Widget cardContent = MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isHovered ? 1.02 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: Container(
            width: 280,
            constraints: const BoxConstraints(minHeight: 200),
            decoration: BoxDecoration(
              // Chalk border effect
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.4),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.1),
                  blurRadius: 10,
                  spreadRadius: 0,
                ),
                const BoxShadow(
                  color: Color(0x1AFFFFFF),
                  blurRadius: 10,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Stack(
              children: [
                // Eraser effect overlay
                if (widget.hasEraserEffect)
                  Positioned.fill(
                    child: ClipRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                        child: Container(
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                    ),
                  ),
                // Main content
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      if (widget.note.title.isNotEmpty) ...[
                        Text(
                          widget.note.title,
                          style: GoogleFonts.gochiHand(
                            fontSize: 24,
                            color: widget.hasEraserEffect
                                ? Colors.white.withValues(alpha: 0.4)
                                : Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 1,
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                        const SizedBox(height: 16),
                      ],
                      // Content with chalk strike-through
                      _buildChalkText(
                        widget.note.content,
                        isCompleted: widget.note.isCompleted,
                        hasEraserEffect: widget.hasEraserEffect,
                      ),
                      const Spacer(),
                      // Footer
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(
                            Icons.push_pin,
                            color: Colors.white.withValues(alpha: 0.3),
                            size: 24,
                          ),
                          Row(
                            children: [
                              if (widget.onRestore != null)
                                GestureDetector(
                                  onTap: widget.onRestore,
                                  child: Icon(
                                    Icons.restore,
                                    color: Colors.white.withValues(alpha: 0.5),
                                    size: 20,
                                  ),
                                ),
                              if (widget.onToggleComplete != null && widget.onRestore == null) ...[
                                GestureDetector(
                                  onTap: () => _handleToggleComplete(!widget.note.isCompleted),
                                  child: Icon(
                                    widget.note.isCompleted
                                        ? Icons.check_box
                                        : Icons.check_box_outline_blank,
                                    color: Colors.white.withValues(alpha: 0.5),
                                    size: 20,
                                  ),
                                ),
                              ],
                              if (widget.onDelete != null) ...[
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: widget.onDelete,
                                  child: Icon(
                                    widget.onRestore != null
                                        ? Icons.delete_forever
                                        : Icons.delete_outline,
                                    color: Colors.white.withValues(alpha: 0.3),
                                    size: 20,
                                  ),
                                ),
                              ],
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
      ),
    );

    if (_isAnimatingCompletion) {
      return ChalkboardCompletionAnimation(
        note: widget.note,
        child: cardContent,
        onAnimationComplete: _onAnimationComplete,
        startAnimation: true,
      );
    }

    return cardContent;
  }

  Widget _buildChalkText(String text, {bool isCompleted = false, bool hasEraserEffect = false}) {
    if (!isCompleted) {
      return Text(
        text,
        style: GoogleFonts.gochiHand(
          fontSize: 18,
          color: hasEraserEffect
              ? Colors.white.withValues(alpha: 0.4)
              : Colors.white.withValues(alpha: 0.8),
        ),
      );
    }

    // Completed - show chalk strike-through effect
    return Stack(
      children: [
        Text(
          text,
          style: GoogleFonts.gochiHand(
            fontSize: 18,
            color: Colors.white.withValues(alpha: 0.4),
          ),
        ),
        // Chalk strike-through line
        Positioned(
          left: -10,
          right: -10,
          top: 0,
          child: Container(
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(2),
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.5),
                  blurRadius: 5,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
