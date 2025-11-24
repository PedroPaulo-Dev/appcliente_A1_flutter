import 'dart:convert';
import 'dart:io';
import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:json_annotation/json_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Gera o arquivo auth_service.g.dart. Execute: flutter pub run build_runner build
part 'auth_service.g.dart';

/// Exceção customizada para erros de API, facilitando o tratamento na UI.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Converte o ID da API (que pode ser int) para String de forma segura.
String _idToString(dynamic id) => id.toString();

@JsonSerializable(createToJson: false) // Não geramos toJson, apenas fromJson.
class UserModel {
  @JsonKey(fromJson: _idToString)
  final String id;
  final String nome;
  final String email;
  final String tipo;
  final String? telefone;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final String? token;

  UserModel({
    required this.id,
    required this.nome,
    required this.email,
    required this.tipo,
    this.telefone,
    this.token,
  });

  /// Factory inteligente para desserializar a resposta da API.
  /// Lida tanto com a resposta de login (aninhada) quanto a de perfil (raiz).
  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Se a resposta contém a chave 'usuario' (caso do login), use o objeto aninhado.
    // Caso contrário, use o próprio JSON (caso do fetchProfile).
    final userJson = (json.containsKey('usuario')
        ? json['usuario']
        : json) as Map<String, dynamic>;

    // Usa o factory gerado pelo json_serializable para mapear os campos.
    final user = _$UserModelFromJson(userJson);

    // Retorna uma nova instância de UserModel, adicionando o token que está na raiz do JSON.
    return UserModel(
      id: user.id,
      nome: user.nome,
      email: user.email,
      tipo: user.tipo,
      telefone: user.telefone,
      token: json['token'] as String?, // Extrai o token do nível raiz
    );
  }
}

class AuthService {
  static const String _baseUrl = 'https://api.entregas.sl20.com.br/api';

  String? _cachedToken;

  /// Carrega o token do SharedPreferences para a memória.
  /// Deve ser chamado na inicialização do app.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _cachedToken = prefs.getString('authToken');
  }

  Future<UserModel> login(String email, String password) async {
    final Uri url = Uri.parse('$_baseUrl/auth/login');

    try {
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'senha': password}),
          )
          .timeout(const Duration(seconds: 15));

      // Tratamento de erro específico para o contexto de login
      if (response.statusCode == 400 || response.statusCode == 401) {
        throw ApiException("Credenciais Inválidas. Verifique seu e-mail e senha.",
            statusCode: response.statusCode);
      }

      final responseBody = _handleResponse(response);
      final UserModel user = UserModel.fromJson(responseBody);

      if (user.token != null) {
        await _saveToken(user.token!);
        _cachedToken = user.token;
      }

      return user;
    } on SocketException {
      throw ApiException('Falha de conexão. Verifique sua internet.');
    } on TimeoutException {
      throw ApiException('O servidor demorou para responder. Tente novamente.');
    } on FormatException catch (e) {
      throw ApiException('Erro ao processar a resposta do servidor: ${e.message}');
    } catch (e) {
      rethrow;
    }
  }

  Future<UserModel> register(Map<String, dynamic> userData) async {
    final Uri url = Uri.parse('$_baseUrl/auth/registrar');

    try {
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(userData),
          )
          .timeout(const Duration(seconds: 15));

      // Tratamento de erro para registro
      if (response.statusCode == 400) {
        final responseBody = jsonDecode(response.body);
        // Tenta extrair uma mensagem de erro mais específica da API
        final message = responseBody['message'] ?? "Dados inválidos. Verifique os campos.";
        throw ApiException(message, statusCode: response.statusCode);
      }

      final responseBody = _handleResponse(response);
      // A resposta do registro pode não vir com o token, apenas os dados do usuário criado.
      return UserModel.fromJson(responseBody);
    } on SocketException {
      throw ApiException('Falha de conexão. Verifique sua internet.');
    } on TimeoutException {
      throw ApiException('O servidor demorou para responder. Tente novamente.');
    } on FormatException catch (e) {
      throw ApiException('Erro ao processar a resposta do servidor: ${e.message}');
    } catch (e) {
      rethrow;
    }
  }

  Future<UserModel> fetchProfile() async {
    final Uri url = Uri.parse('$_baseUrl/auth/perfil');
    final String? token = _cachedToken;

    if (token == null) {
      throw ApiException('Usuário não autenticado. Faça login novamente.');
    }

    try {
      final response = await http
          .get(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 15));

      // Tratamento de erro específico para o contexto de perfil
      if (response.statusCode == 401 || response.statusCode == 403) {
        throw ApiException("Sessão expirada ou inválida. Faça login novamente.",
            statusCode: response.statusCode);
      }

      final responseBody = _handleResponse(response);
      return UserModel.fromJson(responseBody);
    } on SocketException {
      throw ApiException('Falha de conexão. Verifique sua internet.');
    } on TimeoutException {
      throw ApiException('O servidor demorou para responder. Tente novamente.');
    } on FormatException catch (e) {
      throw ApiException('Erro ao processar a resposta do servidor: ${e.message}');
    } catch (e) {
      rethrow;
    }
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('authToken', token);
  }

  /// Função auxiliar genérica para tratar respostas HTTP.
  dynamic _handleResponse(http.Response response) {
    switch (response.statusCode) {
      case 200:
        return jsonDecode(response.body);
      case 404:
        throw ApiException('Endpoint não encontrado no servidor (404).',
            statusCode: response.statusCode);
      default:
        // Captura todos os outros erros (500, 502, etc.)
        throw ApiException(
            'Erro no servidor (código: ${response.statusCode}). Tente novamente mais tarde.',
            statusCode: response.statusCode);
    }
  }
}