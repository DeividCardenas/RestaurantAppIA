// lib/core/widgets/dialogs.dart
import 'package:flutter/material.dart';
import 'package:restaurant_app/core/widgets/buttons.dart';

class CustomDialogs {
  static void showSuccessDialog({
    required BuildContext context,
    required String title,
    required String message,
    VoidCallback? onPressed,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.check_circle, color: colorScheme.primary),
              const SizedBox(width: 8),
              Text(title),
            ],
          ),
          content: Text(message),
          actions: [
            TextButtonWidget(
              onPressed: onPressed ?? () => Navigator.of(context).pop(),
              text: 'Aceptar',
            ),
          ],
        );
      },
    );
  }

  static void showErrorDialog({
    required BuildContext context,
    required String title,
    required String message,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.error_outline, color: colorScheme.error),
              const SizedBox(width: 8),
              Text(title),
            ],
          ),
          content: Text(message),
          actions: [
            TextButtonWidget(
              onPressed: () => Navigator.of(context).pop(),
              text: 'Aceptar',
            ),
          ],
        );
      },
    );
  }

  static void showConfirmationDialog({
    required BuildContext context,
    required String title,
    required String message,
    required VoidCallback onConfirm,
    String confirmText = 'Confirmar',
    String cancelText = 'Cancelar',
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButtonWidget(
              onPressed: () => Navigator.of(context).pop(),
              text: cancelText,
            ),
            SizedBox(
              width: 120,
              child: PrimaryButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  onConfirm();
                },
                text: confirmText,
              ),
            ),
          ],
        );
      },
    );
  }
}
