import 'package:dataclass_generator/dataclass_generator.dart';

part 'user_model.dataclass.dart';

@DataClass(generateCopyWith: true)
class UserModel {
  final String login;
  final String? age;
  final String password;
  static final String teste = 'Teste';

  UserModel({required this.login, required this.password, this.age});
}

// extension UserModelDataClass on UserModel {
//   UserModel copyWith({String? login, String? password, String? age}) {
//     return UserModel(
//       login ?? this.login,
//       password ?? this.password,
//       age ?? this.age,
//     );
//   }
// }
