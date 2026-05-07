import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

class PerformanceHeader extends StatelessWidget {
  const PerformanceHeader({
    super.key,
    required this.title,
    this.leading,
    this.trailing,
  });

  final String title;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.fromLTRB(20, top + 8, 12, 12),
          decoration: BoxDecoration(
            color: kPerfHeaderBar,
            border: Border(
              bottom: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
            ),
          ),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                    color: const Color(0xFFA3E635),
                  ),
                ),
              ),
              trailing ?? const SizedBox.shrink(),
            ],
          ),
        ),
      ),
    );
  }
}

class PerformanceAvatar extends StatelessWidget {
  const PerformanceAvatar({
    super.key,
    this.size = 32,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: kPerfPrimary.withValues(alpha: 0.3)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.network(
        kPerfAvatarUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          color: kPerfSurfaceContainerHigh,
          alignment: Alignment.center,
          child: Icon(Icons.person, color: kPerfOnSurfaceVariant, size: size * 0.55),
        ),
      ),
    );
  }
}

