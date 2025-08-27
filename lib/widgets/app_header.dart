import 'package:flutter/material.dart';

class AppHeader extends StatelessWidget {
  final String? title;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final List<Widget>? actions;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const AppHeader({
    super.key,
    this.title,
    this.showBackButton = true,
    this.onBackPressed,
    this.actions,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor ?? const Color(0xFF2E7D32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Left side - Back Button (if needed)
            if (showBackButton && Navigator.of(context).canPop())
              IconButton(
                onPressed: onBackPressed ?? () => Navigator.of(context).pop(),
                icon: Icon(
                  Icons.arrow_back,
                  color: foregroundColor ?? Colors.white,
                ),
              ),

            // Logo and App Name
            Expanded(
              flex: 2,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // App Logo
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 3,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.asset(
                        'assets/images/Inec.png',
                        width: 32,
                        height: 32,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.how_to_vote,
                            color: backgroundColor ?? const Color(0xFF2E7D32),
                            size: 20,
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // App Name
                  Flexible(
                    child: Text(
                      'Election 2025',
                      style: TextStyle(
                        color: foregroundColor ?? Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            
            // Center - Page Title (if provided)
            if (title != null) ...[
              Expanded(
                flex: 1,
                child: Text(
                  title!,
                  style: TextStyle(
                    color: foregroundColor ?? Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
            
            // Right side - Actions only
            if (actions != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: actions!,
              ),
          ],
        ),
      ),
    );
  }
}

// Simplified version for screens that don't need custom actions
class SimpleAppHeader extends StatelessWidget {
  final String? title;
  final bool showBackButton;

  const SimpleAppHeader({
    super.key,
    this.title,
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return AppHeader(
      title: title,
      showBackButton: showBackButton,
    );
  }
}

// Header for screens with custom background colors
class CustomAppHeader extends StatelessWidget {
  final String? title;
  final Color backgroundColor;
  final Color foregroundColor;
  final List<Widget>? actions;
  final bool showBackButton;

  const CustomAppHeader({
    super.key,
    this.title,
    required this.backgroundColor,
    required this.foregroundColor,
    this.actions,
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return AppHeader(
      title: title,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      actions: actions,
      showBackButton: showBackButton,
    );
  }
}
