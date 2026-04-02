// lib/presentation/widgets/attempt_card.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kitchen_whirl/data/models/attempt.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class AttemptCard extends StatelessWidget {
  final Attempt attempt;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const AttemptCard({
    super.key,
    required this.attempt,
    required this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with date and rating
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    DateFormat('MMM dd, yyyy').format(attempt.date),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  RatingBarIndicator(
                    rating: attempt.rating,
                    itemBuilder: (context, index) => const Icon(
                      Icons.star,
                      color: Colors.amber,
                    ),
                    itemCount: 5,
                    itemSize: 20,
                    direction: Axis.horizontal,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Notes
              if (attempt.notes.isNotEmpty)
                Text(
                  attempt.notes,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              
              // Image thumbnail
              if (attempt.outcomeImagePath != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(attempt.outcomeImagePath!),
                      height: 100,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              
              // Modifications
              if (attempt.modifications.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Modifications:',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: attempt.modifications
                            .take(3)
                            .map((mod) => Chip(
                                  label: Text(
                                    mod,
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                  backgroundColor: Colors.grey[100],
                                  visualDensity: VisualDensity.compact,
                                ))
                            .toList(),
                      ),
                      if (attempt.modifications.length > 3)
                        Text(
                          '+${attempt.modifications.length - 3} more',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}