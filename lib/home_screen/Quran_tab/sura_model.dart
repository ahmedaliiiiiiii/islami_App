class SuraModel {
  final String suraNameEn;
  final String suraNameAr;
  final int suraNumber;
  final String versesNumber;
  final String? content; // Made optional

  SuraModel({
    required this.suraNameEn,
    required this.suraNameAr,
    required this.suraNumber,
    required this.versesNumber,
    this.content, // No longer required
  });
}
