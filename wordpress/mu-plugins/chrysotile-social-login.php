<?php
/**
 * Plugin Name: Chrysotile Social Login
 * Description: Sign in with Apple and Google for the mobile app. Checks the
 *              identity token, links it to a site account by email and
 *              returns the same JWT as the usual email/password login.
 * Version: 1.0.0
 * Author: Chrysotile
 *
 * Needs the "JWT Authentication for WP REST API" plugin (it issues the token
 * and ships the firebase/php-jwt library used here to check signatures).
 */

if ( ! defined( 'ABSPATH' ) ) {
	exit;
}

final class Chrysotile_Social_Login {
	private const NS = 'chrysotile/v1';

	// Apple: the app's bundle id is the audience of its identity tokens.
	private const APPLE_BUNDLE_ID = 'kz.chrysotile.chrysotileApp';
	private const APPLE_TEAM_ID   = 'CM4798C3F7';
	private const APPLE_KEY_ID    = 'VGMK5C7NAB';
	// Private key "Sign in with Apple", outside the web root (not in git).
	private const APPLE_KEY_PATH  = '/var/www/chrysotile-siwa-key.p8';
	private const APPLE_ISSUER    = 'https://appleid.apple.com';
	private const APPLE_KEYS_URL  = 'https://appleid.apple.com/auth/keys';

	// Google OAuth clients of the Firebase project chrysotile-app.
	private const GOOGLE_AUDIENCES = array(
		'763809316429-t9h6oooh0m0drn9doqb6pij8hu0vep7p.apps.googleusercontent.com', // web (serverClientId)
		'763809316429-0mf428578b1bkt3hd84qp5si2o36drss.apps.googleusercontent.com', // iOS
	);
	private const GOOGLE_ISSUERS  = array( 'https://accounts.google.com', 'accounts.google.com' );
	private const GOOGLE_KEYS_URL = 'https://www.googleapis.com/oauth2/v3/certs';

	// User meta.
	private const META_APPLE_SUB     = 'chrysotile_apple_sub';
	private const META_APPLE_REFRESH = 'chrysotile_apple_refresh_token';
	private const META_GOOGLE_SUB    = 'chrysotile_google_sub';
	// Set for accounts created by social login: the user never chose a password.
	private const META_NO_PASSWORD   = 'chrysotile_no_password';

	public static function boot(): void {
		add_action( 'rest_api_init', array( self::class, 'register_routes' ) );
		add_filter( 'chrysotile_delete_me_requires_password', array( self::class, 'delete_requires_password' ), 10, 2 );
		add_action( 'chrysotile_before_delete_user', array( self::class, 'revoke_apple' ) );
		add_filter( 'chrysotile_format_user', array( self::class, 'add_login_info' ), 10, 2 );
	}

	public static function register_routes(): void {
		register_rest_route(
			self::NS,
			'/auth/apple',
			array(
				'methods'             => WP_REST_Server::CREATABLE,
				'callback'            => array( self::class, 'login_apple' ),
				'permission_callback' => '__return_true',
			)
		);
		register_rest_route(
			self::NS,
			'/auth/google',
			array(
				'methods'             => WP_REST_Server::CREATABLE,
				'callback'            => array( self::class, 'login_google' ),
				'permission_callback' => '__return_true',
			)
		);
	}

	// ---------------------------------------------------------------- Apple

