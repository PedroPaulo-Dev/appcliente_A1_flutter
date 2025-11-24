# App Cliente - Acesso e Autenticação

## 1. Visão Geral do Projeto

Este é um aplicativo Flutter desenvolvido como parte de um projeto acadêmico. O objetivo principal é demonstrar um fluxo completo de autenticação de usuário (registro e login) consumindo uma API REST real. Após a autenticação, o aplicativo busca e exibe as informações do perfil do usuário, utilizando um token JWT (JSON Web Token) para proteger a rota.

## 2. Funcionalidades Implementadas

*   **Registro de Usuário:** Permite que um novo usuário se cadastre na plataforma fornecendo nome, e-mail e senha.
*   **Login de Usuário:** Autentica um usuário existente com e-mail e senha. Em caso de sucesso, armazena o token de autenticação localmente.
*   **Visualização de Perfil:** Após o login, busca os dados do perfil do usuário em uma rota protegida da API e os exibe na tela.
*   **Gerenciamento de Token:** Salva o token JWT no `SharedPreferences` após o login e o utiliza no cabeçalho `Authorization` para requisições autenticadas.
*   **Tratamento de Erros:** Exibe mensagens claras para o usuário em caso de falhas de conexão, credenciais inválidas ou outros erros da API.

## 3. Tecnologias e Bibliotecas Utilizadas

*   **Flutter & Dart:** Estrutura para desenvolvimento de aplicativos multiplataforma.
*   **`http`:** Pacote para realizar requisições HTTP (POST, GET) à API.
*   **`shared_preferences`:** Para persistir o token de autenticação de forma local e segura no dispositivo.
*   **`json_serializable` & `build_runner`:** Ferramentas para automatizar a conversão de objetos JSON para objetos Dart (e vice-versa), garantindo segurança de tipos e reduzindo código manual (`boilerplate`).
*   **API REST Externa:** O aplicativo se conecta ao endpoint público `https://api.entregas.sl20.com.br/api`.

## 4. Arquitetura e Estrutura do Código

O código-fonte está organizado para separar responsabilidades, facilitando a manutenção e o entendimento.

*   `lib/screens/auth_service.dart`: O coração da lógica de negócios. Esta classe é responsável por toda a comunicação com a API.
    *   **Métodos:** `login()`, `register()`, `fetchProfile()`.
    *   **Gerenciamento de Token:** Contém a lógica para salvar (`_saveToken`) e carregar o token de autenticação.
    *   **Tratamento de Respostas:** Centraliza o tratamento de respostas HTTP e a decodificação de JSON (`_handleResponse`).
    *   **`ApiException`:** Uma classe de exceção customizada para propagar erros da API de forma clara para a interface do usuário.

*   `lib/screens/user_model.dart`: Define o modelo de dados `UserModel` utilizado na aplicação. A anotação `@JsonSerializable` indica que o código para serialização/desserialização JSON será gerado automaticamente pelo `build_runner`.

*   `api.http`: Um arquivo para testes de API. Pode ser usado com a extensão **REST Client** no Visual Studio Code para testar os endpoints da API diretamente, facilitando a depuração sem a necessidade de emular o aplicativo.

## 5. API de Backend

O aplicativo consome uma API REST real e pública. Os principais endpoints utilizados são:

*   **`POST /api/auth/registrar`**
    *   **Função:** Registra um novo usuário.
    *   **Corpo da Requisição:** `{"nome": "...", "email": "...", "senha": "..."}`.

*   **`POST /api/auth/login`**
    *   **Função:** Autentica um usuário.
    *   **Corpo da Requisição:** `{"email": "...", "senha": "..."}`.
    *   **Resposta de Sucesso:** Retorna os dados do usuário e o `token` de acesso.

*   **`GET /api/auth/perfil`**
    *   **Função:** Retorna os dados do usuário autenticado.
    *   **Autenticação:** Rota protegida. Requer o envio do token no cabeçalho: `Authorization: Bearer {{token}}`.

## 6. Como Configurar e Executar o Projeto

Siga os passos abaixo para executar o aplicativo em seu ambiente de desenvolvimento.

### Pré-requisitos

1.  **Flutter SDK:** Certifique-se de ter o Flutter instalado e configurado corretamente.
2.  **IDE:** Visual Studio Code (recomendado) ou Android Studio.
3.  **Emulador/Dispositivo:** Um emulador Android ou iOS configurado, ou um dispositivo físico.

### Passos para Execução

1.  **Clonar o Repositório:**
    ```bash
    git clone <URL_DO_SEU_REPOSITORIO>
    cd <NOME_DA_PASTA_DO_PROJETO>
    ```

2.  **Instalar Dependências:**
    Execute o comando abaixo no terminal para baixar todas as bibliotecas necessárias listadas no `pubspec.yaml`.
    ```bash
    flutter pub get
    ```

3.  **Gerar Código de Serialização (Passo Crucial):**
    Este projeto usa `json_serializable` para gerar código. Execute o comando a seguir para criar os arquivos `.g.dart` necessários. Sem isso, o projeto não compilará.
    ```bash
    flutter pub run build_runner build --delete-conflicting-outputs
    ```
    *Este comando analisa os arquivos com a anotação `@JsonSerializable` e gera os métodos `fromJson()` e `toJson()` automaticamente.*

4.  **Executar o Aplicativo:**
    Com um emulador em execução ou um dispositivo conectado, inicie o app.
    ```bash
    flutter run
    ```

## 7. Como Usar o Aplicativo

1.  **Tela de Registro:** Ao abrir o app, você pode criar uma nova conta.
2.  **Tela de Login:** Use as credenciais que acabou de criar para fazer o login.
3.  **Tela de Perfil:** Se o login for bem-sucedido, o aplicativo buscará e exibirá os dados do seu perfil, confirmando que a autenticação com token está funcionando.

