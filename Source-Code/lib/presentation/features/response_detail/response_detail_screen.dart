import 'package:flutter/material.dart';

import 'widgets/answer_summary_tile.dart';

class ResponseDetailScreen extends StatelessWidget {
  const ResponseDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Response detail')),
      body: const ListView(
        padding: EdgeInsets.all(16),
        children: <Widget>[AnswerSummaryTile(question: 'Question 1', answer: 'Answer 1')],
      ),
    );
  }
}