	public static function login_apple( WP_REST_Request $request ) {
		$limited = self::rate_limit();
		if ( $limited ) {
			return $limited;
		}

		$claims = self::verify_token(
			(string) $request->get_param( 'identity_token' ),
			self::APPLE_KEYS_URL,
			array( self::APPLE_ISSUER ),
			array( self::APPLE_BUNDLE_ID )
		);
		if ( is_wp_error( $claims ) ) {
			return self::error( 'Не удалось проверить вход через Apple.', 401, $claims );
		}

		$sub   = (string) ( $claims['sub'] ?? '' );
		$email = sanitize_email( (string) ( $claims['email'] ?? '' ) );
		// Apple sends email_verified as a bool or the string "true".
		$verified = in_array( $claims['email_verified'] ?? false, array( true, 'true' ), true );
		if ( '' === $sub ) {
			return self::error( 'Не удалось проверить вход через Apple.', 401 );
		}

		$user_id = self::find_user( self::META_APPLE_SUB, $sub, $verified ? $email : '' );
		if ( $user_id <= 0 ) {
			if ( '' === $email ) {
				return self::error( 'Apple не передал email. Войдите по почте или через Google.', 400 );
			}
			// Apple sends the name only on the very first sign-in, the app forwards it.
			$user_id = self::create_user(
				$email,
				sanitize_text_field( (string) $request->get_param( 'first_name' ) ),
				sanitize_text_field( (string) $request->get_param( 'last_name' ) )
			);
			if ( is_wp_error( $user_id ) ) {
				return self::error( 'Не удалось создать аккаунт.', 400, $user_id );
			}
		}
		update_user_meta( $user_id, self::META_APPLE_SUB, $sub );

		// The authorization code is exchanged for a refresh token so the access
		// can be revoked when the account is deleted (App Store rule 5.1.1(v)).
		$code = (string) $request->get_param( 'authorization_code' );
		if ( '' !== $code ) {
			$refresh = self::apple_refresh_token( $code );
			if ( '' !== $refresh ) {
				update_user_meta( $user_id, self::META_APPLE_REFRESH, $refresh );
			}
		}

		return self::token_response( $user_id );
	}

	private static function apple_client_secret(): string {
		if ( ! is_readable( self::APPLE_KEY_PATH ) || ! class_exists( '\Firebase\JWT\JWT' ) ) {
			return '';
		}
		$now = time();
		return \Firebase\JWT\JWT::encode(
			array(
				'iss' => self::APPLE_TEAM_ID,
				'iat' => $now,
				'exp' => $now + 300,
				'aud' => self::APPLE_ISSUER,
				'sub' => self::APPLE_BUNDLE_ID,
			),
			(string) file_get_contents( self::APPLE_KEY_PATH ),
			'ES256',
			self::APPLE_KEY_ID
		);
	}

	private static function apple_refresh_token( string $code ): string {
		$secret = self::apple_client_secret();
		if ( '' === $secret ) {
			return '';
		}
		$response = wp_remote_post(
			self::APPLE_ISSUER . '/auth/token',
			array(
				'timeout' => 10,
				'body'    => array(
					'client_id'     => self::APPLE_BUNDLE_ID,
					'client_secret' => $secret,
					'code'          => $code,
					'grant_type'    => 'authorization_code',
				),
			)
		);
		$data = json_decode( (string) wp_remote_retrieve_body( $response ), true );
		return is_array( $data ) && ! empty( $data['refresh_token'] ) ? (string) $data['refresh_token'] : '';
	}

	/** Called right before the account is deleted. */
	public static function revoke_apple( int $user_id ): void {
		$token  = (string) get_user_meta( $user_id, self::META_APPLE_REFRESH, true );
		$secret = '' !== $token ? self::apple_client_secret() : '';
		if ( '' === $secret ) {
			return;
		}
		wp_remote_post(
			self::APPLE_ISSUER . '/auth/revoke',
			array(
				'timeout' => 10,
				'body'    => array(
					'client_id'       => self::APPLE_BUNDLE_ID,
					'client_secret'   => $secret,
					'token'           => $token,
					'token_type_hint' => 'refresh_token',
				),
			)
		);
	}

	// --------------------------------------------------------------- Google

