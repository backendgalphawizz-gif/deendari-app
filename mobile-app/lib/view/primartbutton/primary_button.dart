import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/dark_theme.dart';

class PrimaryBtn extends StatelessWidget {
  final String title;
  final double borderRadius;
  final VoidCallback onPressed;
  final bool isLoading;

  const PrimaryBtn({
    super.key,
    required this.title,
    required this.onPressed,
    this.borderRadius = 16,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isLoading ? null : onPressed,
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        height: 52,
        width: MediaQuery.of(context).size.width * 0.9,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFF1A5D2B),
              Color(0xFF1A5D2B),
            ],
          ),
          borderRadius: BorderRadius.all(Radius.circular(borderRadius)),
        ),
        alignment: Alignment.center,
        child: isLoading
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                title.tr,
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
              ),
      ),
    );
  }
}
