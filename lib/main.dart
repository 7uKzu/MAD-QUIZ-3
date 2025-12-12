import 'package:flutter/material.dart';

void main() => runApp(const FlashcardApp());

class FlashcardApp extends StatelessWidget {
  const FlashcardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const FlashcardHome(),
    );
  }
}

class FlashcardHome extends StatefulWidget {
  const FlashcardHome({super.key});

  @override
  State<FlashcardHome> createState() => _FlashcardHomeState();
}

class Flashcard {
  final String question;
  final String answer;
  bool showAnswer = false;
  Flashcard(this.question, this.answer);
}

class _FlashcardHomeState extends State<FlashcardHome> {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey();

  List<Flashcard> cards = [
    Flashcard('What is Flutter?', 'A UI toolkit by Google.'),
    Flashcard('What is a Widget?', 'A building block of Flutter UI.'),
    Flashcard('What is setState?', 'A method to rebuild the UI.'),
  ];

  int learnedCount = 0;

  Future<void> refresh() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      cards = [
        Flashcard('New Q1', 'New A1'),
        Flashcard('New Q2', 'New A2'),
        Flashcard('New Q3', 'New A3'),
      ];
      learnedCount = 0;
    });
  }

  void addCard() {
    final newCard = Flashcard('Added Question', 'Added Answer');
    cards.insert(0, newCard);
    _listKey.currentState!.insertItem(0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: addCard,
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              expandedHeight: 120,
              flexibleSpace: FlexibleSpaceBar(
                title: Text('$learnedCount of ${cards.length} learned'),
              ),
            ),
            SliverToBoxAdapter(
              child: AnimatedList(
                key: _listKey,
                initialItemCount: cards.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index, animation) {
                  final card = cards[index];

                  return SizeTransition(
                    sizeFactor: animation,
                    child: Dismissible(
                      key: ValueKey(card.question),
                      onDismissed: (_) {
                        setState(() {
                          learnedCount++;
                          cards.removeAt(index);
                          _listKey.currentState!.removeItem(
                            index,
                            (context, anim) => SizeTransition(
                              sizeFactor: anim,
                              child: Card(
                                child: ListTile(title: Text(card.question)),
                              ),
                            ),
                          );
                        });
                      },
                      background: Container(color: Colors.green),
                      child: Card(
                        child: ListTile(
                          title: Text(card.question),
                          subtitle: card.showAnswer ? Text(card.answer) : null,
                          onTap: () {
                            setState(() {
                              card.showAnswer = !card.showAnswer;
                            });
                          },
                        ),
                      ),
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
}
