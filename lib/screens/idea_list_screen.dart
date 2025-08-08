import 'package:clipboard/clipboard.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import '../models/idea_model.dart';

class IdeaListScreen extends StatefulWidget {
  const IdeaListScreen({super.key});

  @override
  State<IdeaListScreen> createState() => _IdeaListScreenState();
}

class _IdeaListScreenState extends State<IdeaListScreen>
    with SingleTickerProviderStateMixin {
  String sortBy = 'votes';

  late final AnimationController _bgAnimCtrl;
  late final Animation<double> _bgAnim;

  @override
  void initState() {
    super.initState();
    _bgAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);

    _bgAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _bgAnimCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _bgAnimCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = Provider.of<IdeasModel>(context);
    final ideas =
    sortBy == 'votes' ? model.sortedByVotes() : model.sortedByRating();

    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: AnimatedBuilder(
        animation: _bgAnim,
        builder: (context, _) {
          final t = _bgAnim.value;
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
            child: SafeArea(
              child: Column(
                children: [
                  _buildHeader(scheme),
                  Expanded(
                    child: ideas.isEmpty
                        ? _buildEmptyState(context)
                        : ListView.builder(
                      padding: const EdgeInsets.all(14),
                      itemCount: ideas.length,
                      itemBuilder: (context, i) {
                        final idea = ideas[i];
                        return _buildDismissibleCard(
                            context, idea, model, scheme);
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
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
      child: Row(
        children: [
          const Text(
            "💡 Startup Ideas",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          PopupMenuButton<String>(
            color: scheme.surface,
            icon: const Icon(Icons.sort, color: Colors.white),
            onSelected: (v) => setState(() => sortBy = v),
            itemBuilder: (_) => [
              const PopupMenuItem(
                  value: 'votes', child: Text("Sort by Votes")),
              const PopupMenuItem(
                  value: 'rating', child: Text("Sort by Rating")),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Text(
        "🚀 No ideas yet.\nSubmit your first one!",
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }

  Widget _buildDismissibleCard(BuildContext context, Idea idea,
      IdeasModel model, ColorScheme scheme) {
    return Dismissible(
      key: ValueKey(idea.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        model.deleteIdea(idea.id);
        _showCoolSnackbar(context, " Idea deleted", bgColor: Colors.redAccent, icon: Icons.delete);

      },
      background: Container(
        decoration: BoxDecoration(
          color: scheme.error,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.only(right: 24),
        alignment: Alignment.centerRight,
        child: Icon(Icons.delete, color: scheme.onError, size: 28),
      ),
      child: _buildIdeaCard(context, idea, model, scheme),
    );
  }

  Widget _buildIdeaCard(BuildContext context, Idea idea, IdeasModel model,
      ColorScheme scheme) {
    return GestureDetector(
      onTap: () => _showDetails(context, idea),
      onLongPress: () {
        FlutterClipboard.copy(
            "${idea.name} - ${idea.tagline}\n${idea.description}")
            .then((_) {
        });
      },

      child: Card(
        elevation: 8,
        margin: const EdgeInsets.only(bottom: 14),
        shadowColor: scheme.primary.withOpacity(0.15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ListTile(
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  idea.tagline,
                  style: TextStyle(
                    fontSize: 14,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _statChip(Icons.star, "${idea.rating}", Colors.amber),
                    const SizedBox(width: 10),
                    _statChip(Icons.thumb_up, "${idea.votes}", scheme.primary),
                  ],
                ),
              ],
            ),
          ),
          trailing: IconButton(
            icon: Icon(
              Icons.thumb_up_alt_rounded,
              color: model.hasVoted(idea.id)
                  ? Colors.green  // green when voted
                  : scheme.onSurfaceVariant,
            ),
            onPressed: () {
              if (model.hasVoted(idea.id)) {
                // User has voted — unvote now
                model.unvote(idea.id);
                _showCoolSnackbar(context, "You removed your vote for ${idea.name}", bgColor: Colors.orange, icon: Icons.thumb_down);

              } else {
                // User hasn't voted — upvote now
                model.upvote(idea.id);
                _showCoolSnackbar(context, " You voted for ${idea.name}", bgColor: Colors.green, icon: Icons.thumb_up);

              }
            },
          ),

        ),
      ),
    );
  }

  Widget _statChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: color, fontSize: 13)),
        ],
      ),
    );
  }

  void _showDetails(BuildContext ctx, Idea idea) {
    final scheme = Theme.of(ctx).colorScheme;
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        backgroundColor: scheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          idea.name,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: scheme.onSurface,
          ),
        ),
        content: SingleChildScrollView(
          child: Text(
            idea.description,
            style: TextStyle(
              fontSize: 15,
              height: 1.4,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("Close", style: TextStyle(color: scheme.primary)),
          )
        ],
      ),
    );
  }
  void _showCoolSnackbar(BuildContext context, String message, {Color? bgColor, IconData? icon}) {
    final snackBar = SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: bgColor ?? Theme.of(context).colorScheme.primary,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      duration: const Duration(seconds: 2),
      content: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: Colors.white),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }

}
