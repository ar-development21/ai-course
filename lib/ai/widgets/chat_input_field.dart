import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:notesmedia/utils/constants/colors.dart';
import 'package:notesmedia/utils/helpers/helper_functions.dart';

class ChatInputField extends StatelessWidget {
  final TextEditingController controller;
  final String? selectedImagePath;
  final bool isWaitingForResponse;
  final VoidCallback onSendMessage;
  final VoidCallback onPickImage;
  final VoidCallback onClearImage;

  const ChatInputField({
    super.key,
    required this.controller,
    this.selectedImagePath,
    required this.isWaitingForResponse,
    required this.onSendMessage,
    required this.onPickImage,
    required this.onClearImage,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = THelperFunctions.isDarkMode(context);
    return Container(
      padding: EdgeInsets.fromLTRB(8, 8, 8, 8 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: isDarkMode ? TColors.cardBackground : TColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: TColors.black.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (selectedImagePath != null)
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 8, right: 8),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(selectedImagePath!),
                      height: 50,
                      width: 50,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Image attached',
                      style: GoogleFonts.poppins(
                        fontStyle: FontStyle.italic,
                        fontSize: 12,
                        color: isDarkMode ? TColors.textSecondary.withOpacity(0.7) : TColors.textSubtle.withOpacity(0.7),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.cancel, color: TColors.error, size: 20),
                    onPressed: isWaitingForResponse ? null : onClearImage,
                  ),
                ],
              ),
            ),
          Row(
            children: [
              IconButton(
                icon: Icon(
                  Icons.attach_file,
                  color: isWaitingForResponse ? TColors.grey : TColors.accent,
                  size: 20,
                ),
                onPressed: isWaitingForResponse ? null : onPickImage,
              ),
              Expanded(
                child: TextField(
                  controller: controller,
                  enabled: !isWaitingForResponse,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: isDarkMode ? TColors.textPrimary : TColors.black,
                  ),
                  decoration: InputDecoration(
                    hintText: isWaitingForResponse ? 'Waiting for response...' : 'Type a message...',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 14,
                      color: isDarkMode ? TColors.textSecondary.withOpacity(0.7) : TColors.textSubtle.withOpacity(0.7),
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  ),
                  onSubmitted: isWaitingForResponse ? null : (_) => onSendMessage(),
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.send,
                  color: isWaitingForResponse ? TColors.grey : TColors.accent,
                  size: 20,
                ),
                onPressed: isWaitingForResponse ? null : onSendMessage,
              ),
            ],
          ),
        ],
      ),
    );
  }
}