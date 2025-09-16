class HadithModel {
  static int _counter = 0;

  final String title;
  final String content;
  final int num;

  HadithModel({required this.title, required this.content})
    : num = ++_counter; // never null
}
