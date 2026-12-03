import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/shared/widgets/book_cover_image.dart';

class BookCoverPicker extends StatelessWidget {
  const BookCoverPicker({
    required this.onPick,
    this.selectedImage,
    this.existingCoverUrl,
    super.key,
  });

  final VoidCallback onPick;
  final XFile? selectedImage;
  final String? existingCoverUrl;

  @override
  Widget build(BuildContext context) {
    final image = selectedImage;
    return Row(
      children: [
        SizedBox(
          width: 84,
          height: 112,
          child: image != null
              ? Image.file(File(image.path), fit: BoxFit.cover)
              : BookCoverImage(imageUrl: existingCoverUrl),
        ),
        const SizedBox(width: AppTheme.spacingMedium),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(image?.name ?? 'Sampul buku (opsional)'),
              const SizedBox(height: AppTheme.spacingSmall),
              OutlinedButton.icon(
                onPressed: onPick,
                icon: const Icon(Icons.image_outlined),
                label: const Text('Pilih sampul'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
