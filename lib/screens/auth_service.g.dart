// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_service.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
  id: _idToString(json['id']),
  nome: json['nome'] as String,
  email: json['email'] as String,
  tipo: json['tipo'] as String,
  telefone: json['telefone'] as String?,
);
