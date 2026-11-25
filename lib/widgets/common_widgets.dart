part of '../main.dart';

// ─────────────────────────────────────────────────────────────────────────────
// REUSABLE UI COMPONENTS (Stitch MindCheck Design)
// ─────────────────────────────────────────────────────────────────────────────

class ResponsiveMetrics {
  static double scale(BuildContext context) =>
      (MediaQuery.sizeOf(context).width / 412).clamp(0.9, 1.08).toDouble();

  static double dimension(BuildContext context, double value) =>
      value.isFinite ? value * scale(context) : value;
}

class PageScroll extends StatelessWidget {
  const PageScroll({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 72),
  });

  final List<Widget> children;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.viewPaddingOf(context).bottom;
    final scale = ResponsiveMetrics.scale(context);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            padding.left * scale,
            padding.top * scale,
            padding.right * scale,
            padding.bottom * scale + safeBottom,
          ),
          physics: const BouncingScrollPhysics(),
          children: children,
        ),
      ),
    );
  }
}

class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = 20,
    this.radius = r2Xl,
    this.color = C.surfaceContainerLowest,
    this.borderColor,
    this.shadow,
    this.onTap,
  });

  final Widget child;
  final double padding;
  final double radius;
  final Color color;
  final Color? borderColor;
  final List<BoxShadow>? shadow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scaledPadding = padding * ResponsiveMetrics.scale(context);
    final decoration = BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor ?? C.outlineVariant),
      boxShadow: shadow ?? cardShadow,
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: Container(
            padding: EdgeInsets.all(scaledPadding),
            decoration: decoration,
            child: child,
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(scaledPadding),
      decoration: decoration,
      child: child,
    );
  }
}

