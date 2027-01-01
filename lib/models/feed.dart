import 'package:isar/isar.dart';
import 'package:meread/models/category.dart';
import 'package:meread/models/post.dart';

part 'feed.g.dart';

@collection
class Feed {
  static const int openInApp = 0;
  static const int openInAppTab = 1;
  static const int openInBrowser = 2;

  Id? id = Isar.autoIncrement;
  String title;
  String url;
  String description;
  final category = IsarLink<Category>();
  bool fullText;
  int openType;
  @Backlink(to: 'feed')
  final posts = IsarLinks<Post>();

  Feed({
    this.id,
    required this.title,
    required this.url,
    required this.description,
    required this.fullText,
    required this.openType,
  });
}
