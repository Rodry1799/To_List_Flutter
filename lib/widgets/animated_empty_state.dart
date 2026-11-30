import 'package:flutter/material.dart';
import 'package:to_list/utils/app_colors.dart';

class AnimatedEmptyState extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color? iconColor;
  final String? buttonText;
  final VoidCallback? onButtonPressed;
  final Widget? customWidget;

  const AnimatedEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.iconColor,
    this.buttonText,
    this.onButtonPressed,
    this.customWidget,
  });

  @override
  State<AnimatedEmptyState> createState() => _AnimatedEmptyStateState();
}

class _AnimatedEmptyStateState extends State<AnimatedEmptyState>
    with TickerProviderStateMixin {
  late AnimationController _bounceController;
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  bool _isDisposed = false;

  late Animation<double> _bounceAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    // إعداد الأنيميشن
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    // أنيميشن الارتداد للأيقونة
    _bounceAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
    );

    // أنيميشن الظهور التدريجي
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    // أنيميشن التكبير
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeOutBack),
    );

    // أنيميشن الانزلاق
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _fadeController, curve: Curves.easeOutCubic),
        );

    // بدء الأنيميشن
    _startAnimations();
  }

  void _startAnimations() async {
    try {
      if (!mounted || _isDisposed) return;

      await Future.delayed(const Duration(milliseconds: 200));
      if (!mounted || _isDisposed) return;

      _fadeController.forward();
      _scaleController.forward();

      await Future.delayed(const Duration(milliseconds: 400));
      if (!mounted || _isDisposed) return;

      _bounceController.forward();

      // تكرار أنيميشن الارتداد
      _bounceController.addStatusListener(_handleBounceStatus);
    } catch (e) {
      // تجاهل الأخطاء إذا تم التخلص من الـ widget
      if (mounted && !_isDisposed) {
        debugPrint('خطأ في الأنيميشن: $e');
      }
    }
  }

  void _handleBounceStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_isDisposed) {
      Future.delayed(const Duration(seconds: 4), () {
        if (mounted && !_isDisposed) {
          try {
            _bounceController.reset();
            _bounceController.forward();
          } catch (e) {
            // تجاهل الأخطاء إذا تم التخلص من الـ controller
            debugPrint('خطأ في إعادة تشغيل الأنيميشن: $e');
          }
        }
      });
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _bounceController.removeStatusListener(_handleBounceStatus);
    _bounceController.dispose();
    _fadeController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 40.0,
                vertical: 20.0,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // الأيقونة المتحركة (Illustrative style)
                  AnimatedBuilder(
                    animation: _bounceAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: 1.0 + (_bounceAnimation.value * 0.05),
                        child: Container(
                          width: 160,
                          height: 160,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                (widget.iconColor ?? AppColors.primary)
                                    .withValues(alpha: 0.15),
                                (widget.iconColor ?? AppColors.primary)
                                    .withValues(alpha: 0.05),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Background decorative circles
                              Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  color: (widget.iconColor ?? AppColors.primary)
                                      .withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Icon(
                                widget.icon,
                                size: 70,
                                color: widget.iconColor ?? AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 32),

                  // العنوان
                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 12),

                  // النص الفرعي
                  Text(
                    widget.subtitle,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                      height: 1.6,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 40),

                  // الويدجت المخصص أو الزر
                  if (widget.customWidget != null)
                    widget.customWidget!
                  else if (widget.buttonText != null &&
                      widget.onButtonPressed != null)
                    _buildAnimatedButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedButton() {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: ElevatedButton.icon(
            onPressed: widget.onButtonPressed,
            icon: Icon(Icons.add, color: Colors.white),
            label: Text(
              widget.buttonText!,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.iconColor ?? Colors.blue,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
              elevation: 8,
              shadowColor: (widget.iconColor ?? Colors.blue).withValues(
                alpha: 0.3,
              ),
            ),
          ),
        );
      },
    );
  }
}
