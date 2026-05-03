import 'package:flutter/material.dart';

/// Consistent barrier for app dialogs (slightly softer than default).
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool useRootNavigator = false,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: Colors.black.withOpacity(0.45),
    useRootNavigator: useRootNavigator,
    builder: builder,
  );
}

/// Theme-aligned [AlertDialog] with tuned padding, shape, and optional scroll.
///
/// Pass the same [title], [content], and [actions] you would use on a raw
/// [AlertDialog]. Set [scrollable] when [content] is a long column without its
/// own [SingleChildScrollView].
class AppAlertDialog extends StatelessWidget {
  const AppAlertDialog({
    super.key,
    this.icon,
    this.iconColor,
    this.title,
    this.content,
    this.actions,
    this.scrollable = false,
  });

  final Widget? icon;
  final Color? iconColor;
  final Widget? title;
  final Widget? content;
  final List<Widget>? actions;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    Widget? displayContent = content;
    if (content != null && scrollable) {
      final maxH = MediaQuery.sizeOf(context).height * 0.58;
      displayContent = ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxH),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: content!,
        ),
      );
    }

    if (displayContent != null) {
      displayContent = ListTileTheme(
        data: ListTileThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          iconColor: scheme.primary,
        ),
        child: displayContent,
      );
    }

    return AlertDialog(
      icon: icon,
      iconColor: iconColor,
      backgroundColor: scheme.surfaceContainerHighest,
      elevation: 3,
      shadowColor: scheme.shadow.withOpacity(0.18),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      titlePadding: EdgeInsets.fromLTRB(24, icon != null ? 8 : 20, 24, 12),
      contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
      actionsPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      actionsAlignment: MainAxisAlignment.end,
      actionsOverflowButtonSpacing: 10,
      title: title == null
          ? null
          : DefaultTextStyle(
              style: theme.textTheme.titleLarge!.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.35,
                color: scheme.onSurface,
              ),
              child: title!,
            ),
      content: displayContent,
      actions: actions,
    );
  }
}

/// Non-dismissible loading surface (e.g. while fetching places).
class AppLoadingDialog extends StatelessWidget {
  const AppLoadingDialog({
    super.key,
    this.message = 'Please wait…',
    this.child,
  });

  final String message;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final body = child ??
        SizedBox(
          width: 36,
          height: 36,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: scheme.primary,
          ),
        );

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: scheme.outline.withOpacity(0.12)),
          boxShadow: [
            BoxShadow(
              color: scheme.shadow.withOpacity(0.12),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            body,
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
