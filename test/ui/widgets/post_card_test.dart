import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meread/models/post.dart';
import 'package:meread/ui/widgets/post_card.dart';

void main() {
  testWidgets('PostCard shows only the title and the time', (tester) async {
    final post = Post(
      title: '标题',
      link: 'https://example.com',
      content: '正文',
      pubDate: DateTime(2027, 1, 1, 8, 30),
      read: false,
      favorite: true,
      fullText: false,
    );
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: PostCard(post: post))),
    );

    final texts = tester.widgetList<Text>(find.byType(Text)).map((t) => t.data);
    expect(texts, ['标题', '2027-01-01 08:30']);
    expect(find.byType(Icon), findsNothing);
  });
}