	public static function login_google( WP_REST_Request $request ) {
		$limited = self::rate_limit();
		if ( $limited ) {
			return $limited;
		}

		$claims = self::verify_token(
			(string) $request->get_param( 'id_token' ),
			self::GOOGLE_KEYS_URL,
			self::GOOGLE_ISSUERS,
			self::GOOGLE_AUDIENCES
		);
		if ( is_wp_error( $claims ) ) {
			return self::error( 'Не удалось проверить вход через Google.', 401, $claims );
		}

		$sub      = (string) ( $claims['sub'] ?? '' );
		$email    = sanitize_email( (string) ( $claims['email'] ?? '' ) );
		$verified = true === ( $claims['email_verified'] ?? false );
		if ( '' === $sub || '' === $email || ! $verified ) {
			return self::error( 'Почта Google не подтверждена.', 400 );
		}

		$user_id = self::find_user( self::META_GOOGLE_SUB, $sub, $email );
		if ( $user_id <= 0 ) {
			$user_id = self::create_user(
				$email,
				sanitize_text_field( (string) ( $claims['given_name'] ?? '' ) ),
				sanitize_text_field( (string) ( $claims['family_name'] ?? '' ) )
			);
			if ( is_wp_error( $user_id ) ) {
				return self::error( 'Не удалось создать аккаунт.', 400, $user_id );
			}
		}
		update_user_meta( $user_id, self::META_GOOGLE_SUB, $sub );

		return self::token_response( $user_id );
	}

	// --------------------------------------------------------------- Common

	/**
	 * Checks the signature (RS256, provider's public keys) and the standard
	 * claims. Returns the claims as an array or WP_Error.
	 */
	private static function verify_token( string $jwt, string $keys_url, array $issuers, array $audiences ) {
		if ( '' === $jwt ) {
			return new WP_Error( 'no_token', 'Empty token' );
		}
		if ( ! class_exists( '\Firebase\JWT\JWT' ) || ! class_exists( '\Firebase\JWT\JWK' ) ) {
			return new WP_Error( 'no_jwt_lib', 'firebase/php-jwt is not loaded' );
		}

		$keys = self::provider_keys( $keys_url, false );
		try {
			$claims = (array) \Firebase\JWT\JWT::decode( $jwt, \Firebase\JWT\JWK::parseKeySet( $keys, 'RS256' ) );
		} catch ( \UnexpectedValueException $e ) {
			// Keys may have rotated since they were cached: refresh once.
			try {
				$keys   = self::provider_keys( $keys_url, true );
				$claims = (array) \Firebase\JWT\JWT::decode( $jwt, \Firebase\JWT\JWK::parseKeySet( $keys, 'RS256' ) );
			} catch ( \Throwable $e2 ) {
				return new WP_Error( 'bad_token', $e2->getMessage() );
			}
		} catch ( \Throwable $e ) {
			return new WP_Error( 'bad_token', $e->getMessage() );
		}

		if ( ! in_array( (string) ( $claims['iss'] ?? '' ), $issuers, true ) ) {
			return new WP_Error( 'bad_iss', 'Wrong issuer' );
		}
		$aud = $claims['aud'] ?? '';
		$aud = is_array( $aud ) ? $aud : array( $aud );
		if ( ! array_intersect( $aud, $audiences ) ) {
			return new WP_Error( 'bad_aud', 'Wrong audience' );
		}
		return $claims;
	}

	private static function provider_keys( string $url, bool $refresh ): array {
		$cache_key = 'chr_jwks_' . md5( $url );
		$keys      = $refresh ? false : get_transient( $cache_key );
		if ( is_array( $keys ) && ! empty( $keys['keys'] ) ) {
			return $keys;
		}
		$response = wp_remote_get( $url, array( 'timeout' => 10 ) );
		$keys     = json_decode( (string) wp_remote_retrieve_body( $response ), true );
		if ( ! is_array( $keys ) || empty( $keys['keys'] ) ) {
			return array( 'keys' => array() );
		}
		set_transient( $cache_key, $keys, 6 * HOUR_IN_SECONDS );
		return $keys;
	}

	/** By the provider's user id first, then by a verified email. */
	private static function find_user( string $meta_key, string $sub, string $email ): int {
		$found = get_users(
			array(
				'meta_key'   => $meta_key,
				'meta_value' => $sub,
				'number'     => 1,
				'fields'     => 'ID',
			)
		);
		if ( ! empty( $found ) ) {
			return (int) $found[0];
		}
		if ( '' !== $email ) {
			$user = get_user_by( 'email', $email );
			if ( $user instanceof WP_User ) {
				return (int) $user->ID;
			}
		}
		return 0;
	}