class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.color = C.primary,
    this.fg = C.onPrimary,
    this.height = 52,
    this.busy = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color color;
  final Color fg;
  final double height;
  final bool busy;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final minimumHeight = ResponsiveMetrics.dimension(context, height);
    final scale = ResponsiveMetrics.scale(context);

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minimumHeight),
      child: SizedBox(
        width: expand ? double.infinity : null,
        child: ElevatedButton(
          onPressed: busy ? null : onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: fg,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(rFull),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: 20 * scale,
              vertical: 10 * scale,
            ),
          ),
          child: busy
              ? SizedBox(
                  width: 20 * scale,
                  height: 20 * scale,
                  child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                )
              : Row(
                  mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        style: T
                            .labelLg(fg)
                            .copyWith(fontWeight: FontWeight.w700),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    if (icon != null) ...[
                      SizedBox(width: 8 * scale),
                      Icon(icon, size: 18 * scale, color: fg),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class OutlinedPillButton extends StatelessWidget {
  const OutlinedPillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.height = 48,
    this.expand = false,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final double height;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final minimumHeight = ResponsiveMetrics.dimension(context, height);
    final scale = ResponsiveMetrics.scale(context);

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minimumHeight),
      child: SizedBox(
        width: expand ? double.infinity : null,
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            backgroundColor: C.surfaceContainerLowest,
            foregroundColor: C.onSurface,
            side: const BorderSide(color: C.outlineVariant),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(rFull),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: 18 * scale,
              vertical: 10 * scale,
            ),
          ),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18 * scale, color: C.primary),
                SizedBox(width: 6 * scale),
              ],
              Flexible(
                child: Text(
                  label,
                  style: T.labelMd(C.onSurface),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BadgePill extends StatelessWidget {
  const BadgePill({
    super.key,
    required this.text,
    this.icon,
    this.dotColor,
    this.bg = C.surfaceContainerLow,
    this.fg = C.primary,
    this.borderColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
  });

  final String text;
  final IconData? icon;
  final Color? dotColor;
  final Color bg;
  final Color fg;
  final Color? borderColor;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final scale = ResponsiveMetrics.scale(context);
    return Container(
      padding: EdgeInsets.fromLTRB(
        padding.left * scale,
        padding.top * scale,
        padding.right * scale,
        padding.bottom * scale,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(rFull),
        border: Border.all(color: borderColor ?? bg),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dotColor != null) ...[
            Container(
              width: 6 * scale,
              height: 6 * scale,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: 6 * scale),
          ] else if (icon != null) ...[
            Icon(icon, size: 14 * scale, color: fg),
            SizedBox(width: 4 * scale),
          ],
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.72,
            ),
            child: Text(
              text,
              style: T.labelSm(fg),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class SafeImage extends StatelessWidget {
  const SafeImage({
    super.key,
    required this.url,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
    this.fallbackIcon = Icons.spa,
  });

  final String url;
  final double? height;
  final double? width;
  final BoxFit fit;
  final BorderRadius borderRadius;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final scale = ResponsiveMetrics.scale(context);
    final imageHeight = height == null
        ? null
        : ResponsiveMetrics.dimension(context, height!);
    final imageWidth = width == null
        ? null
        : ResponsiveMetrics.dimension(context, width!);
    return ClipRRect(
      borderRadius: borderRadius,
      child: Image.network(
        url,
        height: imageHeight,
        width: imageWidth,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => Container(
          height: imageHeight,
          width: imageWidth,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFE2F2E8), Color(0xFFCDEBD9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: Icon(fallbackIcon, color: C.primary, size: 28 * scale),
          ),
        ),
      ),
    );
  }
}

class UserInitialAvatar extends StatelessWidget {
  const UserInitialAvatar({
    super.key,
    required this.name,
    this.size = 36,
    this.fontSize,
    this.bg,
    this.fg,
  });

  final String name;
  final double size;
  final double? fontSize;
  final Color? bg;
  final Color? fg;

  String get _initial {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'U';
    return trimmed.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final scale = ResponsiveMetrics.scale(context);
    final effectiveBg = bg ?? C.primary;
    final effectiveFg = fg ?? C.white;
    final effectiveSize = size * scale;
    final effectiveFontSize = (fontSize ?? (size * 0.42)) * scale;

    return Container(
      width: effectiveSize,
      height: effectiveSize,
      decoration: BoxDecoration(
        color: effectiveBg,
        shape: BoxShape.circle,
        border: Border.all(color: C.primary.withAlpha(50), width: 1.5),
        boxShadow: size > 40 ? cardShadow : null,
      ),
      alignment: Alignment.center,
      child: Text(
        _initial,
        style: T
            .h3(effectiveFg)
            .copyWith(
              fontSize: effectiveFontSize,
              fontWeight: FontWeight.w700,
              height: 1.0,
            ),
      ),
    );
  }
}

class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.userName,
    this.onNotificationTap,
    this.onProfileTap,
    this.showBack = false,
    this.onBack,
    this.hasUnreadNotifications = true,
  });

  final String title;
  final String? subtitle;
  final String? userName;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;
  final bool showBack;
  final VoidCallback? onBack;
  final bool hasUnreadNotifications;

  @override
  Widget build(BuildContext context) {
    final scale = ResponsiveMetrics.scale(context);
    return Container(
      decoration: BoxDecoration(
        color: C.surfaceBright.withAlpha(240),
        border: const Border(bottom: BorderSide(color: C.outlineVariant)),
      ),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Container(
              constraints: BoxConstraints(minHeight: 60 * scale),
              padding: EdgeInsets.symmetric(horizontal: 16 * scale),
              child: Row(
                children: [
                  if (showBack)
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: C.onSurface),
                      onPressed: onBack ?? () => Navigator.maybePop(context),
                      tooltip: 'Back',
                    )
                  else
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: C.primary.withAlpha(20),
                        borderRadius: BorderRadius.circular(rMd),
                      ),
                      child: const Icon(Icons.spa, color: C.primary, size: 20),
                    ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: T
                              .h3(C.onSurface)
                              .copyWith(fontWeight: FontWeight.w700),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: T
                                .labelSm(C.primary)
                                .copyWith(fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  if (onNotificationTap != null)
                    Stack(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.notifications_outlined,
                            color: C.onSurfaceVariant,
                          ),
                          onPressed: onNotificationTap,
                          tooltip: 'Reminders & Notifications',
                        ),
                        if (hasUnreadNotifications)
                          Positioned(
                            top: 10,
                            right: 12,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: C.error,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  if (onProfileTap != null) ...[
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: onProfileTap,
                      child: UserInitialAvatar(name: userName ?? '', size: 36),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
