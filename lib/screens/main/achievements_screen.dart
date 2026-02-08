import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:aevo_app/providers/achievements_provider.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Achievements')),
      body: SafeArea(
        child: Consumer<AchievementsProvider>(
          builder: (context, provider, _) {
            final items = provider.achievements;
            if (items.isEmpty) {
              return const Center(child: Text('No achievements yet'));
            }
            return GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.95,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final a = items[index];
                final color = a.earned
                    ? Theme.of(context).colorScheme.secondary
                    : Theme.of(context).colorScheme.surfaceContainerHighest;
                final fg = a.earned
                    ? Theme.of(context).colorScheme.onSecondary
                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.6);
                return Card(
                  color: a.earned ? color : null,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(
                              a.earned ? Icons.emoji_events : Icons.lock_outline,
                              size: 48,
                              color: a.earned
                                  ? Colors.white
                                  : Theme.of(context).colorScheme.primary,
                            ),
                            if (a.earned)
                              const Positioned(
                                right: 0,
                                top: 0,
                                child: Icon(Icons.check_circle, color: Colors.white, size: 18),
                              ),
                          ],
                        ).animate(target: a.earned ? 1 : 0).scale(duration: 250.ms, curve: Curves.easeOut),
                        const SizedBox(height: 8),
                        if (!a.earned)
                          const _LockedChip(),
                        const SizedBox(height: 8),
                        Text(
                          a.title,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: a.earned ? Colors.white : null,
                                  ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Flexible(
                          child: Text(
                            a.description,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: a.earned ? Colors.white70 : fg,
                                ),
                            textAlign: TextAlign.center,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _LockedChip extends StatelessWidget {
  const _LockedChip();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.lock_outline, size: 14),
          SizedBox(width: 6),
          Text('Locked', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
