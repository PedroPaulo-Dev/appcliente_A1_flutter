import 'package:json_annotation/json_annotation.dart';

// Isso é necessário para que o build_runner saiba que este arquivo precisa
// da geração de código para serialização JSON.
part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  final int? id;
  final String nome;
  final String email;
  final String? tipo;

  // O token não deve ser enviado para o servidor ao registrar,
  // mas será recebido na resposta do login.
  @JsonKey(includeIfNull: false)
  final String? token;

  UserModel({
    this.id,
    required this.nome,
    required this.email,
    this.tipo,
    this.token,
  });

  /// Conecta a classe `UserModel` ao código gerado para conversão de JSON.
  /// `_$UserModelFromJson` é um método gerado que converte um Map (JSON) em uma instância de UserModel.
  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  /// `_$UserModelToJson` é um método gerado que converte uma instância de UserModel em um Map (JSON).
  Map<String, dynamic> toJson() => _$UserModelToJson(this);
}