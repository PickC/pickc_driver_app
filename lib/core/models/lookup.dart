class Lookup {
  final int lookupID;
  final String lookupCode;
  final String lookupDescription;
  final String lookupCategory;
  final String? image;

  const Lookup({
    required this.lookupID,
    required this.lookupCode,
    required this.lookupDescription,
    required this.lookupCategory,
    this.image,
  });

  factory Lookup.fromJson(Map<String, dynamic> json) => Lookup(
        lookupID: json['lookupID'] as int,
        lookupCode: json['lookupCode'] as String,
        lookupDescription: json['lookupDescription'] as String,
        lookupCategory: json['lookupCategory'] as String,
        image: json['image'] as String?,
      );
}
