import 'package:hive/hive.dart';

part 'contact.g.dart';

@HiveType(typeId: 0)
class Contact extends HiveObject {
  @HiveField(0)
  late String name;

  @HiveField(1)
  late String phoneNumber;

  @HiveField(2)
  late String imagePath;

  @HiveField(3)
  late int index;

  Contact({
    required this.name,
    required this.phoneNumber,
    required this.imagePath,
    required this.index,
  });
}
