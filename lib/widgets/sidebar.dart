import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../themes/app_themes.dart';

enum NavigationTab { board, archive, templates, trash }

class Sidebar extends StatelessWidget {
  final AppTheme theme;
  final VoidCallback? onAddNote;
  final Function(String)? onThemeSelected;
  final String currentThemeId;
  final NavigationTab currentTab;
  final Function(NavigationTab)? onTabChanged;

  const Sidebar({
    super.key,
    required this.theme,
    this.onAddNote,
    this.onThemeSelected,
    required this.currentThemeId,
    this.currentTab = NavigationTab.board,
    this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = theme.isDark;
    final bgColor = isDark
        ? const Color(0xFF3E2723).withValues(alpha: 0.9)
        : const Color(0xFFebe7e5).withValues(alpha: 0.9);

    return Container(
      width: 256,
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          right: BorderSide(
            color: theme.secondaryColor.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 80),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '工作区',
                  style: GoogleFonts.epilogue(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: theme.primaryColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '数字便签',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    color: theme.textColor.withValues(alpha: 0.5),
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _buildNavItem(
            icon: Icons.dashboard,
            label: '学习区',
            isSelected: currentTab == NavigationTab.board,
            onTap: () => onTabChanged?.call(NavigationTab.board),
          ),
          _buildNavItem(
            icon: Icons.inventory_2_outlined,
            label: '归档',
            isSelected: currentTab == NavigationTab.archive,
            onTap: () => onTabChanged?.call(NavigationTab.archive),
          ),
          _buildNavItem(
            icon: Icons.auto_awesome_motion,
            label: '模板',
            isSelected: currentTab == NavigationTab.templates,
            onTap: () => onTabChanged?.call(NavigationTab.templates),
          ),
          _buildNavItem(
            icon: Icons.delete_sweep_outlined,
            label: '回收站',
            isSelected: currentTab == NavigationTab.trash,
            onTap: () => onTabChanged?.call(NavigationTab.trash),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '主题',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    color: theme.textColor.withValues(alpha: 0.5),
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AppThemes.allThemes.map((t) {
                    final isSelected = t.name == currentThemeId;
                    return GestureDetector(
                      onTap: () => onThemeSelected?.call(t.name),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: t.backgroundColor,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected
                                ? theme.primaryColor
                                : Colors.transparent,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: t.primaryColor,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onAddNote,
                icon: const Icon(Icons.add, size: 18),
                label: Text(
                  '添加便签',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildNavItem(
            icon: Icons.help_outline,
            label: '帮助',
            onTap: () {},
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    bool isSelected = false,
    VoidCallback? onTap,
  }) {
    final isDark = theme.isDark;
    final selectedBg = isDark
        ? Colors.white.withValues(alpha: 0.1)
        : theme.primaryColor.withValues(alpha: 0.1);
    final selectedColor = theme.primaryColor;
    final normalColor = theme.textColor.withValues(alpha: 0.6);

    return GestureDetector(
      onTap: onTap ?? () {},
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? selectedBg : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? selectedColor : normalColor,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: GoogleFonts.epilogue(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? selectedColor : normalColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