	private static function create_user( string $email, string $first_name, string $last_name ) {
		if ( ! is_email( $email ) ) {
			return new WP_Error( 'bad_email', 'Bad email' );
		}
		$base = sanitize_user( current( explode( '@', $email ) ), true );
		if ( '' === $base ) {
			$base = 'user';
		}
		$login = $base;
		$i     = 1;
		while ( username_exists( $login ) ) {
			$login = $base . $i;
			++$i;
		}
		$name = trim( $first_name . ' ' . $last_name );
		if ( '' === $name ) {
			$name = $login;
		}
		$user_id = wp_insert_user(
			array(
				'user_login'   => $login,
				'user_email'   => $email,
				'user_pass'    => wp_generate_password( 32, true, true ),
				'display_name' => $name,
				'nickname'     => $name,
				'first_name'   => $first_name,
				'last_name'    => $last_name,
				'role'         => 'subscriber',
			)
		);
		if ( ! is_wp_error( $user_id ) ) {
			update_user_meta( (int) $user_id, self::META_NO_PASSWORD, 1 );
		}
		return $user_id;
	}

	/**
	 * Issues the token through the JWT plugin's own endpoint, so it is the
	 * same as after an email/password login. For this one internal call the
	 * already verified user is accepted without a password.
	 */
	private static function token_response( int $user_id ) {
		$user = get_userdata( $user_id );
		if ( ! $user instanceof WP_User ) {
			return self::error( 'Аккаунт не найден.', 404 );
		}
		if ( user_can( $user, 'edit_posts' ) ) {
			// Staff accounts keep password login only.
			return self::error( 'Для этого аккаунта войдите по почте и паролю.', 403 );
		}

		$allow = static function ( $result, $username ) use ( $user ) {
			// wp_authenticate() runs the login through sanitize_user().
			$email = $user->user_email;
			return ( $username === $email || $username === sanitize_user( $email ) ) ? $user : $result;
		};
		add_filter( 'authenticate', $allow, PHP_INT_MAX, 2 );
		$token_request = new WP_REST_Request( 'POST', '/jwt-auth/v1/token' );
		$token_request->set_param( 'username', $user->user_email );
		$token_request->set_param( 'password', wp_generate_password( 24, false ) );
		$token_response = rest_do_request( $token_request );
		remove_filter( 'authenticate', $allow, PHP_INT_MAX );

		$data = $token_response->get_data();
		if ( $token_response->is_error() || ! is_array( $data ) || empty( $data['token'] ) ) {
			return self::error( 'Не удалось выполнить вход. Попробуйте позже.', 500 );
		}
		return new WP_REST_Response( $data, 200 );
	}

	public static function delete_requires_password( bool $required, int $user_id ): bool {
		return (bool) get_user_meta( $user_id, self::META_NO_PASSWORD, true ) ? false : $required;
	}

	public static function add_login_info( array $data, int $user_id ): array {
		$data['has_password'] = ! (bool) get_user_meta( $user_id, self::META_NO_PASSWORD, true );
		$data['apple_linked']  = '' !== (string) get_user_meta( $user_id, self::META_APPLE_SUB, true );
		$data['google_linked'] = '' !== (string) get_user_meta( $user_id, self::META_GOOGLE_SUB, true );
		return $data;
	}

	/** Not more than 20 social sign-ins per IP in 10 minutes. */
	private static function rate_limit() {
		$ip    = isset( $_SERVER['REMOTE_ADDR'] ) ? (string) $_SERVER['REMOTE_ADDR'] : 'unknown';
		$key   = 'chr_social_rl_' . md5( $ip );
		$count = (int) get_transient( $key );
		if ( $count >= 20 ) {
			return new WP_REST_Response( array( 'message' => 'Слишком много попыток. Попробуйте позже.' ), 429 );
		}
		set_transient( $key, $count + 1, 10 * MINUTE_IN_SECONDS );
		return null;
	}

	private static function error( string $message, int $status, $detail = null ): WP_REST_Response {
		if ( $detail instanceof WP_Error ) {
			error_log( 'chrysotile social login: ' . $detail->get_error_code() . ' ' . $detail->get_error_message() );
		}
		return new WP_REST_Response( array( 'message' => $message ), $status );
	}
}

Chrysotile_Social_Login::boot();
