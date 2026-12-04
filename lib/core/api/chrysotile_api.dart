import 'package:chrysotile_app/core/config/app_config.dart';
import 'package:chrysotile_app/core/models/auth_models.dart';
import 'package:chrysotile_app/core/models/post_models.dart';
import 'package:dio/dio.dart';

typedef TokenReader = Future<String?> Function();

class ChrysotileApi {
  ChrysotileApi({
    Dio? dio,
    this._tokenReader,
  }) : _dio = dio ?? Dio(_defaultOptions) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final reader = _tokenReader;
          if (reader != null) {
            final token = await reader();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
      ),
    );
  }

  final Dio _dio;
  final TokenReader? _tokenReader;

  static final BaseOptions _defaultOptions = BaseOptions(
    baseUrl: AppConfig.apiBaseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 20),
    headers: const {
      'Accept': 'application/json',
    },
  );

  Future<HomeFeed> fetchHome() async =>
      HomeFeed.fromJson(await fetchHomeJson());

  /// Raw JSON of `/home`, so it can be saved for offline reading.
  Future<Map<String, dynamic>> fetchHomeJson() async {
    final response = await _dio.get<Map<String, dynamic>>('/home');
    return response.data ?? {};
  }

  Future<PostCard> fetchPost(int id) async {
    final response = await _dio.get<Map<String, dynamic>>('/posts/$id');
    return PostCard.fromJson(response.data ?? {});
  }

  Future<void> trackView(int id) async {
    await _dio.post<void>('/posts/$id/view');
  }

  Future<List<CategoryInfo>> fetchCategories() async {
    final response = await _dio.get<Map<String, dynamic>>('/categories');
    final items = response.data?['items'] as List<dynamic>? ?? [];
    return items
        .map((item) => CategoryInfo.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<PaginatedPosts> fetchFeed({
    String? category,
    int page = 1,
    int perPage = 20,
  }) async =>
      PaginatedPosts.fromJson(
        await fetchFeedJson(category: category, page: page, perPage: perPage),
      );

  Future<Map<String, dynamic>> fetchFeedJson({
    String? category,
    int page = 1,
    int perPage = 20,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/feed',
      queryParameters: {
        if (category != null && category.isNotEmpty) 'category': category,
        'page': page,
        'per_page': perPage,
      },
    );
    return response.data ?? {};
  }

  Future<PaginatedPosts> search({
    required String query,
    int page = 1,
    int perPage = 20,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/search',
      queryParameters: {
        'q': query,
        'page': page,
        'per_page': perPage,
      },
    );
    return PaginatedPosts.fromJson(response.data ?? {});
  }

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      'https://chrysotile.kz/wp-json/jwt-auth/v1/token',
      data: {
        'username': email,
        'password': password,
      },
    );
    final data = response.data ?? {};
    final token = data['token'] as String? ?? '';
    if (token.isEmpty) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Пустой токен авторизации',
      );
    }

    return AuthSession(
      token: token,
      user: AuthUser(
        id: 0,
        email: data['user_email'] as String? ?? email,
        displayName: data['user_display_name'] as String? ?? email,
        nicename: data['user_nicename'] as String? ?? '',
      ),
    );
  }

  /// Sign in with Apple: the server checks the identity token and returns
  /// the same JWT as the email login. Apple gives the name only once.
  Future<AuthSession> loginWithApple({
    required String identityToken,
    required String authorizationCode,
    String firstName = '',
    String lastName = '',
  }) {
    return _socialLogin('/auth/apple', {
      'identity_token': identityToken,
      'authorization_code': authorizationCode,
      'first_name': firstName,
      'last_name': lastName,
    });
  }

  Future<AuthSession> loginWithGoogle({required String idToken}) {
    return _socialLogin('/auth/google', {'id_token': idToken});
  }

  Future<AuthSession> _socialLogin(
    String path,
    Map<String, String> data,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(path, data: data);
    final body = response.data ?? {};
    final token = body['token'] as String? ?? '';
    if (token.isEmpty) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
      );
    }
    return AuthSession(
      token: token,
      user: AuthUser(
        id: 0,
        email: body['user_email'] as String? ?? '',
        displayName: body['user_display_name'] as String? ?? '',
        nicename: body['user_nicename'] as String? ?? '',
      ),
    );
  }

  Future<AuthSession> register({
    required String email,
    required String password,
    required String firstName,
    String lastName = '',
  }) async {
    final name = '$firstName $lastName'.trim();
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/register',
      data: {
        'email': email,
        'password': password,
        // `name` keeps older server versions working.
        'name': name,
        'first_name': firstName,
        'last_name': lastName,
      },
    );
    final data = response.data ?? {};
    final token = data['token'] as String? ?? '';
    final userJson = data['user'] as Map<String, dynamic>?;
    final user = userJson != null
        ? AuthUser.fromJson(userJson)
        : AuthUser(
            id: 0,
            email: data['user_email'] as String? ?? email,
            displayName: data['user_display_name'] as String? ?? name,
            nicename: data['user_nicename'] as String? ?? '',
          );

    if (token.isEmpty) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: data['message'] as String? ?? 'Не удалось получить токен',
      );
    }

    return AuthSession(token: token, user: user);
  }

  Future<AuthUser> fetchMe() async {
    final response = await _dio.get<Map<String, dynamic>>('/auth/me');
    return AuthUser.fromJson(response.data ?? {});
  }

  Future<AuthUser> updateMe({
    required String firstName,
    required String lastName,
    String? avatarPath,
  }) async {
    final formData = FormData.fromMap({
      'first_name': firstName,
      'last_name': lastName,
      if (avatarPath != null && avatarPath.isNotEmpty)
        'avatar': await MultipartFile.fromFile(
          avatarPath,
          filename: avatarPath.split('/').last,
        ),
    });
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/me',
      data: formData,
    );
    return AuthUser.fromJson(response.data ?? {});
  }

  /// [password] is empty for Apple/Google accounts.
  Future<void> deleteAccount({String password = ''}) async {
    await _dio.delete<void>(
      '/auth/me',
      data: {'password': password},
    );
  }

  Future<void> submitContact({
    String? name,
    String? phone,
    String? email,
    required String message,
    required bool consent,
  }) async {
    await _dio.post<void>(
      '/contact',
      data: {
        'name': ?name,
        'phone': ?phone,
        'email': ?email,
        'message': message,
        'consent': consent,
      },
    );
  }

  Future<List<ArticleComment>> fetchComments(int postId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/posts/$postId/comments',
    );
    final items = response.data?['items'] as List<dynamic>? ?? [];
    return items
        .map((item) => ArticleComment.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<ArticleComment> createComment({
    required int postId,
    required String content,
    int parent = 0,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/posts/$postId/comments',
      data: {
        'content': content,
        'parent': parent,
      },
    );
    return ArticleComment.fromJson(response.data ?? {});
  }

  Future<ArticleComment> updateComment({
    required int commentId,
    required String content,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/comments/$commentId',
      data: {'content': content},
    );
    return ArticleComment.fromJson(response.data ?? {});
  }

  /// [value]: 1 like, -1 dislike, 0 remove the vote.
  Future<ArticleComment> voteComment({
    required int commentId,
    required int value,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/comments/$commentId/vote',
      data: {'value': value},
    );
    return ArticleComment.fromJson(response.data ?? {});
  }

  Future<void> deleteComment(int commentId) async {
    await _dio.delete<void>('/comments/$commentId');
  }

  Future<void> registerDevice({
    required String fcmToken,
    required String platform,
    required List<String> topics,
    required String appVersion,
  }) async {
    await _dio.post<void>(
      '/devices',
      data: {
        'fcm_token': fcmToken,
        'platform': platform,
        'topics': topics,
        'app_version': appVersion,
      },
    );
  }

  Future<void> unregisterDevice(String fcmToken) async {
    await _dio.delete<void>(
      '/devices',
      queryParameters: {
        'fcm_token': fcmToken,
      },
    );
  }
}
