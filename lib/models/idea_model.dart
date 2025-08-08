import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class Idea {
  String id;
  String name;
  String tagline;
  String description;
  int rating;
  int votes;

  Idea({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.rating,
    required this.votes,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'tagline': tagline,
    'description': description,
    'rating': rating,
    'votes': votes,
  };

  static Idea fromJson(Map<String, dynamic> j) => Idea(
    id: j['id'],
    name: j['name'],
    tagline: j['tagline'],
    description: j['description'],
    rating: (j['rating'] as num).toInt(),
    votes: (j['votes'] as num).toInt(),
  );
}

class IdeasModel extends ChangeNotifier {
  static const _ideasKey = 'ideas_list_v1';
  static const _votedKey = 'voted_set_v1';
  List<Idea> ideas = [];
  Set<String> votedIds = {};
  bool isDark = false;

  Future<void> loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_ideasKey);
    final votedRaw = prefs.getStringList(_votedKey) ?? [];
    votedIds = votedRaw.toSet();
    if (raw != null) {
      final List parsed = jsonDecode(raw);
      ideas = parsed.map((e) => Idea.fromJson(e)).toList();
      notifyListeners();
    }
  }

  Future<void> saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _ideasKey, jsonEncode(ideas.map((e) => e.toJson()).toList()));
    await prefs.setStringList(_votedKey, votedIds.toList());
  }

  void addIdea(String name, String tagline, String description) {
    final rng = Random();
    final idGen = const Uuid();
    final idea = Idea(
      id: idGen.v4(),
      name: name,
      tagline: tagline,
      description: description,
      rating: rng.nextInt(101),
      votes: 0,
    );
    ideas.insert(0, idea);
    saveToPrefs();
    notifyListeners();
  }

  bool hasVoted(String id) => votedIds.contains(id);

  void upvote(String id) {
    if (votedIds.contains(id)) return;
    final idx = ideas.indexWhere((it) => it.id == id);
    if (idx < 0) return;
    ideas[idx].votes++;
    votedIds.add(id);
    saveToPrefs();
    notifyListeners();
  }

  void deleteIdea(String id) {
    ideas.removeWhere((it) => it.id == id);
    votedIds.remove(id);
    saveToPrefs();
    notifyListeners();
  }

  List<Idea> sortedByRating() {
    final copy = List<Idea>.from(ideas);
    copy.sort((a, b) => b.rating.compareTo(a.rating));
    return copy;
  }

  List<Idea> sortedByVotes() {
    final copy = List<Idea>.from(ideas);
    copy.sort((a, b) => b.votes.compareTo(a.votes));
    return copy;
  }

  List<Idea> topFive() {
    final copy = List<Idea>.from(ideas);
    copy.sort((a, b) => b.votes.compareTo(a.votes));
    return copy.take(5).toList();
  }

  void toggleTheme() {
    isDark = !isDark;
    notifyListeners();
  }
  void unvote(String ideaId) {
    final idx = ideas.indexWhere((i) => i.id == ideaId);
    if (idx < 0) return;

    if (ideas[idx].votes > 0) {
      ideas[idx].votes--;
    }
    votedIds.remove(ideaId);
    saveToPrefs();
    notifyListeners();
  }

}
