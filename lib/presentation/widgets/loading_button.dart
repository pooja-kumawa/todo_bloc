import 'package:flutter/material.dart';

/// Yeh button automatically disable hota hai jab isSaving=true
/// Aur spinner dikhata hai — double tap prevent karta hai
class LoadingButton extends StatelessWidget {
  final String label;
  final bool isSaving;
  final VoidCallback? onPressed;

  const LoadingButton({
    super.key,
    required this.label,
    required this.isSaving,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        // isSaving=true hone pe onPressed=null → button disabled
        onPressed: isSaving ? null : onPressed,
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
        ),
        child: isSaving
            ? const SizedBox(
          height: 22,
          width: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: Colors.white,
          ),
        )
            : Text(
          label,
          style: const TextStyle(
              fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}