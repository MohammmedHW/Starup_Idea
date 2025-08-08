import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/idea_model.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = Provider.of<IdeasModel>(context);
    final topIdeas = model.topFive();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(scheme),
            Expanded(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final t = _controller.value;
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(-0.6 + 0.6 * t, -1.0),
                        end: Alignment(1.0 - 0.6 * t, 1.0),
                        colors: [
                          scheme.primary.withOpacity(0.06 + 0.02 * t),
                          scheme.secondary.withOpacity(0.05 + 0.02 * (1 - t)),
                        ],
                      ),
                    ),
                    child: topIdeas.isEmpty
                        ? _buildEmptyState(context)
                        : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      itemCount: topIdeas.length,
                      itemBuilder: (context, i) {
                        final idea = topIdeas[i];
                        final medal = i == 0
                            ? "🥇"
                            : i == 1
                            ? "🥈"
                            : i == 2
                            ? "🥉"
                            : "";

                        return Card(
                          elevation: 8,
                          margin:
                          const EdgeInsets.symmetric(vertical: 8),
                          shadowColor:
                          scheme.primary.withOpacity(0.15),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            leading: CircleAvatar(
                              radius: 22,
                              backgroundColor:
                              scheme.primary.withOpacity(0.15),
                              child: Text(
                                medal.isNotEmpty ? medal : "${i + 1}",
                                style: const TextStyle(fontSize: 20),
                              ),
                            ),
                            title: Text(
                              idea.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                                color: scheme.onSurface,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                "${idea.tagline}\nVotes: ${idea.votes}",
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 1.3,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            isThreeLine: true,
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ColorScheme scheme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primary, scheme.primary.withOpacity(0.75)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
      ),
      child: const Align(
        alignment: Alignment.centerLeft,
        child: Text(
          "🏆 Leaderboard",
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Text(
        "📊 No top ideas yet.\nSubmit your first one!",
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}
