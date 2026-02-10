import 'story.dart';

class StorySection {
  final int id;
  final String title;
  final int position;
  final List<Story> stories;

  StorySection({
    required this.id,
    required this.title,
    required this.position,
    required this.stories,
  });

  factory StorySection.fromMap(Map<String, dynamic> map) {
    return StorySection(
      id: (map['id'] as num).toInt(),
      title: map['title'] as String,
      position: (map['position'] as num?)?.toInt() ?? 0,
      stories: List<Story>.from(
        (map['stories'] as List<dynamic>).map<Story>(
          (x) => Story.fromMap(x as Map<String, dynamic>),
        ),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'position': position,
      'stories': stories.map((x) => x.toMap()).toList(),
    };
  }
}
