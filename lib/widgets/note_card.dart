import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/note.dart';
import '../themes/app_themes.dart';

class NoteCard extends StatefulWidget {
  final Note note;
  final AppTheme theme;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final Function(bool)? onToggleComplete;
  final double rotation;

  const NoteCard({
    super.key,
    required this.note,
    required this.theme,
    this.onTap,
    this.onDelete,
    this.onToggleComplete,
    this.rotation = 0,
  });

  @override
  State<NoteCard> createState() => _NoteCardState();
}

class _NoteCardState extends State<NoteCard> {
  bool _isHovered = false;

  Color _getNoteColor() {
    try {
      return Color(int.parse(widget.note.color.replaceFirst('#', '0xFF')));
    } catch (e) {
      return widget.theme.primaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final noteColor = _getNoteColor();
    final textColor = _getContrastingTextColor(noteColor);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedRotation(
          turns: widget.rotation / 360,
          duration: const Duration(milliseconds: 300),
          child: AnimatedScale(
            scale: _isHovered ? 1.05 : 1.0,
            duration: const Duration(milliseconds: 200),
            child: Container(
              width: 280,
              constraints: const BoxConstraints(minHeight: 180),
              decoration: BoxDecoration(
                color: noteColor,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: _isHovered ? 0.15 : 0.08),
                    blurRadius: _isHovered ? 15 : 10,
                    offset: Offset(0, _isHovered ? 8 : 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.note.title.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Text(
                        widget.note.title,
                        style: GoogleFonts.getFont(
                          widget.theme.handwritingFont,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                          decoration: widget.note.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Text(
                      widget.note.content,
                      style: GoogleFonts.getFont(
                        widget.theme.handwritingFont,
                        fontSize: 16,
                        color: textColor.withValues(alpha: widget.note.isCompleted ? 0.5 : 0.9),
                        decoration: widget.note.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatDate(widget.note.updatedAt),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            color: textColor.withValues(alpha: 0.5),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.onToggleComplete != null)
                              GestureDetector(
                                onTap: () =>
                                    widget.onToggleComplete?.call(!widget.note.isCompleted),
                                child: Icon(
                                  widget.note.isCompleted
                                      ? Icons.check_circle
                                      : Icons.circle_outlined,
                                  size: 20,
                                  color: textColor.withValues(alpha: 0.5),
                                ),
                              ),
                            if (widget.onDelete != null) ...[
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: widget.onDelete,
                                child: Icon(
                                  Icons.delete_outline,
                                  size: 20,
                                  color: textColor.withValues(alpha: 0.5),
                                ),
                              ),
                            ],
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
      ),
    );
  }

  Color _getContrastingTextColor(Color backgroundColor) {
    final luminance = backgroundColor.computeLuminance();
    return luminance > 0.5 ? const Color(0xFF393836) : Colors.white;
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
