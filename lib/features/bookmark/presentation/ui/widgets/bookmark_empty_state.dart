import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';

/// An empty bookmark collection, drawn by [StateMessage.empty].
class BookmarkEmptyState extends StatelessWidget {
  const BookmarkEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return StateMessage.empty(title: "لا توجد علامات مرجعية في هذه المجموعة");
  }
}
